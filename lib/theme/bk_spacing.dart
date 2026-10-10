// Mengikuti design/tokens.json (space.tokens). Nama = nilai dalam dp.

/// Skala jarak. Margin samping layar `s18`, antar-blok `s14`.
abstract final class BkSpace {
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s10 = 10;
  static const double s12 = 12;
  static const double s14 = 14;
  static const double s16 = 16;
  static const double s18 = 18;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s30 = 30;
  static const double s34 = 34;
}

/// Ukuran tetap lintas layar (design/tokens.json, size.tokens).
abstract final class BkSize {
  /// Area sentuh minimal.
  static const double tap = 44;

  /// Tombol panah Pembaca dan tombol utama sheet.
  static const double nav = 52;

  /// Diameter tombol tahan termasuk cincin.
  static const double hold = 216;
}
