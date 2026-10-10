import 'package:bangkit/core/account/account_controller.dart';
import 'package:bangkit/core/account/auth_gateway.dart';
import 'package:bangkit/core/progress/progress_controller.dart';
import 'package:bangkit/core/storage/app_prefs.dart';
import 'package:bangkit/core/sync/cloud_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:async';

import '../../helpers/fakes.dart';

void main() {
  final now = DateTime(2026, 10, 9, 8);

  late FakeAuth auth;
  late FakeCloud cloud;
  late ProgressController progress;
  late AccountController account;
  late AppPrefs prefs;

  Future<void> setUpAccount({
    Map<String, Object> saved = const {},
    bool available = true,
    AuthUser? user,
  }) async {
    prefs = await memoryPrefs(saved);
    auth = FakeAuth(available: available, user: user);
    cloud = FakeCloud();
    progress = ProgressController(
      prefs: prefs,
      hadith: fakeHadith(),
      clock: () => now,
    );
    account = AccountController(
      prefs: prefs,
      auth: auth,
      store: cloud,
      progress: progress,
      unsyncedAfter: const Duration(milliseconds: 100),
    );
  }

  Future<void> readThree() async {
    for (var i = 0; i < 3; i++) {
      progress.markShown(i);
    }
    await Future<void>.delayed(Duration.zero);
  }

  group('pembukaan pertama', () {
    test('Firebase siap dan belum masuk: tampilkan layar Masuk', () async {
      await setUpAccount();
      expect(account.needsAuth, isTrue);
    });

    test('Firebase belum dikonfigurasi: langsung jalan tanpa akun', () async {
      await setUpAccount(available: false);
      expect(account.needsAuth, isFalse);
    });

    test('Lewati: tidak ditanya lagi, tersimpan', () async {
      await setUpAccount();
      account.skip();
      expect(account.needsAuth, isFalse);

      final again = AccountController(
        prefs: await memoryPrefs({'authSkipped': true}),
        auth: auth,
        store: cloud,
        progress: progress,
      );
      expect(again.needsAuth, isFalse);
    });
  });

  group('masuk dengan Google', () {
    test(
      'akun baru: perlu nama panggilan; usulan = kata pertama nama Google',
      () async {
        await setUpAccount();
        final outcome = await account.signInWithGoogle();
        expect(outcome, SignInOutcome.newAccount);
        expect(account.isSignedIn, isTrue);
        expect(account.needsProfile, isTrue);
        expect(account.suggestedNickname, 'Fulan');
        expect(
          cloud.writes,
          isEmpty,
          reason: 'belum ada yang ditulis sebelum nama dikonfirmasi',
        );
      },
    );

    test(
      'akun baru menyelesaikan profil: nama dan kemajuan ponsel disimpan ke cloud',
      () async {
        await setUpAccount(
          saved: {
            'streak': 7,
            'best': 7,
            'lastSuccess': '2026-10-08',
            'day': '2026-10-08',
            'count': 3,
          },
        );
        await account.signInWithGoogle();
        account.completeProfile('  Fulan  ');
        await Future<void>.delayed(Duration.zero);

        expect(account.needsProfile, isFalse);
        expect(account.nickname, 'Fulan');
        final saved = cloud.data['u1']!;
        expect((saved.nickname, saved.streak, saved.best), ('Fulan', 7, 7));
      },
    );

    test(
      'nama panggilan kosong memakai usulan, terlalu panjang dipotong',
      () async {
        await setUpAccount();
        await account.signInWithGoogle();
        account.completeProfile('   ');
        expect(account.nickname, 'Fulan');
        account.completeProfile('x' * 60);
        expect(account.nickname!.length, AccountController.maxNicknameLength);
      },
    );

    test(
      'akun lama: data cloud digabung ke ponsel, tanpa langkah profil',
      () async {
        await setUpAccount();
        cloud.data['u1'] = CloudProfile(
          nickname: 'Fulan',
          streak: 18,
          best: 31,
          lastSuccess: DateTime(2026, 10, 8),
        );
        final outcome = await account.signInWithGoogle();

        expect(outcome, SignInOutcome.existing);
        expect(account.needsProfile, isFalse);
        expect(account.nickname, 'Fulan');
        expect(progress.streak, 18);
        expect(progress.best, 31);
      },
    );

    test('dibatalkan di pemilih akun: tidak masuk dan tidak sibuk', () async {
      await setUpAccount();
      auth.failWith = const AuthCancelled();
      await expectLater(
        account.signInWithGoogle(),
        throwsA(isA<AuthCancelled>()),
      );
      expect(account.isSignedIn, isFalse);
      expect(account.isBusy, isFalse);
    });

    test('gagal masuk: kesalahan diteruskan, tidak setengah masuk', () async {
      await setUpAccount();
      auth.failWith = const AuthFailed('network');
      await expectLater(account.signInWithGoogle(), throwsA(isA<AuthFailed>()));
      expect(account.isSignedIn, isFalse);
      expect(account.isBusy, isFalse);
    });

    test(
      'data cloud tak terbaca: keluar lagi, jangan menimpa apa pun',
      () async {
        await setUpAccount();
        cloud.failRead = true;
        await expectLater(
          account.signInWithGoogle(),
          throwsA(isA<AuthFailed>()),
        );
        expect(account.isSignedIn, isFalse);
        expect(auth.signOuts, 1);
        expect(cloud.writes, isEmpty);
      },
    );

    test(
      'masuk lalu aplikasi ditutup sebelum nama diisi: lanjut ke profil',
      () async {
        await setUpAccount(user: fulan);
        expect(account.needsProfile, isTrue);
        expect(account.needsAuth, isFalse);
      },
    );
  });

  group('sinkronisasi', () {
    test(
      'hari selesai setelah masuk: hari berturut-turut ditulis ke cloud',
      () async {
        await setUpAccount();
        await account.signInWithGoogle();
        account.completeProfile('Fulan');
        await readThree();
        expect(cloud.data['u1']!.streak, 1);
        expect(cloud.data['u1']!.lastSuccess, DateTime(2026, 10, 9));
      },
    );

    test('belum masuk: tidak ada yang ditulis ke cloud', () async {
      await setUpAccount();
      await readThree();
      expect(cloud.writes, isEmpty);
    });

    test('perubahan yang sama tidak ditulis dua kali', () async {
      await setUpAccount();
      await account.signInWithGoogle();
      account.completeProfile('Fulan');
      await readThree();
      final n = cloud.writes.length;
      progress.onResume();
      await Future<void>.delayed(Duration.zero);
      expect(cloud.writes.length, n);
    });

    test(
      'sync saat dibuka: perangkat lain sudah selesai hari ini, ponsel ikut',
      () async {
        await setUpAccount();
        await account.signInWithGoogle();
        account.completeProfile('Fulan');
        cloud.data['u1'] = CloudProfile(
          nickname: 'Fulan',
          streak: 5,
          best: 5,
          lastSuccess: DateTime(2026, 10, 9),
        );
        await account.sync();
        expect(progress.done, isTrue);
        expect(progress.streak, 5);
      },
    );

    test('sync saat offline tidak melempar dan data ponsel utuh', () async {
      await setUpAccount();
      await account.signInWithGoogle();
      account.completeProfile('Fulan');
      await readThree();
      cloud.failRead = true;
      await account.sync();
      expect(progress.streak, 1);
    });

    test('sync belum masuk: tidak melakukan apa-apa', () async {
      await setUpAccount();
      cloud.failRead = true;
      await account.sync();
      expect(cloud.writes, isEmpty);
    });
  });

  group('keluar dan hapus akun', () {
    test('keluar: data ponsel dikosongkan, salinan cloud tetap', () async {
      await setUpAccount();
      await account.signInWithGoogle();
      account.completeProfile('Fulan');
      await readThree();

      await account.signOut();
      expect(account.isSignedIn, isFalse);
      expect(account.nickname, isNull);
      expect(progress.streak, 0);
      expect(progress.count, 0);
      expect(cloud.data['u1']!.streak, 1);
      expect(account.needsAuth, isTrue);
    });

    test('keluar lalu akun lain masuk: data tidak tercampur', () async {
      await setUpAccount();
      await account.signInWithGoogle();
      account.completeProfile('Fulan');
      await readThree();
      await account.signOut();

      auth.next = const AuthUser(
        uid: 'u2',
        displayName: 'Budi',
        email: 'budi@gmail.com',
      );
      final outcome = await account.signInWithGoogle();
      expect(outcome, SignInOutcome.newAccount);
      account.completeProfile('Budi');
      await Future<void>.delayed(Duration.zero);
      expect(cloud.data['u2']!.streak, 0);
      expect(cloud.data['u1']!.streak, 1);
    });

    test(
      'hapus akun: konfirmasi ulang, data cloud dan akun dihapus, ponsel kosong',
      () async {
        await setUpAccount();
        await account.signInWithGoogle();
        account.completeProfile('Fulan');
        await readThree();

        await account.deleteAccount();
        expect(auth.reauths, 1);
        expect(auth.deletes, 1);
        expect(cloud.data, isEmpty);
        expect(account.isSignedIn, isFalse);
        expect(progress.streak, 0);
      },
    );

    test(
      'hapus akun dibatalkan di konfirmasi Google: tidak ada yang dihapus',
      () async {
        await setUpAccount();
        await account.signInWithGoogle();
        account.completeProfile('Fulan');
        await readThree();

        auth.failWith = const AuthCancelled();
        await expectLater(
          account.deleteAccount(),
          throwsA(isA<AuthCancelled>()),
        );
        expect(cloud.data, isNotEmpty);
        expect(auth.deletes, 0);
        expect(account.isSignedIn, isTrue);
        expect(progress.streak, 1);
      },
    );
  });

  test('inisial avatar', () {
    expect(fulan.initials, 'FA');
    expect(
      const AuthUser(uid: 'x', displayName: 'Budi', email: 'b@x.id').initials,
      'B',
    );
    expect(
      const AuthUser(uid: 'x', displayName: '', email: 'b@x.id').initials,
      'B',
    );
  });

  group('desain 3: pemulihan, pengingat, status sinkron', () {
    test(
      'akun lama berkemajuan: banner dipulihkan tampil sampai ditutup',
      () async {
        await setUpAccount();
        cloud.data['u1'] = CloudProfile(
          nickname: 'Fulan',
          streak: 18,
          best: 31,
          lastSuccess: DateTime(2026, 10, 8),
        );
        expect(account.showRestored, isFalse);
        await account.signInWithGoogle();
        expect(account.showRestored, isTrue);
        account.dismissRestored();
        expect(account.showRestored, isFalse);
      },
    );

    test('akun baru: tidak ada banner dipulihkan', () async {
      await setUpAccount();
      await account.signInWithGoogle();
      expect(account.showRestored, isFalse);
    });

    test('keluar mengosongkan banner', () async {
      await setUpAccount();
      cloud.data['u1'] = CloudProfile(
        nickname: 'F',
        streak: 2,
        best: 2,
        lastSuccess: DateTime(2026, 10, 8),
      );
      await account.signInWithGoogle();
      await account.signOut();
      expect(account.showRestored, isFalse);
    });

    test(
      'pengaturan pengingat dari akun menggantikan milik ponsel saat masuk',
      () async {
        await setUpAccount(
          saved: {'reminderHour': 7, 'reminderMinute': 0, 'reminderOn': true},
        );
        cloud.data['u1'] = const CloudProfile(
          nickname: 'Fulan',
          streak: 0,
          best: 0,
          reminderOn: false,
          reminderHour: 21,
          reminderMinute: 30,
        );
        await account.signInWithGoogle();
        await Future<void>.delayed(Duration.zero);
        final saved = cloud.data['u1']!;
        expect(
          (saved.reminderOn, saved.reminderHour, saved.reminderMinute),
          (false, 21, 30),
        );
      },
    );

    test('akun baru: pengaturan pengingat ponsel ikut ke cloud', () async {
      await setUpAccount(
        saved: {'reminderHour': 5, 'reminderMinute': 0, 'reminderOn': true},
      );
      await account.signInWithGoogle();
      account.completeProfile('Fulan');
      await Future<void>.delayed(Duration.zero);
      final saved = cloud.data['u1']!;
      expect(
        (saved.reminderOn, saved.reminderHour, saved.reminderMinute),
        (true, 5, 0),
      );
    });

    test('ubah jam pengingat saat masuk: ditulis ulang ke cloud', () async {
      await setUpAccount();
      await account.signInWithGoogle();
      account.completeProfile('Fulan');
      await Future<void>.delayed(Duration.zero);
      final before = cloud.writes.length;
      // Pengaturan diubah di ponsel lalu akun dikabari (seperti ReminderController).
      prefs.writeReminderTime(21, 15);
      account.onSettingsChanged();
      await Future<void>.delayed(Duration.zero);
      expect(cloud.writes.length, greaterThan(before));
    });

    test('gagal baca karena offline: AuthFailed berjenis jaringan', () async {
      await setUpAccount();
      cloud.readOffline = true;
      await expectLater(
        account.signInWithGoogle(),
        throwsA(isA<AuthFailed>().having((e) => e.network, 'network', isTrue)),
      );
    });

    test('gagal baca karena izin: bukan jenis jaringan', () async {
      await setUpAccount();
      cloud.failRead = true;
      await expectLater(
        account.signInWithGoogle(),
        throwsA(isA<AuthFailed>().having((e) => e.network, 'network', isFalse)),
      );
    });

    test(
      'status sinkron: penulisan tertahan lewat batas → belum terkirim, pulih saat terkirim',
      () async {
        await setUpAccount();
        await account.signInWithGoogle();
        account.completeProfile('Fulan');
        await Future<void>.delayed(Duration.zero);
        expect(account.hasUnsynced, isFalse);

        final gate = Completer<void>();
        cloud.writeGate = gate;
        account.updateNickname('Budi');
        expect(
          account.hasUnsynced,
          isFalse,
          reason: 'belum lewat batas, jangan berkedip',
        );
        await Future<void>.delayed(const Duration(milliseconds: 150));
        expect(account.unsyncedChanges, 1);

        gate.complete();
        await Future<void>.delayed(Duration.zero);
        expect(account.hasUnsynced, isFalse);
      },
    );

    test('Keluar saat offline tidak menunggu penulisan tertunda', () async {
      await setUpAccount();
      await account.signInWithGoogle();
      account.completeProfile('Fulan');
      await Future<void>.delayed(Duration.zero);
      cloud.writeGate = Completer<void>();
      account.updateNickname('Budi');
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(account.hasUnsynced, isTrue);

      await account.signOut();
      expect(account.isSignedIn, isFalse);
    });

    test(
      'ubah nama panggilan: dipangkas 20 huruf dan ditulis ke cloud',
      () async {
        await setUpAccount();
        await account.signInWithGoogle();
        account.completeProfile('Fulan');
        account.updateNickname('  ${'z' * 40}  ');
        await Future<void>.delayed(Duration.zero);
        expect(account.nickname, 'z' * 20);
        expect(cloud.data['u1']!.nickname, 'z' * 20);
      },
    );
  });
}
