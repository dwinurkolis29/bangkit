import '../config/app_config.dart';

/// Data kemajuan yang disimpan di ponsel (PRD bagian 8).
class Progress {
  const Progress({
    this.streak = 0,
    this.best = 0,
    this.lastSuccess,
    this.day,
    this.count = 0,
  });

  /// Angka hari berturut-turut terakhir yang tersimpan.
  final int streak;

  /// Angka terbaik sepanjang masa.
  final int best;

  /// Tanggal terakhir hari dinyatakan berhasil (tanpa jam).
  final DateTime? lastSuccess;

  /// Tanggal yang menjadi acuan [count] (tanpa jam).
  final DateTime? day;

  /// Jumlah hadist yang sudah ditampilkan pada [day].
  final int count;

  bool get isDone => count >= AppConfig.dailyTarget;

  Progress copyWith({
    int? streak,
    int? best,
    DateTime? lastSuccess,
    DateTime? day,
    int? count,
  }) => Progress(
    streak: streak ?? this.streak,
    best: best ?? this.best,
    lastSuccess: lastSuccess ?? this.lastSuccess,
    day: day ?? this.day,
    count: count ?? this.count,
  );
}
