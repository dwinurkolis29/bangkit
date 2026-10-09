import 'dart:math';

import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../hadith/hadith.dart';
import '../hadith/hadith_repository.dart';
import '../storage/app_prefs.dart';
import '../utils/clock.dart';
import 'progress.dart';
import 'streak_service.dart';

/// Kalimat penyemangat saat hari berhasil (dari desain).
const cheers = [
  'Sedikit tapi rutin. Itu yang paling dicintai. Sampai besok.',
  'Satu hari lagi kamu menang melawan mager.',
  'Kebiasaan kecil hari ini, jadi kekuatan besok.',
];

/// Kemajuan hari ini dan hari berturut-turut (F-02, F-03).
/// Logika aturannya ada di [StreakService]; kelas ini menyimpan dan memberi tahu UI.
class ProgressController extends ChangeNotifier {
  ProgressController({
    required AppPrefs prefs,
    required HadithRepository hadith,
    Clock? clock,
  }) : _prefs = prefs,
       _hadith = hadith,
       _clock = clock ?? DateTime.now {
    _progress = StreakService.rollover(_prefs.readProgress(), _clock());
    _hintSeen = _prefs.hintSeen;
  }

  final AppPrefs _prefs;
  final HadithRepository _hadith;
  final Clock _clock;

  late Progress _progress;
  late bool _hintSeen;

  Progress get progress => _progress;
  DateTime get now => _clock();

  /// Angka yang tampil; 0 jika ada hari yang terlewat.
  int get streak => StreakService.effectiveStreak(_progress, now);
  int get best => max(_progress.best, streak);
  bool get broken => StreakService.isBroken(_progress, now);

  /// Angka sebelum terputus, tampil dicoret ("Sebelumnya 18 hari").
  int get previousStreak => _progress.streak;

  int get count => _progress.count;
  bool get done => _progress.isDone;

  /// Pembukaan pertama: kartu petunjuk tampil sampai tombol tahan dipakai sekali.
  bool get showHint => !_hintSeen;

  /// Hadist pilihan hari ini.
  List<Hadith> get todayHadith => _hadith.pickForDay(now);

  /// Bacaan dilanjutkan dari hadist terakhir; jika sudah selesai mulai dari awal.
  int get readerStartIndex => done ? 0 : min(count, AppConfig.dailyTarget - 1);

  String get cheer => cheers[streak % cheers.length];

  /// Dipanggil saat aplikasi dibuka kembali: bisa jadi sudah ganti hari.
  void onResume() {
    final rolled = StreakService.rollover(_progress, now);
    if (!identical(rolled, _progress)) {
      _progress = rolled;
      _prefs.writeProgress(_progress);
    }
    notifyListeners();
  }

  /// Dipanggil saat hadist ke-[index] tampil di Pembaca.
  /// Mengembalikan true jika hari ini baru saja berhasil dan angka bertambah.
  bool markShown(int index) {
    _progress = StreakService.rollover(_progress, now);
    final shown = max(_progress.count, index + 1);
    if (shown == _progress.count) return false;

    var next = _progress.copyWith(count: shown);
    var increased = false;
    if (shown >= AppConfig.dailyTarget && !_progress.isDone) {
      final result = StreakService.complete(next, now);
      next = result.progress;
      increased = result.increased;
    }
    _progress = next;
    _prefs.writeProgress(_progress);
    notifyListeners();
    return increased;
  }

  /// Gabungkan salinan cloud ke ponsel (saat masuk atau kembali dibuka).
  void applyRemote(Progress remote) {
    final rolled = StreakService.rollover(_progress, now);
    _progress = StreakService.merge(rolled, remote, now);
    _prefs.writeProgress(_progress);
    notifyListeners();
  }

  /// Kosongkan kemajuan di ponsel (Keluar atau hapus akun).
  void resetLocal() {
    _prefs.clearProgress();
    _progress = StreakService.rollover(const Progress(), now);
    notifyListeners();
  }

  /// Tombol tahan sudah dipakai: kartu petunjuk hilang.
  void dismissHint() {
    if (_hintSeen) return;
    _hintSeen = true;
    _prefs.hintSeen = true;
    notifyListeners();
  }
}
