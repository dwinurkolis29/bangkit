import 'dart:async';

import 'package:bangkit/core/account/auth_gateway.dart';
import 'package:bangkit/core/sync/cloud_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('pembukaan pertama', () {
    testWidgets('Firebase siap: layar Masuk tampil, bukan Beranda', (
      tester,
    ) async {
      await pumpApp(tester, authAvailable: true, logicalHeight: 1400);
      expect(find.text('SELAMAT DATANG KEMBALI.'), findsOneWidget);
      expect(find.text('Masuk dengan Google'), findsOneWidget);
      expect(find.text('Lewati, pakai tanpa akun'), findsOneWidget);
      expect(find.text('TAHAN'), findsNothing);
    });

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
        logicalHeight: 1400,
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
        logicalHeight: 1400,
        signedIn: fulan,
      );
      expect(find.text("ASSALAMU'ALAIKUM"), findsOneWidget);
    });
  });

  group('layar Masuk', () {
    testWidgets('beralih ke Daftar mengubah teks dan tombol', (tester) async {
      await pumpApp(tester, authAvailable: true, logicalHeight: 1400);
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

    testWidgets('Lewati: ke Beranda, kartu izin tampil, tidak ditanya lagi', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        authAvailable: true,
        logicalHeight: 1400,
        saved: const {},
      );
      await tester.tap(find.text('Lewati, pakai tanpa akun'));
      await tester.pumpAndSettle();
      expect(find.text('BOLEH KAMI INGATKAN TIAP PAGI?'), findsOneWidget);
      expect(app.account.needsAuth, isFalse);
      expect(app.auth.signIns, 0);
    });

    testWidgets('keadaan memuat: tombol "Menghubungkan…" dan nonaktif', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        authAvailable: true,
        logicalHeight: 1400,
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

    testWidgets('gagal masuk: kotak peringatan, bisa coba lagi', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        authAvailable: true,
        logicalHeight: 1400,
      );
      app.auth.failWith = const AuthFailed('network');
      await tester.tap(find.text('Masuk dengan Google'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Gagal masuk dengan Google.', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Periksa koneksi internet', findRichText: true),
        findsOneWidget,
      );

      await tester.tap(find.text('Masuk dengan Google'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Gagal masuk dengan Google.', findRichText: true),
        findsNothing,
      );
      expect(find.text("ASSALAMU'ALAIKUM"), findsOneWidget);
    });

    testWidgets(
      'dibatalkan di pemilih akun: tetap di layar Masuk tanpa pesan',
      (tester) async {
        final app = await pumpApp(
          tester,
          authAvailable: true,
          logicalHeight: 1400,
        );
        app.auth.failWith = const AuthCancelled();
        await tester.tap(find.text('Masuk dengan Google'));
        await tester.pumpAndSettle();
        expect(find.text('SELAMAT DATANG KEMBALI.'), findsOneWidget);
        expect(
          find.textContaining('Gagal masuk', findRichText: true),
          findsNothing,
        );
      },
    );

    testWidgets('kebijakan privasi bisa dibuka dari layar Masuk', (
      tester,
    ) async {
      await pumpApp(tester, authAvailable: true, logicalHeight: 1400);
      await tester.tapOnText(find.textRange.ofSubstring('Kebijakan Privasi'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Akun itu pilihan'), findsOneWidget);
    });
  });

  group('akun baru', () {
    testWidgets('profil: nama Google tampil, nama panggilan terisi usulan', (
      tester,
    ) async {
      await pumpApp(tester, authAvailable: true, logicalHeight: 1400);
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
          logicalHeight: 1400,
          saved: const {},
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
  });

  group('akun lama', () {
    testWidgets('masuk: hari berturut-turut dari cloud tampil di Beranda', (
      tester,
    ) async {
      await pumpApp(
        tester,
        authAvailable: true,
        logicalHeight: 1400,
        cloudData: {
          'u1': CloudProfile(
            nickname: 'Fulan',
            streak: 18,
            best: 31,
            lastSuccess: DateTime(2026, 10, 8),
          ),
        },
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
    });
  });
}
