import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import '../config/app_config.dart';
import 'hadith.dart';

/// Memuat hadist dari `assets/hadith.json` (opsi A PRD: file lokal) dan memilih
/// hadist harian.
class HadithRepository {
  const HadithRepository(this.all);

  final List<Hadith> all;

  factory HadithRepository.fromJsonString(String raw) => HadithRepository(
    (jsonDecode(raw) as List)
        .map((e) => Hadith.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  static Future<HadithRepository> load([AssetBundle? bundle]) async {
    final raw = await (bundle ?? rootBundle).loadString('assets/hadith.json');
    return HadithRepository.fromJsonString(raw);
  }

  /// Hadist pilihan acak yang tetap sama sepanjang satu hari (acak berdasarkan tanggal).
  List<Hadith> pickForDay(DateTime day, {int count = AppConfig.dailyTarget}) {
    final seed = day.year * 10000 + day.month * 100 + day.day;
    final shuffled = [...all]..shuffle(Random(seed));
    return shuffled.take(count).toList();
  }
}
