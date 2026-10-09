import 'dart:io';

import 'package:bangkit/core/hadith/hadith.dart';
import 'package:bangkit/core/hadith/hadith_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('pickForDay', () {
    test('3 hadist berbeda dan tetap sama sepanjang hari', () {
      final repo = fakeHadith(10);
      final a = repo.pickForDay(DateTime(2026, 10, 9, 6));
      final b = repo.pickForDay(DateTime(2026, 10, 9, 22));
      expect(a.length, 3);
      expect(a.map((h) => h.id).toSet().length, 3);
      expect(a.map((h) => h.id), b.map((h) => h.id));
    });

    test('pilihan bisa berbeda antar hari', () {
      final repo = fakeHadith(30);
      final days = [
        for (var i = 0; i < 6; i++)
          repo.pickForDay(DateTime(2026, 10, 1 + i)).map((h) => h.id).join(','),
      ];
      expect(days.toSet().length, greaterThan(1));
    });
  });

  group('assets/hadith.json', () {
    final list = (File('assets/hadith.json').readAsStringSync());
    final repo = HadithRepository.fromJsonString(list);

    test('minimal 3 hadist agar satu hari bisa terisi', () {
      expect(repo.all.length, greaterThanOrEqualTo(3));
    });

    test('semua kolom wajib terisi dan id unik', () {
      for (final Hadith h in repo.all) {
        expect(h.arabic.trim(), isNotEmpty, reason: 'arab id ${h.id}');
        expect(
          h.translation.trim(),
          isNotEmpty,
          reason: 'terjemahan id ${h.id}',
        );
        expect(h.source.trim(), isNotEmpty, reason: 'sumber id ${h.id}');
        expect(h.grade.trim(), isNotEmpty, reason: 'derajat id ${h.id}');
      }
      expect(repo.all.map((h) => h.id).toSet().length, repo.all.length);
    });
  });
}
