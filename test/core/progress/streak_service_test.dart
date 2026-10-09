import 'package:bangkit/core/progress/progress.dart';
import 'package:bangkit/core/progress/streak_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final d = DateTime(2026, 10, 9);
  DateTime day(int offset) => DateTime(2026, 10, 9 + offset);

  group('complete', () {
    test('pertama kali: mulai dari 1', () {
      final r = StreakService.complete(const Progress(), d);
      expect(r.progress.streak, 1);
      expect(r.progress.best, 1);
      expect(r.progress.lastSuccess, d);
      expect(r.increased, isTrue);
    });

    test('hari berurutan: angka bertambah dan terbaik ikut naik', () {
      final p = Progress(streak: 5, best: 5, lastSuccess: day(-1));
      final r = StreakService.complete(p, d);
      expect(r.progress.streak, 6);
      expect(r.progress.best, 6);
    });

    test('hari terlewat: mulai lagi dari 1, terbaik tetap', () {
      final p = Progress(streak: 18, best: 31, lastSuccess: day(-2));
      final r = StreakService.complete(p, d);
      expect(r.progress.streak, 1);
      expect(r.progress.best, 31);
      expect(r.increased, isTrue);
    });

    test('tanggal ponsel diundur ke masa lalu: angka tidak bertambah', () {
      final p = Progress(streak: 5, best: 5, lastSuccess: day(3));
      final r = StreakService.complete(p, d);
      expect(r.progress.streak, 5);
      expect(r.increased, isFalse);
    });

    test('sudah berhasil hari ini: tidak bertambah dua kali', () {
      final p = Progress(streak: 5, best: 5, lastSuccess: d);
      expect(StreakService.complete(p, d).increased, isFalse);
    });

    test('melewati pergantian jam musim panas tetap dihitung sehari', () {
      final p = Progress(
        streak: 2,
        best: 2,
        lastSuccess: DateTime(2026, 3, 28),
      );
      final r = StreakService.complete(p, DateTime(2026, 3, 29, 23, 59));
      expect(r.progress.streak, 3);
    });
  });

  group('effectiveStreak dan isBroken', () {
    test('kemarin berhasil: angka tetap tampil', () {
      final p = Progress(streak: 18, best: 31, lastSuccess: day(-1));
      expect(StreakService.effectiveStreak(p, d), 18);
      expect(StreakService.isBroken(p, d), isFalse);
    });

    test('terlewat: tampil 0 dan ditandai terputus', () {
      final p = Progress(streak: 18, best: 31, lastSuccess: day(-2));
      expect(StreakService.effectiveStreak(p, d), 0);
      expect(StreakService.isBroken(p, d), isTrue);
    });

    test('pengguna baru: 0 dan tidak dianggap terputus', () {
      expect(StreakService.effectiveStreak(const Progress(), d), 0);
      expect(StreakService.isBroken(const Progress(), d), isFalse);
    });

    test('setelah hari ini selesai tidak lagi terputus', () {
      final r = StreakService.complete(
        Progress(streak: 18, best: 31, lastSuccess: day(-5), count: 3),
        d,
      );
      expect(StreakService.isBroken(r.progress, d), isFalse);
      expect(StreakService.effectiveStreak(r.progress, d), 1);
    });
  });

  group('rollover', () {
    test('hari yang sama: objek tidak berubah', () {
      final p = Progress(day: d, count: 2);
      expect(identical(StreakService.rollover(p, d), p), isTrue);
    });

    test(
      'ganti hari: hitungan hadist kembali 0, hari berturut-turut dijaga',
      () {
        final p = Progress(
          streak: 4,
          best: 9,
          lastSuccess: day(-1),
          day: day(-1),
          count: 3,
        );
        final r = StreakService.rollover(p, d);
        expect(r.count, 0);
        expect(r.day, d);
        expect(r.streak, 4);
        expect(r.best, 9);
      },
    );
  });

  group('merge dengan salinan cloud', () {
    Progress local({
      int streak = 0,
      int best = 0,
      DateTime? last,
      int count = 0,
    }) => Progress(
      streak: streak,
      best: best,
      lastSuccess: last,
      day: d,
      count: count,
    );
    Progress remote({int streak = 0, int best = 0, DateTime? last}) =>
        Progress(streak: streak, best: best, lastSuccess: last);

    test('yang berhasil paling baru menang', () {
      final r = StreakService.merge(
        local(streak: 3, best: 3, last: day(-2)),
        remote(streak: 18, best: 31, last: day(-1)),
        d,
      );
      expect(r.streak, 18);
      expect(r.lastSuccess, day(-1));
    });

    test('ponsel lebih baru dari cloud: ponsel menang', () {
      final r = StreakService.merge(
        local(streak: 5, best: 5, last: day(-1)),
        remote(streak: 4, best: 9, last: day(-2)),
        d,
      );
      expect(r.streak, 5);
    });

    test('angka terbaik selalu yang terbesar dari keduanya', () {
      final r = StreakService.merge(
        local(streak: 2, best: 12, last: day(-1)),
        remote(streak: 1, best: 31, last: day(-5)),
        d,
      );
      expect(r.best, 31);
    });

    test('akun baru di ponsel yang sudah punya data: data ponsel dibawa', () {
      final r = StreakService.merge(
        local(streak: 7, best: 7, last: day(-1)),
        remote(),
        d,
      );
      expect(r.streak, 7);
    });

    test('ponsel kosong, cloud punya data: data cloud dipakai', () {
      final r = StreakService.merge(
        local(),
        remote(streak: 18, best: 31, last: day(-1)),
        d,
      );
      expect(r.streak, 18);
      expect(r.best, 31);
    });

    test(
      'perangkat lain sudah menyelesaikan hari ini: ponsel ikut selesai',
      () {
        final r = StreakService.merge(
          local(streak: 18, best: 31, last: day(-1), count: 1),
          remote(streak: 19, best: 31, last: d),
          d,
        );
        expect(r.streak, 19);
        expect(r.count, 3);
        expect(r.isDone, isTrue);
      },
    );

    test('tanggal sama: streak lebih besar menang', () {
      final r = StreakService.merge(
        local(streak: 4, best: 4, last: day(-1)),
        remote(streak: 6, best: 6, last: day(-1)),
        d,
      );
      expect(r.streak, 6);
    });
  });
}
