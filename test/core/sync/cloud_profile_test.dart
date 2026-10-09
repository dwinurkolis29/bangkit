import 'package:bangkit/core/progress/progress.dart';
import 'package:bangkit/core/sync/cloud_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toMap hanya berisi data minimal (tanpa email dan riwayat)', () {
    final p = CloudProfile.from(
      nickname: 'Fulan',
      progress: Progress(
        streak: 18,
        best: 31,
        lastSuccess: DateTime(2026, 10, 8),
        count: 2,
      ),
    );
    expect(p.toMap(), {
      'nickname': 'Fulan',
      'streak': 18,
      'best': 31,
      'lastSuccess': '2026-10-08',
    });
  });

  test('fromMap membaca angka dan tanggal; kolom hilang jadi bawaan aman', () {
    final p = CloudProfile.fromMap({
      'nickname': 'A',
      'streak': 3,
      'best': 4,
      'lastSuccess': '2026-10-09',
    });
    expect((p.streak, p.best, p.lastSuccess), (3, 4, DateTime(2026, 10, 9)));
    final empty = CloudProfile.fromMap({});
    expect(
      (empty.nickname, empty.streak, empty.best, empty.lastSuccess),
      ('', 0, 0, null),
    );
  });

  test('progress dari cloud tidak membawa hitungan hari ini', () {
    final p = CloudProfile(
      nickname: 'A',
      streak: 3,
      best: 4,
      lastSuccess: DateTime(2026, 10, 9),
    );
    expect(p.progress.count, 0);
  });
}
