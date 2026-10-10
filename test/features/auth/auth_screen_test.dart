import 'dart:async';

import 'package:bangkit/core/account/auth_gateway.dart';
import 'package:bangkit/core/sync/cloud_profile.dart';
import 'package:bangkit/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

const _tall = 1400.0;

void main() {
  group('pembukaan pertama', () {
    testWidgets(
      'Firebase siap: layar Masuk tampil dengan Lewati di kanan atas',
      (tester) async {
        await pumpApp(tester, authAvailable: true, logicalHeight: _tall);
        expect(find.text('SELAMAT DATANG KEMBALI.'), findsOneWidget);
        expect(find.text('Masuk dengan Google'), findsOneWidget);
        expect(find.text('Lewati'), findsOneWidget);
        expect(find.text('Lewati, pakai tanpa akun'), findsNothing);
        expect(find.bySemanticsLabel('Kembali ke Pengaturan'), findsNothing);
        expect(find.text('TAHAN'), findsNothing);
      },
    );

    testWidgets(
      'Firebase belum dikonfigurasi: langsung Beranda tanpa layar Masuk',
      (tester) async {
        await pumpApp(tester);
        expect(find.text('TAHAN'), findsOneWidget);
        expect(find.text('SELAMAT DATANG KEMBALI.'), findsNothing);
      },
    );

    testWidgets('sudah masuk: langsung Beranda', (tester) async {
      await pumpApp(
        tester,
        authAvailable: true,
        signedIn: fulan,
        saved: const {'permissionAsked': true, 'nickname': 'Fulan'},
      );
      expect(find.text('TAHAN'), findsOneWidget);
    });

    testWidgets('masuk tapi nama belum diisi: lanjut ke layar profil', (
      tester,
    ) async {
      await pumpApp(
        tester,
        authAvailable: true,
        signedIn: fulan,
        logicalHeight: _tall,
      );
      expect(find.text("ASSALAMU'ALAIKUM"), findsOneWidget);
    });
  });

  group('layar Masuk', () {
    testWidgets('beralih ke Daftar mengubah teks dan tombol', (tester) async {
      await pumpApp(tester, authAvailable: true, logicalHeight: _tall);
      expect(find.text('Belum punya akun?'), findsOneWidget);
      await tester.tap(find.text('Daftar'));
      await tester.pump();
      expect(find.text('MULAI HARI PERTAMAMU.'), findsOneWidget);
      expect(find.text('Daftar dengan Google'), findsOneWidget);
      expect(find.text('Sudah punya akun?'), findsOneWidget);

      await tester.tap(find.text('Masuk'));
      await tester.pump();
      expect(find.text('Masuk dengan Google'), findsOneWidget);
    });

    testWidgets(
      'Lewati: ke Beranda tamu, kartu izin tampil, tidak ditanya lagi',
      (tester) async {
        final app = await pumpApp(
          tester,
          authAvailable: true,
          saved: const {},
          logicalHeight: _tall,
        );
        await tester.tap(find.text('Lewati'));
        await tester.pumpAndSettle();
        expect(find.text('BOLEH KAMI INGATKAN TIAP PAGI?'), findsOneWidget);
        expect(app.account.needsAuth, isFalse);
        expect(app.auth.signIns, 0);
      },
    );

    testWidgets('keadaan memuat: tombol "Menghubungkan…" dan nonaktif', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        authAvailable: true,
        logicalHeight: _tall,
      );
      app.auth.gate = Completer<void>();
      await tester.tap(find.text('Masuk dengan Google'));
      await tester.pump();
      expect(find.text('Menghubungkan…'), findsOneWidget);

      await tester.tap(find.text('Menghubungkan…'));
      await tester.pump();
      expect(app.auth.signIns, 1, reason: 'ketukan saat memuat diabaikan');

      app.auth.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text("ASSALAMU'ALAIKUM"), findsOneWidget);
    });

    testWidgets('gagal karena internet: pesan khusus tanpa koneksi', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        authAvailable: true,
        logicalHeight: _tall,
      );
      app.auth.failWith = const AuthFailed('x', network: true);
      await tester.tap(find.text('Masuk dengan Google'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Tidak ada koneksi internet.', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Sambungkan ke Wi-Fi', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets(
      'data akun tak terjangkau (offline) dianggap gagal karena internet',
      (tester) async {
        final app = await pumpApp(
          tester,
          authAvailable: true,
          logicalHeight: _tall,
        );
        app.cloud.readOffline = true;
        await tester.tap(find.text('Masuk dengan Google'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining(
            'Tidak ada koneksi internet.',
            findRichText: true,
          ),
          findsOneWidget,
        );
        expect(app.account.isSignedIn, isFalse);
      },
    );

    testWidgets(
      'gagal karena hal lain: pesan kesalahan di pihak kami, bisa coba lagi',
      (tester) async {
        final app = await pumpApp(
          tester,
          authAvailable: true,
          logicalHeight: _tall,
        );
        app.auth.failWith = const AuthFailed('boom');
        await tester.tap(find.text('Masuk dengan Google'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Gagal masuk dengan Google.', findRichText: true),
          findsOneWidget,
        );
        expect(
          find.textContaining('kesalahan di pihak kami', findRichText: true),
          findsOneWidget,
        );
        expect(
          find.textContaining('koneksi internet', findRichText: true),
          findsNothing,
        );

        await tester.tap(find.text('Masuk dengan Google'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Gagal masuk dengan Google.', findRichText: true),
          findsNothing,
        );
        expect(find.text("ASSALAMU'ALAIKUM"), findsOneWidget);
      },
    );

    testWidgets(
      'izin Firestore ditolak: pesan kesalahan lain, bukan internet',
      (tester) async {
        final app = await pumpApp(
          tester,
          authAvailable: true,
          logicalHeight: _tall,
        );
        app.cloud.failRead = true;
        await tester.tap(find.text('Masuk dengan Google'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('kesalahan di pihak kami', findRichText: true),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'dibatalkan di pemilih akun: tetap di layar Masuk tanpa pesan',
      (tester) async {
        final app = await pumpApp(
          tester,
          authAvailable: true,
          logicalHeight: _tall,
        );
        app.auth.failWith = const AuthCancelled();
        await tester.tap(find.text('Masuk dengan Google'));
        await tester.pumpAndSettle();
        expect(find.text('SELAMAT DATANG KEMBALI.'), findsOneWidget);
        expect(
          find.textContaining('Gagal masuk', findRichText: true),
          findsNothing,
        );
        expect(
          find.textContaining('koneksi', findRichText: true),
          findsNothing,
        );
      },
    );

    testWidgets('kebijakan privasi bisa dibuka dari layar Masuk', (
      tester,
    ) async {
      await pumpApp(tester, authAvailable: true, logicalHeight: _tall);
      await tester.tapOnText(find.textRange.ofSubstring('Kebijakan Privasi'));
      await tester.pumpAndSettle();
      expect(find.text('KEBIJAKAN PRIVASI'), findsOneWidget);
      expect(find.text('YANG DISIMPAN'), findsOneWidget);
    });
  });

  group('dibuka dari Pengaturan', () {
    Future<AppHarness> openAuthFromSettings(WidgetTester tester) async {
      final app = await pumpApp(
        tester,
        authAvailable: true,
        saved: const {'permissionAsked': true, 'authSkipped': true},
        logicalHeight: _tall,
      );
      await tester.tap(find.bySemanticsLabel('Pengaturan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Masuk dengan Google'));
      await tester.pumpAndSettle();
      return app;
    }

    testWidgets('panah kembali, tanpa Lewati, teks khusus Pengaturan', (
      tester,
    ) async {
      await openAuthFromSettings(tester);
      expect(find.text('SIMPAN KEMAJUANMU.'), findsOneWidget);
      expect(find.text('MASUK · DARI PENGATURAN'), findsOneWidget);
      expect(find.bySemanticsLabel('Kembali ke Pengaturan'), findsOneWidget);
      expect(find.text('Lewati'), findsNothing);

      await tester.tap(find.text('Daftar'));
      await tester.pump();
      expect(find.text('BUAT AKUN.'), findsOneWidget);
      expect(
        find.textContaining('akan dipindahkan ke akun barumu'),
        findsOneWidget,
      );
    });

    testWidgets('panah kembali pulang ke Pengaturan', (tester) async {
      await openAuthFromSettings(tester);
      await tester.tap(find.bySemanticsLabel('Kembali ke Pengaturan'));
      await tester.pumpAndSettle();
      expect(find.text('PENGATURAN'), findsOneWidget);
    });
  });

  group('akun baru', () {
    testWidgets('profil: nama Google tampil, nama panggilan terisi usulan', (
      tester,
    ) async {
      await pumpApp(tester, authAvailable: true, logicalHeight: _tall);
      await tester.tap(find.text('Masuk dengan Google'));
      await tester.pumpAndSettle();

      expect(find.text('Fulan Ahmad'), findsOneWidget);
      expect(find.text('fulan.ahmad@gmail.com'), findsOneWidget);
      expect(find.text('FA'), findsOneWidget);
      expect(
        find.text('Fulan'),
        findsOneWidget,
        reason: 'usulan nama panggilan di kolom isian',
      );
    });

    testWidgets(
      'Mulai hari pertama: simpan nama, ke Beranda, kartu izin muncul',
      (tester) async {
        final app = await pumpApp(
          tester,
          authAvailable: true,
          saved: const {},
          logicalHeight: _tall,
        );
        await tester.tap(find.text('Masuk dengan Google'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Ahmad');
        await tester.tap(find.text('Mulai hari pertama'));
        await tester.pumpAndSettle();

        expect(app.account.nickname, 'Ahmad');
        expect(app.cloud.data['u1']!.nickname, 'Ahmad');
        expect(find.text('BOLEH KAMI INGATKAN TIAP PAGI?'), findsOneWidget);
      },
    );

    testWidgets('nama panggilan dibatasi 20 huruf', (tester) async {
      await pumpApp(tester, authAvailable: true, logicalHeight: _tall);
      await tester.tap(find.text('Masuk dengan Google'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'x' * 40);
      await tester.pump();
      expect(
        tester
            .widget<TextField>(find.byType(TextField))
            .controller!
            .text
            .length,
        20,
      );
    });
  });

  group('akun lama', () {
    final remote = {
      'u1': CloudProfile(
        nickname: 'Fulan',
        streak: 18,
        best: 31,
        lastSuccess: DateTime(2026, 10, 8),
        reminderOn: true,
        reminderHour: 21,
        reminderMinute: 0,
      ),
    };

    testWidgets(
      'masuk: Beranda menampilkan hari dipulihkan dan sapaan bernama',
      (tester) async {
        await pumpApp(
          tester,
          authAvailable: true,
          cloudData: remote,
          logicalHeight: _tall,
        );
        await tester.tap(find.text('Masuk dengan Google'));
        await tester.pumpAndSettle();

        expect(
          find.text("ASSALAMU'ALAIKUM"),
          findsNothing,
          reason: 'tanpa langkah profil',
        );
        expect(find.text('18'), findsOneWidget);
        expect(find.text('Terbaik 31'), findsOneWidget);
        expect(find.text('PAGI, FULAN'), findsOneWidget);
        expect(find.text('18 hari berturut-turut dipulihkan.'), findsOneWidget);
        expect(
          find.text('Digabung dengan bacaan di ponsel ini.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('banner dipulihkan bisa ditutup', (tester) async {
      await pumpApp(
        tester,
        authAvailable: true,
        cloudData: remote,
        logicalHeight: _tall,
      );
      await tester.tap(find.text('Masuk dengan Google'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is BkIconButton && w.semanticLabel == 'Tutup',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('18 hari berturut-turut dipulihkan.'), findsNothing);
    });

    testWidgets('pengaturan pengingat dari akun menggantikan milik ponsel', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        authAvailable: true,
        cloudData: remote,
        logicalHeight: _tall,
      );
      await tester.tap(find.text('Masuk dengan Google'));
      await tester.pumpAndSettle();
      expect((app.reminder.hour, app.reminder.minute), (21, 0));
    });

    testWidgets('akun lama tanpa kemajuan: tidak ada banner dipulihkan', (
      tester,
    ) async {
      await pumpApp(
        tester,
        authAvailable: true,
        cloudData: {
          'u1': const CloudProfile(nickname: 'Fulan', streak: 0, best: 0),
        },
        logicalHeight: _tall,
      );
      await tester.tap(find.text('Masuk dengan Google'));
      await tester.pumpAndSettle();
      expect(find.textContaining('dipulihkan'), findsNothing);
    });
  });
}
