/// Salam sesuai jam ponsel untuk judul Beranda.
abstract final class Greeting {
  /// "Pagi" (04-10), "Siang" (11-14), "Sore" (15-17), "Malam" (18-03).
  static String partOfDay(DateTime now) {
    final h = now.hour;
    if (h >= 4 && h <= 10) return 'Pagi';
    if (h >= 11 && h <= 14) return 'Siang';
    if (h >= 15 && h <= 17) return 'Sore';
    return 'Malam';
  }

  /// "Sore, Fulan" bila ada nama panggilan; "Selamat sore" bila tamu.
  /// Sudah masuk tetapi nama kosong: "Sore, kamu".
  static String title(
    DateTime now, {
    required bool signedIn,
    String? nickname,
  }) {
    final part = partOfDay(now);
    if (!signedIn) return 'Selamat ${part.toLowerCase()}';
    final nick = nickname?.trim();
    return '$part, ${nick == null || nick.isEmpty ? 'kamu' : nick}';
  }
}
