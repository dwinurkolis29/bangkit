import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('pengguna baru: angka 0, kartu petunjuk, tombol TAHAN', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('SELAMAT PAGI'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('TAHAN'), findsOneWidget);
    expect(
      find.text('Tahan tombol, lalu geser untuk membaca.'),
      findsOneWidget,
    );
    expect(find.text('0 dari 3 hadist'), findsOneWidget);
    expect(find.text('BELUM'), findsOneWidget);
  });

  testWidgets('tanggal Indonesia tampil di kepala', (tester) async {
    await pumpApp(tester);
    expect(find.text('JUM · 09 OKT 2026'), findsOneWidget);
  });

  testWidgets('lepas sebelum penuh: tidak terjadi apa-apa', (tester) async {
    await pumpApp(tester);
    final g = await tester.startGesture(tester.getCenter(find.text('TAHAN')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Terus tahan…'.toUpperCase()), findsOneWidget);
    await g.up();
    await tester.pumpAndSettle();
    expect(find.text('Hadist hari ini'.toUpperCase()), findsNothing);
    expect(find.text('TAHAN'), findsOneWidget);
  });

  testWidgets('tahan penuh membuka pembaca dan menghilangkan kartu petunjuk', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    await holdToOpen(tester);
    expect(find.text('HADIST HARI INI'), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
    expect(app.progress.showHint, isFalse);
    expect(app.progress.count, 1);
  });

  testWidgets('kartu izin tampil sekali pada pembukaan pertama', (
    tester,
  ) async {
    final app = await pumpApp(tester, saved: const {});
    await tester.pumpAndSettle();
    expect(find.text('BOLEH KAMI INGATKAN TIAP PAGI?'), findsOneWidget);
    expect(
      find.text(
        'Satu notifikasi sehari pukul 07:00 supaya kamu tidak lupa membaca.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Izinkan'));
    await tester.pumpAndSettle();
    expect(app.reminder.permissionAsked, isTrue);
    expect(app.reminder.isOn, isTrue);
    expect(find.text('BOLEH KAMI INGATKAN TIAP PAGI?'), findsNothing);
  });

  testWidgets('kemarin terlewat: pesan ramah dan angka sebelumnya dicoret', (
    tester,
  ) async {
    await pumpApp(
      tester,
      saved: const {
        'permissionAsked': true,
        'hintSeen': true,
        'streak': 18,
        'best': 31,
        'lastSuccess': '2026-10-06',
        'day': '2026-10-06',
        'count': 3,
      },
    );
    expect(
      find.textContaining(
        'Kemarin terlewat. Tidak apa-apa.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.textContaining('18 hari', findRichText: true), findsOneWidget);
    expect(find.text('TERBAIK 31'), findsNothing);
    expect(find.text('Terbaik 31'), findsOneWidget);
  });

  testWidgets('hari ini selesai: BACA LAGI dan banner selesai', (tester) async {
    await pumpApp(
      tester,
      saved: const {
        'permissionAsked': true,
        'hintSeen': true,
        'streak': 19,
        'best': 31,
        'lastSuccess': '2026-10-09',
        'day': '2026-10-09',
        'count': 3,
      },
    );
    expect(find.text('BACA LAGI'), findsOneWidget);
    expect(
      find.textContaining('Hari ini selesai.', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('SELESAI'), findsOneWidget);
    expect(find.text('3 dari 3 hadist'), findsOneWidget);
  });

  testWidgets('ikon pengaturan membuka Pengaturan', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('PENGATURAN'), findsOneWidget);
    expect(find.text('Ingatkan saya'), findsOneWidget);
  });

  group('sapaan', () {
    testWidgets('tamu: "Selamat pagi"', (tester) async {
      await pumpApp(tester);
      expect(find.text('SELAMAT PAGI'), findsOneWidget);
    });

    testWidgets('sudah masuk: "Pagi, {nama}"', (tester) async {
      await pumpApp(
        tester,
        authAvailable: true,
        signedIn: fulan,
        saved: const {'permissionAsked': true, 'nickname': 'Fulan'},
      );
      expect(find.text('PAGI, FULAN'), findsOneWidget);
    });

    testWidgets('mengikuti jam: sore', (tester) async {
      await pumpApp(tester, now: DateTime(2026, 10, 9, 16));
      expect(find.text('SELAMAT SORE'), findsOneWidget);
    });

    testWidgets('nama panjang dipotong satu baris tanpa meluap', (
      tester,
    ) async {
      await pumpApp(
        tester,
        authAvailable: true,
        signedIn: fulan,
        saved: const {
          'permissionAsked': true,
          'nickname': 'NamaYangSangatPanjangSekali',
        },
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('PAGI, NAMA'), findsOneWidget);
    });
  });
}
