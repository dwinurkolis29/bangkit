import 'package:bangkit/core/account/account_controller.dart';
import 'package:bangkit/core/progress/progress_controller.dart';
import 'package:bangkit/core/sync/cloud_profile.dart';
import 'package:bangkit/core/reminder/reminder_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  final now = DateTime(2026, 10, 9, 6);

  Future<(ReminderController, ProgressController, FakeGateway)> make({
    bool granted = true,
    Map<String, Object> saved = const {},
  }) async {
    final prefs = await memoryPrefs(saved);
    final gateway = FakeGateway(granted: granted);
    final progress = ProgressController(
      prefs: prefs,
      hadith: fakeHadith(),
      clock: () => now,
    );
    final reminder = ReminderController(
      prefs: prefs,
      gateway: gateway,
      progress: progress,
      clock: () => now,
    );
    return (reminder, progress, gateway);
  }

  test('bawaan: aktif pukul 07:00', () async {
    final (r, _, _) = await make();
    expect(r.isOn, isTrue);
    expect((r.hour, r.minute), (7, 0));
  });

  test('start menjadwalkan 7 hari ke depan', () async {
    final (r, _, g) = await make();
    await r.start();
    expect(g.slots.length, 7);
    expect(g.slots.first.at, DateTime(2026, 10, 9, 7));
  });

  test('izin diberikan lewat kartu pertama', () async {
    final (r, _, g) = await make();
    await r.answerPermissionPrompt(allow: true);
    expect(r.permissionAsked, isTrue);
    expect(r.isOn, isTrue);
    expect(r.isDenied, isFalse);
    expect(g.permissionRequests, 1);
    expect(g.slots, isNotEmpty);
  });

  test(
    '"Nanti saja": pengingat mati, peringatan tampil, tidak meminta izin',
    () async {
      final (r, _, g) = await make(granted: false);
      await r.answerPermissionPrompt(allow: false);
      expect(r.isOn, isFalse);
      expect(r.isDenied, isTrue);
      expect(g.permissionRequests, 0);
      expect(g.slots, isEmpty);
    },
  );

  test(
    'izin ditolak ponsel: tidak ada jadwal dan aplikasi tetap jalan',
    () async {
      final (r, _, g) = await make(granted: false);
      await r.answerPermissionPrompt(allow: true);
      expect(r.isOn, isFalse);
      expect(r.isDenied, isTrue);
      expect(g.slots, isEmpty);
    },
  );

  test(
    'sakelar dimatikan lalu dinyalakan kembali meminta izin bila perlu',
    () async {
      final (r, _, g) = await make();
      await r.answerPermissionPrompt(allow: true);
      await r.toggle();
      expect(r.isOn, isFalse);
      expect(g.slots, isEmpty);
      await r.toggle();
      expect(r.isOn, isTrue);
      expect(g.slots, isNotEmpty);
    },
  );

  test('ganti jam: jadwal dihitung ulang dan tersimpan', () async {
    final (r, _, g) = await make();
    await r.setTime(21, 0);
    expect(g.slots.first.at, DateTime(2026, 10, 9, 21));
    final (r2, _, _) = await make(
      saved: {'reminderHour': 21, 'reminderMinute': 0},
    );
    expect(r2.hour, 21);
  });

  test('hari selesai: pengingat hari ini dibatalkan', () async {
    final (r, p, g) = await make();
    await r.start();
    expect(g.slots.first.at.day, 9);
    for (var i = 0; i < 3; i++) {
      p.markShown(i);
    }
    await Future<void>.delayed(Duration.zero);
    expect(g.slots.first.at.day, 10);
  });

  test(
    'kembali dari pengaturan ponsel dengan izin aktif: peringatan hilang',
    () async {
      final (r, _, g) = await make(granted: false);
      await r.answerPermissionPrompt(allow: false);
      expect(r.isDenied, isTrue);
      g.granted = true;
      await r.refreshPermission();
      expect(r.isDenied, isFalse);
    },
  );

  group('terhubung ke akun', () {
    test(
      'masuk ke akun lama: jam dan sakelar dari cloud dipakai dan dijadwalkan',
      () async {
        final prefs = await memoryPrefs();
        final gateway = FakeGateway();
        final progress = ProgressController(
          prefs: prefs,
          hadith: fakeHadith(),
          clock: () => now,
        );
        final cloud =
            FakeCloud()
              ..data['u1'] = const CloudProfile(
                nickname: 'Fulan',
                streak: 0,
                best: 0,
                reminderOn: true,
                reminderHour: 21,
                reminderMinute: 30,
              );
        final account = AccountController(
          prefs: prefs,
          auth: FakeAuth(),
          store: cloud,
          progress: progress,
        );
        final reminder = ReminderController(
          prefs: prefs,
          gateway: gateway,
          progress: progress,
          account: account,
          clock: () => now,
        );
        expect((reminder.hour, reminder.minute), (7, 0));

        await account.signInWithGoogle();
        await Future<void>.delayed(Duration.zero);

        expect((reminder.hour, reminder.minute), (21, 30));
        expect(gateway.slots.first.at, DateTime(2026, 10, 9, 21, 30));
      },
    );

    test('nama panggilan masuk ke kalimat notifikasi', () async {
      final prefs = await memoryPrefs();
      final gateway = FakeGateway();
      final progress = ProgressController(
        prefs: prefs,
        hadith: fakeHadith(),
        clock: () => now,
      );
      final account = AccountController(
        prefs: prefs,
        auth: FakeAuth(),
        store: FakeCloud(),
        progress: progress,
      );
      final reminder = ReminderController(
        prefs: prefs,
        gateway: gateway,
        progress: progress,
        account: account,
        clock: () => now,
      );
      await reminder.start();
      expect(gateway.slots.first.body, startsWith('Pagi! '));

      await account.signInWithGoogle();
      account.completeProfile('Fulan');
      await Future<void>.delayed(Duration.zero);
      expect(gateway.slots.first.body, startsWith('Pagi, Fulan!'));
    });
  });
}
