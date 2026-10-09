import 'package:bangkit/core/account/auth_gateway.dart';
import 'package:bangkit/core/sync/cloud_profile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Pengaturan'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('bawaan: pengingat aktif pukul 07:00', (tester) async {
    await pumpApp(tester);
    await openSettings(tester);
    expect(find.text('07:00'), findsOneWidget);
    expect(find.text('Sumber hadist'), findsOneWidget);
    expect(find.text('Laporkan kesalahan hadist'), findsOneWidget);
    expect(find.text('Kebijakan privasi'), findsOneWidget);
  });

  testWidgets('ubah jam lewat pilihan cepat lalu Simpan', (tester) async {
    final app = await pumpApp(tester);
    await openSettings(tester);
    await tester.tap(find.text('07:00'));
    await tester.pumpAndSettle();
    expect(find.text('JAM PENGINGAT'), findsOneWidget);

    await tester.tap(find.text('21:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan · 21:00'));
    await tester.pumpAndSettle();

    expect(app.reminder.hour, 21);
    expect(find.text('21:00'), findsOneWidget);
    expect(app.gateway.slots.first.at.hour, 21);
  });

  testWidgets('matikan sakelar: jam meredup dan jadwal kosong', (tester) async {
    final app = await pumpApp(tester);
    await openSettings(tester);
    await tester.tap(find.text('Ingatkan saya'));
    await tester.pumpAndSettle();
    expect(app.reminder.isOn, isFalse);
    expect(app.gateway.slots, isEmpty);
  });

  testWidgets('izin ditolak: peringatan dan tombol ke pengaturan ponsel', (
    tester,
  ) async {
    final app = await pumpApp(tester, granted: false);
    await openSettings(tester);
    expect(
      find.textContaining(
        'Notifikasi dimatikan di ponsel.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Buka pengaturan ponsel'));
    await tester.pumpAndSettle();
    expect(app.gateway.settingsOpened, 1);
  });

  testWidgets('lapor kesalahan dan kebijakan privasi membuka sheet', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSettings(tester);
    await tester.tap(find.text('Laporkan kesalahan hadist'));
    await tester.pumpAndSettle();
    expect(find.text('Salin alamat email'), findsOneWidget);
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.tap(find.text('Salin alamat email'));
    await tester.pumpAndSettle();
    expect(copied, ['laporan@contoh.com']);
    expect(find.text('Salin alamat email'), findsNothing);

    await tester.tap(find.text('Kebijakan privasi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Akun itu pilihan'), findsOneWidget);
  });

  group('akun', () {
    testWidgets('tanpa Firebase: bagian Akun tidak tampil', (tester) async {
      await pumpApp(tester);
      await openSettings(tester);
      expect(find.text('AKUN'), findsNothing);
      expect(find.text('Masuk dengan Google'), findsNothing);
      expect(
        find.text(
          'Hadist tersimpan offline\nHari berturut-turut tersimpan di ponsel ini',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'belum masuk: ajakan Masuk; ketuk membuka layar Masuk, kembali dengan Lewati',
      (tester) async {
        await pumpApp(
          tester,
          authAvailable: true,
          logicalHeight: 1400,
          saved: const {'permissionAsked': true, 'authSkipped': true},
        );
        await openSettings(tester);
        expect(find.text('AKUN'), findsOneWidget);
        await tester.tap(find.text('Masuk dengan Google'));
        await tester.pumpAndSettle();
        expect(find.text('SELAMAT DATANG KEMBALI.'), findsOneWidget);

        await tester.tap(find.text('Lewati, pakai tanpa akun'));
        await tester.pumpAndSettle();
        expect(find.text('PENGATURAN'), findsOneWidget);
      },
    );

    testWidgets('sudah masuk: nama, email, Keluar, Hapus akun, teks sinkron', (
      tester,
    ) async {
      await pumpApp(
        tester,
        authAvailable: true,
        logicalHeight: 1400,
        signedIn: fulan,
        saved: const {'permissionAsked': true, 'nickname': 'Fulan'},
      );
      await openSettings(tester);
      expect(find.text('Fulan Ahmad'), findsOneWidget);
      expect(find.text('fulan.ahmad@gmail.com · Google'), findsOneWidget);
      expect(find.text('FA'), findsOneWidget);
      expect(find.text('Keluar'), findsOneWidget);
      expect(find.text('Hapus akun'), findsOneWidget);
      expect(
        find.text(
          'Hadist tersimpan offline\nHari berturut-turut disinkronkan ke akun',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
    });

    testWidgets('Keluar: kembali ke layar Masuk dan data ponsel dikosongkan', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        authAvailable: true,
        logicalHeight: 1400,
        signedIn: fulan,
        saved: const {
          'permissionAsked': true,
          'nickname': 'Fulan',
          'streak': 7,
          'best': 7,
          'lastSuccess': '2026-10-08',
          'day': '2026-10-08',
          'count': 3,
        },
      );
      await openSettings(tester);
      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();

      expect(find.text('SELAMAT DATANG KEMBALI.'), findsOneWidget);
      expect(app.auth.signOuts, 1);
      expect(app.progress.streak, 0);
    });

    testWidgets('Hapus akun: konfirmasi lalu akun dan data cloud hilang', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        authAvailable: true,
        logicalHeight: 1400,
        signedIn: fulan,
        saved: const {'permissionAsked': true, 'nickname': 'Fulan'},
        cloudData: {
          'u1': const CloudProfile(nickname: 'Fulan', streak: 3, best: 3),
        },
      );
      await openSettings(tester);
      await tester.tap(find.text('Hapus akun'));
      await tester.pumpAndSettle();
      expect(find.text('HAPUS AKUN ITU?'), findsNothing);
      expect(find.text('HAPUS AKUN INI?'), findsOneWidget);

      await tester.tap(find.text('Hapus akun').last);
      await tester.pumpAndSettle();
      expect(app.cloud.data, isEmpty);
      expect(app.auth.deletes, 1);
      expect(find.text('SELAMAT DATANG KEMBALI.'), findsOneWidget);
    });

    testWidgets('Hapus akun: Batal tidak menghapus apa pun', (tester) async {
      final app = await pumpApp(
        tester,
        authAvailable: true,
        logicalHeight: 1400,
        signedIn: fulan,
        saved: const {'permissionAsked': true, 'nickname': 'Fulan'},
      );
      await openSettings(tester);
      await tester.tap(find.text('Hapus akun'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(app.auth.deletes, 0);
      expect(find.text('PENGATURAN'), findsOneWidget);
    });

    testWidgets('Hapus akun gagal: pesan di sheet, akun tetap ada', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        authAvailable: true,
        logicalHeight: 1400,
        signedIn: fulan,
        saved: const {'permissionAsked': true, 'nickname': 'Fulan'},
      );
      app.auth.failWith = const AuthFailed('network');
      await openSettings(tester);
      await tester.tap(find.text('Hapus akun'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus akun').last);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Gagal menghapus akun.', findRichText: true),
        findsOneWidget,
      );
      expect(app.account.isSignedIn, isTrue);
    });
  });
}
