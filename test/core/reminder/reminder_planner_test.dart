import 'package:bangkit/core/progress/progress.dart';
import 'package:bangkit/core/reminder/reminder_planner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 10, 9);

  List<ReminderSlot> plan(Progress p, DateTime now, {int days = 7}) =>
      ReminderPlanner.plan(
        progress: p,
        now: now,
        hour: 7,
        minute: 0,
        days: days,
      );

  group('plan', () {
    test('sebelum jam pengingat: hari ini ikut dijadwalkan', () {
      final slots = plan(const Progress(), DateTime(2026, 10, 9, 6));
      expect(slots.length, 7);
      expect(slots.first.at, DateTime(2026, 10, 9, 7));
    });

    test('lewat jam pengingat: mulai besok', () {
      final slots = plan(const Progress(), DateTime(2026, 10, 9, 8));
      expect(slots.length, 6);
      expect(slots.first.at, DateTime(2026, 10, 10, 7));
    });

    test('hari ini sudah selesai: pengingat hari ini dilewati', () {
      final done = Progress(
        streak: 3,
        best: 3,
        lastSuccess: today,
        day: today,
        count: 3,
      );
      final slots = plan(done, DateTime(2026, 10, 9, 6));
      expect(slots.first.at, DateTime(2026, 10, 10, 7));
    });

    test('id unik per hari', () {
      final ids = plan(
        const Progress(),
        DateTime(2026, 10, 9, 6),
      ).map((s) => s.id);
      expect(ids.toSet().length, ids.length);
    });
  });

  group('messageFor', () {
    test('pengguna baru: ajakan pagi', () {
      expect(
        ReminderPlanner.messageFor(const Progress(), today),
        contains('Pagi!'),
      );
    });

    test('hari terlewat: ajakan mulai lagi', () {
      final p = Progress(
        streak: 18,
        best: 31,
        lastSuccess: DateTime(2026, 10, 5),
      );
      expect(ReminderPlanner.messageFor(p, today), contains('Mulai lagi'));
    });

    test('streak hidup pada hari ganjil: menyebut jumlah hari', () {
      // 9 Okt ganjil; kemarin berhasil.
      final p = Progress(
        streak: 18,
        best: 31,
        lastSuccess: DateTime(2026, 10, 8),
      );
      final msg = ReminderPlanner.messageFor(p, today);
      expect(msg, contains('18 hari berturut-turut'));
      expect(msg, contains('hari ke-19'));
    });

    test('streak hidup pada hari genap: ajakan pagi (diputar bergantian)', () {
      final p = Progress(
        streak: 18,
        best: 31,
        lastSuccess: DateTime(2026, 10, 9),
      );
      expect(
        ReminderPlanner.messageFor(p, DateTime(2026, 10, 10)),
        contains('Pagi!'),
      );
    });
  });

  group('dengan nama panggilan', () {
    test('ajakan pagi menyapa nama', () {
      expect(
        ReminderPlanner.messageFor(const Progress(), today, nickname: 'Fulan'),
        startsWith('Pagi, Fulan!'),
      );
    });

    test('jumlah hari berturut-turut menyebut nama di depan', () {
      final p = Progress(
        streak: 18,
        best: 31,
        lastSuccess: DateTime(2026, 10, 8),
      );
      expect(
        ReminderPlanner.messageFor(p, today, nickname: 'Fulan'),
        startsWith('Fulan, 18 hari berturut-turut.'),
      );
    });

    test('mulai lagi menyebut nama', () {
      final p = Progress(
        streak: 18,
        best: 31,
        lastSuccess: DateTime(2026, 10, 5),
      );
      expect(
        ReminderPlanner.messageFor(p, today, nickname: 'Fulan'),
        startsWith('Fulan, mulai lagi'),
      );
    });

    test('nama kosong diabaikan', () {
      expect(
        ReminderPlanner.messageFor(const Progress(), today, nickname: '  '),
        startsWith('Pagi! '),
      );
    });
  });
}
