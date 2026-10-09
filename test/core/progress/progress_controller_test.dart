import 'package:bangkit/core/progress/progress_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  late DateTime now;

  Future<ProgressController> make([
    Map<String, Object> saved = const {},
  ]) async => ProgressController(
    prefs: await memoryPrefs(saved),
    hadith: fakeHadith(),
    clock: () => now,
  );

  setUp(() => now = DateTime(2026, 10, 9, 8));

  test('membuka 3 hadist menyelesaikan hari dan menambah angka', () async {
    final c = await make({
      'streak': 18,
      'best': 31,
      'lastSuccess': '2026-10-08',
      'day': '2026-10-08',
      'count': 3,
    });
    expect(c.count, 0);
    expect(c.streak, 18);

    expect(c.markShown(0), isFalse);
    expect(c.markShown(1), isFalse);
    expect(c.markShown(2), isTrue);

    expect(c.done, isTrue);
    expect(c.streak, 19);
    expect(c.best, 31);
  });

  test('hadist yang sama dibuka lagi tidak menghitung dua kali', () async {
    final c = await make();
    c.markShown(0);
    expect(c.markShown(0), isFalse);
    expect(c.count, 1);
  });

  test('ditutup di tengah: dilanjutkan dari hadist terakhir', () async {
    final c = await make();
    c.markShown(0);
    c.markShown(1);
    expect(c.readerStartIndex, 2);
  });

  test('hari sudah selesai: pembaca mulai dari awal', () async {
    final c = await make();
    for (var i = 0; i < 3; i++) {
      c.markShown(i);
    }
    expect(c.readerStartIndex, 0);
  });

  test(
    'kemajuan tersimpan dan tidak hilang saat aplikasi ditutup paksa',
    () async {
      final prefs = await memoryPrefs();
      final a = ProgressController(
        prefs: prefs,
        hadith: fakeHadith(),
        clock: () => now,
      );
      for (var i = 0; i < 3; i++) {
        a.markShown(i);
      }
      final b = ProgressController(
        prefs: prefs,
        hadith: fakeHadith(),
        clock: () => now,
      );
      expect(b.streak, 1);
      expect(b.done, isTrue);
    },
  );

  test('kemarin terlewat: tampil 0, terputus, lalu pulih jadi 1', () async {
    final c = await make({
      'streak': 18,
      'best': 31,
      'lastSuccess': '2026-10-06',
      'day': '2026-10-06',
      'count': 3,
    });
    expect(c.streak, 0);
    expect(c.broken, isTrue);
    expect(c.previousStreak, 18);

    for (var i = 0; i < 3; i++) {
      c.markShown(i);
    }
    expect(c.streak, 1);
    expect(c.broken, isFalse);
    expect(c.best, 31);
  });

  test('kartu petunjuk hilang setelah tombol dipakai sekali', () async {
    final c = await make();
    expect(c.showHint, isTrue);
    c.dismissHint();
    expect(c.showHint, isFalse);
  });

  test('onResume setelah ganti hari mengosongkan hitungan hari ini', () async {
    final c = await make();
    c.markShown(0);
    now = DateTime(2026, 10, 10, 7);
    c.onResume();
    expect(c.count, 0);
  });
}
