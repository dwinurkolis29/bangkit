import '../progress/progress.dart';
import '../progress/streak_service.dart';

/// Data pengguna yang disalin ke cloud. Sengaja minimal: tanpa email, tanpa
/// riwayat bacaan, tanpa pengaturan pengingat (itu urusan tiap ponsel).
class CloudProfile {
  const CloudProfile({
    required this.nickname,
    required this.streak,
    required this.best,
    this.lastSuccess,
  });

  final String nickname;
  final int streak;
  final int best;
  final DateTime? lastSuccess;

  factory CloudProfile.from({
    required String nickname,
    required Progress progress,
  }) => CloudProfile(
    nickname: nickname,
    streak: progress.streak,
    best: progress.best,
    lastSuccess: progress.lastSuccess,
  );

  /// Kemajuan dari cloud; hitungan hadist hari ini tetap milik ponsel.
  Progress get progress =>
      Progress(streak: streak, best: best, lastSuccess: lastSuccess);

  Map<String, Object?> toMap() => {
    'nickname': nickname,
    'streak': streak,
    'best': best,
    'lastSuccess': lastSuccess == null ? null : formatDate(lastSuccess!),
  };

  factory CloudProfile.fromMap(Map<String, Object?> map) {
    final last = map['lastSuccess'];
    return CloudProfile(
      nickname: (map['nickname'] as String?) ?? '',
      streak: (map['streak'] as num?)?.toInt() ?? 0,
      best: (map['best'] as num?)?.toInt() ?? 0,
      lastSuccess: last is String ? DateTime.tryParse(last) : null,
    );
  }

  /// "2026-10-09"
  static String formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Tanda perubahan: dipakai agar tidak menulis ulang data yang sama.
  String get signature =>
      '$nickname|$streak|$best|'
      '${lastSuccess == null ? '' : StreakService.dateOnly(lastSuccess!)}';
}
