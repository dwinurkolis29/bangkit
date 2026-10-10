import '../progress/progress.dart';
import '../progress/streak_service.dart';

/// Data pengguna yang disalin ke cloud. Sengaja minimal: tanpa riwayat bacaan
/// dan tanpa isi hadist. Email hanya ada di Firebase Authentication.
class CloudProfile {
  const CloudProfile({
    required this.nickname,
    required this.streak,
    required this.best,
    this.lastSuccess,
    this.reminderOn,
    this.reminderHour,
    this.reminderMinute,
  });

  final String nickname;
  final int streak;
  final int best;
  final DateTime? lastSuccess;

  /// Pengaturan pengingat (null = akun lama yang belum menyimpannya).
  final bool? reminderOn;
  final int? reminderHour;
  final int? reminderMinute;

  factory CloudProfile.from({
    required String nickname,
    required Progress progress,
    bool? reminderOn,
    int? reminderHour,
    int? reminderMinute,
  }) => CloudProfile(
    nickname: nickname,
    streak: progress.streak,
    best: progress.best,
    lastSuccess: progress.lastSuccess,
    reminderOn: reminderOn,
    reminderHour: reminderHour,
    reminderMinute: reminderMinute,
  );

  /// Kemajuan dari cloud; hitungan hadist hari ini tetap milik ponsel.
  Progress get progress =>
      Progress(streak: streak, best: best, lastSuccess: lastSuccess);

  bool get hasReminder =>
      reminderOn != null && reminderHour != null && reminderMinute != null;

  Map<String, Object?> toMap() => {
    'nickname': nickname,
    'streak': streak,
    'best': best,
    'lastSuccess': lastSuccess == null ? null : formatDate(lastSuccess!),
    if (reminderOn != null) 'reminderOn': reminderOn,
    if (reminderHour != null) 'reminderHour': reminderHour,
    if (reminderMinute != null) 'reminderMinute': reminderMinute,
  };

  factory CloudProfile.fromMap(Map<String, Object?> map) {
    final last = map['lastSuccess'];
    return CloudProfile(
      nickname: (map['nickname'] as String?) ?? '',
      streak: (map['streak'] as num?)?.toInt() ?? 0,
      best: (map['best'] as num?)?.toInt() ?? 0,
      lastSuccess: last is String ? DateTime.tryParse(last) : null,
      reminderOn: map['reminderOn'] as bool?,
      reminderHour: (map['reminderHour'] as num?)?.toInt(),
      reminderMinute: (map['reminderMinute'] as num?)?.toInt(),
    );
  }

  /// "2026-10-09"
  static String formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Tanda perubahan: dipakai agar tidak menulis ulang data yang sama.
  String get signature =>
      '$nickname|$streak|$best|'
      '${lastSuccess == null ? '' : StreakService.dateOnly(lastSuccess!)}|'
      '$reminderOn|$reminderHour|$reminderMinute';
}
