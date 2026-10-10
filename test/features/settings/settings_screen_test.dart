import 'dart:async';

import 'package:bangkit/core/account/auth_gateway.dart';
import 'package:bangkit/core/sync/cloud_profile.dart';
import 'package:bangkit/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

const _tall = 1600.0;
const _signedSaved = {'permissionAsked': true, 'nickname': 'Fulan'};

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Pengaturan'));
  await tester.pumpAndSettle();
}

/// Toast bertahan 2,6 dtk; biarkan lewat agar tidak ada timer menggantung.
Future<void> flushToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

Future<AppHarness> signedInSettings(
  WidgetTester tester, {
  Map<String, Object> saved = _signedSaved,
  Map<String, CloudProfile> cloudData = const {},
}) async {
  final app = await pumpApp(
    tester,
    authAvailable: true,
    signedIn: fulan,
    saved: saved,
    cloudData: cloudData,
    logicalHeight: _tall,
  );
  await openSettings(tester);
  return app;
}

/// Menyiapkan keadaan offline: penulisan tertahan lebih dari batas sehingga status
/// berubah "belum terkirim".
Future<Completer<void>> goOffline(WidgetTester tester, AppHarness app) async {
  final gate = Completer<void>();
  app.cloud.writeGate = gate;
  app.account.updateNickname('Fulan');
  await tester.pump(const Duration(milliseconds: 150));
  return gate;
}

void main() {
  group('pengingat', () {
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

    testWidgets('matikan sakelar: jam meredup dan jadwal kosong', (
      tester,
    ) async {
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

    testWidgets('ganti jam saat masuk: ikut disimpan ke akun', (tester) async {
      final app = await signedInSettings(
        tester,
        cloudData: {
          'u1': const CloudProfile(nickname: 'Fulan', streak: 0, best: 0),
        },
      );
      await tester.tap(find.text('07:00'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('05:00'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan · 05:00'));
      await tester.pumpAndSettle();

      final saved = app.cloud.data['u1']!;
      expect(
        (saved.reminderHour, saved.reminderMinute, saved.reminderOn),
        (5, 0, true),
      );
    });
  });

  group('kebijakan privasi', () {
    testWidgets(
      'isi ringkasan, tanggal, catatan draf, dan tombol versi lengkap',
      (tester) async {
        await pumpApp(tester, logicalHeight: _tall);
        await openSettings(tester);
        await tester.tap(find.text('Kebijakan privasi'));
        await tester.pumpAndSettle();

        expect(find.text('DIPERBARUI 10 OKT 2026'), findsOneWidget);
        expect(find.text('KEBIJAKAN PRIVASI'), findsOneWidget);
        for (final t in [
          'YANG DISIMPAN',
          'YANG TIDAK DISIMPAN',
          'TANPA AKUN',
          'MENGHAPUS DATA',
        ]) {
          expect(find.text(t), findsOneWidget, reason: t);
        }
        expect(
          find.textContaining('Nama dan email dari akun Google'),
          findsOneWidget,
        );
        expect(find.textContaining('draf desain'), findsOneWidget);
        expect(find.text('Baca versi lengkap'), findsOneWidget);
      },
    );

    testWidgets(
      'versi lengkap gagal dibuka tidak membuat aplikasi crash; Tutup menutup sheet',
      (tester) async {
        await pumpApp(tester, logicalHeight: _tall);
        await openSettings(tester);
        await tester.tap(find.text('Kebijakan privasi'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Baca versi lengkap'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.bySemanticsLabel('Tutup'));
        await tester.pumpAndSettle();
        expect(find.text('YANG DISIMPAN'), findsNothing);
      },
    );
  });

  group('laporkan kesalahan hadist', () {
    testWidgets('tombol Tutup di kepala sheet tanpa garis tepi', (
      tester,
    ) async {
      await pumpApp(tester, logicalHeight: _tall);
      await openSettings(tester);
      await tester.tap(find.text('Laporkan kesalahan hadist'));
      await tester.pumpAndSettle();
      final box = tester.widget<Container>(
        find
            .descendant(
              of: find.byWidgetPredicate(
                (w) => w is BkIconButton && w.semanticLabel == 'Tutup',
              ),
              matching: find.byType(Container),
            )
            .first,
      );
      expect((box.decoration as BoxDecoration).border, isNull);
    });

    testWidgets('pilih hadist, jenis, keterangan → terkirim dan toast', (
      tester,
    ) async {
      final app = await pumpApp(tester, logicalHeight: _tall);
      await openSettings(tester);
      await tester.tap(find.text('Laporkan kesalahan hadist'));
      await tester.pumpAndSettle();

      expect(find.text('LAPORKAN KESALAHAN'), findsOneWidget);
      expect(find.text('Teks Arab'), findsOneWidget);
      expect(find.text('Terjemahan'), findsOneWidget);
      expect(find.text('Sumber atau derajat'), findsOneWidget);
      expect(find.text('Lainnya'), findsOneWidget);

      await tester.tap(find.text('2 / 3'));
      await tester.tap(find.text('Teks Arab'));
      await tester.enterText(find.byType(TextField), 'kata ketiga tertukar');
      await tester.tap(find.text('Kirim laporan'));
      await tester.pumpAndSettle();

      final hadith = app.progress.todayHadith[1];
      expect(app.reports.sent, hasLength(1));
      final r = app.reports.sent.single;
      expect((r.hadithId, r.hadithSource), (hadith.id, hadith.source));
      expect(r.type.name, 'arabic');
      expect(r.note, 'kata ketiga tertukar');
      expect(find.text('Laporan terkirim. Terima kasih.'), findsOneWidget);
      expect(find.text('LAPORKAN KESALAHAN'), findsNothing);
      await flushToast(tester);
    });

    testWidgets(
      'bawaan: hadist 1 dan jenis Terjemahan, keterangan boleh kosong',
      (tester) async {
        final app = await pumpApp(tester, logicalHeight: _tall);
        await openSettings(tester);
        await tester.tap(find.text('Laporkan kesalahan hadist'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kirim laporan'));
        await tester.pumpAndSettle();

        final r = app.reports.sent.single;
        expect(r.hadithId, app.progress.todayHadith[0].id);
        expect(r.type.name, 'translation');
        expect(r.note, isEmpty);
        await flushToast(tester);
      },
    );

    testWidgets(
      'tanpa Firebase: pesan belum bisa dikirim, sheet tetap terbuka',
      (tester) async {
        final app = await pumpApp(
          tester,
          reportsAvailable: false,
          logicalHeight: _tall,
        );
        await openSettings(tester);
        await tester.tap(find.text('Laporkan kesalahan hadist'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kirim laporan'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining(
            'Laporan belum bisa dikirim.',
            findRichText: true,
          ),
          findsOneWidget,
        );
        expect(app.reports.sent, isEmpty);
      },
    );
  });

  group('belum masuk (tamu)', () {
    testWidgets('tanpa Firebase: bagian Akun tidak tampil, footer tamu', (
      tester,
    ) async {
      await pumpApp(tester, logicalHeight: _tall);
      await openSettings(tester);
      expect(find.text('AKUN'), findsNothing);
      expect(find.text('Masuk dengan Google'), findsNothing);
      expect(
        find.text(
          'Belum masuk\nSemua data tersimpan di ponsel ini',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
    });

    testWidgets('ajakan Masuk dengan logo Google dan keterangan', (
      tester,
    ) async {
      await pumpApp(
        tester,
        authAvailable: true,
        saved: const {'permissionAsked': true, 'authSkipped': true},
        logicalHeight: _tall,
      );
      await openSettings(tester);
      expect(find.text('AKUN'), findsOneWidget);
      expect(find.text('Masuk dengan Google'), findsOneWidget);
      expect(find.text('Simpan hari berturut-turut ke akun'), findsOneWidget);
      expect(find.byType(BkGoogleLogo), findsOneWidget);
      expect(find.text('Keluar'), findsNothing);
      expect(find.text('Hapus akun'), findsNothing);
    });

    testWidgets('ketuk membuka layar Masuk dari Pengaturan', (tester) async {
      await pumpApp(
        tester,
        authAvailable: true,
        saved: const {'permissionAsked': true, 'authSkipped': true},
        logicalHeight: _tall,
      );
      await openSettings(tester);
      await tester.tap(find.text('Masuk dengan Google'));
      await tester.pumpAndSettle();
      expect(find.text('SIMPAN KEMAJUANMU.'), findsOneWidget);
    });
  });

  group('sudah masuk', () {
    testWidgets('kartu akun: nama, email, status sinkron, baris akun, footer', (
      tester,
    ) async {
      await signedInSettings(tester);
      expect(find.text('Fulan Ahmad'), findsOneWidget);
      expect(find.text('fulan.ahmad@gmail.com'), findsOneWidget);
      expect(find.text('FA'), findsOneWidget);
      expect(find.text('Tersinkron'), findsOneWidget);
      expect(find.text('Nama panggilan'), findsOneWidget);
      expect(find.text('Fulan'), findsOneWidget);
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

    testWidgets('Keluar bernada biasa (ink), Hapus akun merah', (tester) async {
      await signedInSettings(tester);
      Color colorOf(String text) =>
          tester.widget<Text>(find.text(text)).style!.color!;
      expect(colorOf('Keluar'), const Color(0xFF171515));
      expect(colorOf('Hapus akun'), const Color(0xFFB3261E));
    });

    testWidgets(
      'offline: status berubah merah dengan jumlah perubahan, pulih saat terkirim',
      (tester) async {
        final app = await signedInSettings(tester);
        final gate = await goOffline(tester, app);
        expect(
          find.text('Offline · 1 perubahan belum terkirim'),
          findsOneWidget,
        );
        expect(find.text('Tersinkron'), findsNothing);

        gate.complete();
        await tester.pumpAndSettle();
        expect(find.text('Tersinkron'), findsOneWidget);
      },
    );
  });

  group('nama panggilan', () {
    testWidgets('sheet terisi nama sekarang, penghitung dan keterangan', (
      tester,
    ) async {
      await signedInSettings(tester);
      await tester.tap(find.text('Nama panggilan'));
      await tester.pumpAndSettle();
      expect(find.text('NAMA PANGGILAN'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Fulan',
      );
      expect(find.text('5/20'), findsOneWidget);
      expect(
        find.text('Dipakai di sapaan Beranda dan notifikasi.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Simpan: nama baru tersimpan di ponsel dan akun, toast tampil',
      (tester) async {
        final app = await signedInSettings(tester);
        await tester.tap(find.text('Nama panggilan'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), '  Budi  ');
        await tester.tap(find.text('Simpan'));
        await tester.pumpAndSettle();

        expect(app.account.nickname, 'Budi');
        expect(app.cloud.data['u1']!.nickname, 'Budi');
        expect(find.text('Nama panggilan disimpan.'), findsOneWidget);
        expect(find.text('Budi'), findsOneWidget);
        await flushToast(tester);
      },
    );

    testWidgets('kosong: Simpan nonaktif dan tidak menyimpan', (tester) async {
      final app = await signedInSettings(tester);
      await tester.tap(find.text('Nama panggilan'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(app.account.nickname, 'Fulan');
      expect(
        find.text('NAMA PANGGILAN'),
        findsOneWidget,
        reason: 'sheet tetap terbuka',
      );
    });

    testWidgets('dibatasi 20 huruf', (tester) async {
      await signedInSettings(tester);
      await tester.tap(find.text('Nama panggilan'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'y' * 40);
      await tester.pump();
      expect(find.text('20/20'), findsOneWidget);
    });
  });

  group('keluar', () {
    testWidgets('konfirmasi: teks, Batal tidak mengeluarkan', (tester) async {
      final app = await signedInSettings(tester);
      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();

      expect(find.text('KELUAR DARI AKUN?'), findsOneWidget);
      expect(
        find.textContaining('Data di ponsel ini akan dihapus'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Perubahan terakhir belum terkirim'),
        findsNothing,
      );

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(app.auth.signOuts, 0);
      expect(find.text('PENGATURAN'), findsOneWidget);
    });

    testWidgets('Keluar: ke layar Masuk dan data ponsel dikosongkan', (
      tester,
    ) async {
      final app = await signedInSettings(
        tester,
        saved: const {
          ..._signedSaved,
          'streak': 7,
          'best': 7,
          'lastSuccess': '2026-10-08',
          'day': '2026-10-08',
          'count': 3,
        },
      );
      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keluar').last);
      await tester.pumpAndSettle();

      expect(find.text('SELAMAT DATANG KEMBALI.'), findsOneWidget);
      expect(app.auth.signOuts, 1);
      expect(app.progress.streak, 0);
    });

    testWidgets('offline: peringatan dan tombol "Tetap keluar"', (
      tester,
    ) async {
      final app = await signedInSettings(tester);
      final gate = await goOffline(tester, app);

      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'Perubahan terakhir belum terkirim.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('Bacaan hari ini akan hilang', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Tetap keluar'), findsOneWidget);

      await tester.tap(find.text('Tetap keluar'));
      await tester.pumpAndSettle();
      expect(app.auth.signOuts, 1);
      expect(find.text('SELAMAT DATANG KEMBALI.'), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
    });
  });

  group('hapus akun', () {
    testWidgets('konfirmasi: daftar yang dihapus sesuai data akun', (
      tester,
    ) async {
      await signedInSettings(
        tester,
        saved: const {
          ..._signedSaved,
          'streak': 18,
          'best': 31,
          'lastSuccess': '2026-10-08',
          'day': '2026-10-08',
          'count': 3,
        },
      );
      await tester.tap(find.text('Hapus akun'));
      await tester.pumpAndSettle();

      expect(find.text('HAPUS AKUN PERMANEN?'), findsOneWidget);
      expect(
        find.text('Tindakan ini tidak bisa dibatalkan. Yang akan dihapus:'),
        findsOneWidget,
      );
      expect(
        find.text('Hari berturut-turut · 18 hari, terbaik 31'),
        findsOneWidget,
      );
      expect(find.text('Nama panggilan dan jam pengingat'), findsOneWidget);
      expect(find.text('Tautan ke fulan.ahmad@gmail.com'), findsOneWidget);
    });

    testWidgets(
      'Hapus akun: akun dan data cloud hilang, layar Masuk dan toast',
      (tester) async {
        final app = await signedInSettings(
          tester,
          cloudData: {
            'u1': const CloudProfile(nickname: 'Fulan', streak: 3, best: 3),
          },
        );
        await tester.tap(find.text('Hapus akun'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hapus akun').last);
        await tester.pumpAndSettle();

        expect(app.auth.reauths, 1);
        expect(app.auth.deletes, 1);
        expect(app.cloud.data, isEmpty);
        expect(find.text('SELAMAT DATANG KEMBALI.'), findsOneWidget);
        expect(
          find.text('Akun dan semua datanya sudah dihapus.'),
          findsOneWidget,
        );
        await flushToast(tester);
      },
    );

    testWidgets('keadaan menghapus: tombol "Menghapus…" dan Batal nonaktif', (
      tester,
    ) async {
      final app = await signedInSettings(tester);
      app.auth.reauthGate = Completer<void>();
      await tester.tap(find.text('Hapus akun'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus akun').last);
      await tester.pump();

      expect(find.text('Menghapus…'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pump();
      expect(
        find.text('HAPUS AKUN PERMANEN?'),
        findsOneWidget,
        reason: 'tidak bisa ditutup saat menghapus',
      );

      app.auth.reauthGate!.complete();
      await tester.pumpAndSettle();
      await flushToast(tester);
    });

    testWidgets('gagal: pesan, akun tetap ada, tombol jadi "Coba lagi"', (
      tester,
    ) async {
      final app = await signedInSettings(tester);
      app.auth.failWith = const AuthFailed('network', network: true);
      await tester.tap(find.text('Hapus akun'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus akun').last);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Gagal menghapus akun.', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Akunmu belum terhapus', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(app.account.isSignedIn, isTrue);

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(app.auth.deletes, 1, reason: 'percobaan kedua berhasil');
      await flushToast(tester);
    });

    testWidgets('konfirmasi Google dibatalkan: sheet tetap tanpa pesan gagal', (
      tester,
    ) async {
      final app = await signedInSettings(tester);
      app.auth.failWith = const AuthCancelled();
      await tester.tap(find.text('Hapus akun'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus akun').last);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Gagal menghapus akun', findRichText: true),
        findsNothing,
      );
      expect(find.text('HAPUS AKUN PERMANEN?'), findsOneWidget);
      expect(app.auth.deletes, 0);
    });

    testWidgets('Batal tidak menghapus apa pun', (tester) async {
      final app = await signedInSettings(tester);
      await tester.tap(find.text('Hapus akun'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(app.auth.deletes, 0);
      expect(find.text('PENGATURAN'), findsOneWidget);
    });
  });

  testWidgets(
    'salin ke papan klip tidak dipakai lagi (laporan memakai Firestore)',
    (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (c) async {
          calls.add(c.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpApp(tester, logicalHeight: _tall);
      await openSettings(tester);
      await tester.tap(find.text('Laporkan kesalahan hadist'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kirim laporan'));
      await tester.pumpAndSettle();
      expect(calls.where((c) => c == 'Clipboard.setData'), isEmpty);
      await flushToast(tester);
    },
  );
}
