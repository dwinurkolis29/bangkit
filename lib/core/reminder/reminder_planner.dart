import '../config/app_config.dart';
import '../progress/progress.dart';
import '../progress/streak_service.dart';

/// Satu notifikasi yang akan dijadwalkan.
class ReminderSlot {
  const ReminderSlot({required this.id, required this.at, required this.body});

  final int id;

  /// Waktu lokal ponsel.
  final DateTime at;
  final String body;
}

/// Menyusun jadwal pengingat (F-04). Murni, tanpa platform, mudah diuji.
abstract final class ReminderPlanner {
  static const title = 'Bangkit';

  static const _restart =
      'Mulai lagi dari hari ini. Tidak apa-apa kemarin terlewat. Satu menit saja.';

  /// Pengingat untuk beberapa hari ke depan. Hari yang sudah selesai dilewati
  /// (PRD: pengingat hari itu tidak perlu muncul), begitu juga waktu yang lewat.
  static List<ReminderSlot> plan({
    required Progress progress,
    required DateTime now,
    required int hour,
    required int minute,
    String? nickname,
    int days = AppConfig.reminderHorizonDays,
  }) {
    final today = StreakService.dateOnly(now);
    final slots = <ReminderSlot>[];
    for (var d = 0; d < days; d++) {
      final day = DateTime(today.year, today.month, today.day + d);
      if (d == 0 && progress.isDone && progress.day == today) continue;
      final at = DateTime(day.year, day.month, day.day, hour, minute);
      if (!at.isAfter(now)) continue;
      slots.add(
        ReminderSlot(
          id: d,
          at: at,
          body: messageFor(progress, day, nickname: nickname),
        ),
      );
    }
    return slots;
  }

  /// Tiga kalimat yang diputar bergantian: ajakan pagi, jumlah hari berturut-turut,
  /// dan ajakan mulai lagi saat hari terlewat. Bila ada [nickname], disapa namanya.
  static String messageFor(Progress p, DateTime day, {String? nickname}) {
    final nick =
        (nickname == null || nickname.trim().isEmpty) ? null : nickname.trim();
    final last = p.lastSuccess;

    if (last == null || p.streak == 0) return _morning(nick);
    final alive = StreakService.daysBetween(last, day) == 1;
    if (!alive) {
      return nick == null
          ? _restart
          : '$nick, mulai lagi dari hari ini. Tidak apa-apa kemarin terlewat. Satu menit saja.';
    }
    if (day.day.isEven) return _morning(nick);
    final streak =
        '${p.streak} hari berturut-turut. '
        'Jaga hari ke-${p.streak + 1} hari ini, cukup tahan satu tombol.';
    return nick == null ? streak : '$nick, $streak';
  }

  static String _morning(String? nick) =>
      nick == null
          ? 'Pagi! 3 hadist, 1 menit. Yuk mulai hari dengan satu langkah kecil.'
          : 'Pagi, $nick! 3 hadist, 1 menit. Yuk mulai hari dengan satu langkah kecil.';
}
