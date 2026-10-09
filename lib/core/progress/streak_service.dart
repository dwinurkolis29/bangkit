import '../config/app_config.dart';
import 'progress.dart';

/// Hasil menyelesaikan hari: data baru dan apakah angka bertambah.
class CompleteResult {
  const CompleteResult(this.progress, this.increased);
  final Progress progress;
  final bool increased;
}

/// Aturan hari berturut-turut (PRD bagian 8). Semua fungsi murni agar mudah diuji.
abstract final class StreakService {
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Selisih hari kalender, tahan terhadap pergantian jam musim panas.
  static int daysBetween(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  /// Pindah ke hari baru: hitungan hadist hari ini kembali ke 0.
  /// Mengembalikan objek yang sama jika masih hari yang sama.
  static Progress rollover(Progress p, DateTime now) {
    final today = dateOnly(now);
    if (p.day != null && daysBetween(p.day!, today) == 0) return p;
    return Progress(
      streak: p.streak,
      best: p.best,
      lastSuccess: p.lastSuccess,
      day: today,
      count: 0,
    );
  }

  /// Angka yang ditampilkan: 0 jika ada hari yang terlewat.
  static int effectiveStreak(Progress p, DateTime now) {
    final last = p.lastSuccess;
    if (last == null) return 0;
    return daysBetween(last, dateOnly(now)) <= 1 ? p.streak : 0;
  }

  /// Kemarin terlewat padahal sebelumnya punya hitungan, dan hari ini belum selesai.
  static bool isBroken(Progress p, DateTime now) =>
      !p.isDone && p.streak > 0 && effectiveStreak(p, now) == 0;

  /// Dipanggil saat hadist ke-3 ditampilkan.
  ///
  /// - kemarin berhasil: angka + 1
  /// - lebih lama atau belum pernah: mulai dari 1
  /// - tanggal ponsel diundur ke masa lalu atau sudah berhasil hari ini: tidak berubah
  static CompleteResult complete(Progress p, DateTime now) {
    final today = dateOnly(now);
    final last = p.lastSuccess;
    if (last == null) return CompleteResult(_success(p, 1, today), true);
    final diff = daysBetween(last, today);
    if (diff <= 0) return CompleteResult(p, false);
    return CompleteResult(
      _success(p, diff == 1 ? p.streak + 1 : 1, today),
      true,
    );
  }

  /// Menggabungkan kemajuan ponsel ([local]) dengan salinan cloud ([remote]) saat
  /// masuk atau kembali dibuka. Yang berhasil paling baru menang; angka terbaik
  /// ambil yang terbesar. Jika perangkat lain sudah menyelesaikan hari ini, hari
  /// ini ikut selesai di ponsel ini.
  static Progress merge(Progress local, Progress remote, DateTime now) {
    final today = dateOnly(now);
    final l = local.lastSuccess;
    final r = remote.lastSuccess;
    final Progress owner;
    if (l == null && r == null) {
      owner = local.streak >= remote.streak ? local : remote;
    } else if (r == null) {
      owner = local;
    } else if (l == null) {
      owner = remote;
    } else {
      final c = l.compareTo(r);
      owner =
          c > 0
              ? local
              : (c < 0
                  ? remote
                  : (local.streak >= remote.streak ? local : remote));
    }
    final best = [
      local.best,
      remote.best,
      owner.streak,
    ].reduce((a, b) => a > b ? a : b);
    final doneElsewhere =
        owner.lastSuccess != null &&
        daysBetween(owner.lastSuccess!, today) == 0;
    final count =
        doneElsewhere && local.count < AppConfig.dailyTarget
            ? AppConfig.dailyTarget
            : local.count;
    return Progress(
      streak: owner.streak,
      best: best,
      lastSuccess: owner.lastSuccess,
      day: local.day ?? today,
      count: count,
    );
  }

  static Progress _success(Progress p, int streak, DateTime today) => Progress(
    streak: streak,
    best: streak > p.best ? streak : p.best,
    lastSuccess: today,
    day: p.day,
    count: p.count,
  );
}
