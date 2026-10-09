// Mengikuti design/tokens.json (type.groups). letterSpacing em x ukuran = piksel,
// lineHeight px / ukuran = height.

import 'package:flutter/painting.dart';

import 'bk_colors.dart';

/// Keluarga huruf. Keduanya dipaket di `design/fonts` (tanpa unduhan, jalan offline).
abstract final class BkFonts {
  static const String mono = 'CourierPrime';
  static const String arabic = 'Amiri';

  /// Cadangan bila berkas Courier Prime belum dipaket.
  static const List<String> monoFallback = [
    'Courier New',
    'Courier',
    'monospace',
  ];
}

/// Gaya teks. Grup huruf kapital (title, headline, label) menerima teks normal;
/// widget pemakainya yang memanggil `.toUpperCase()` (lihat `BkText`).
abstract final class BkType {
  static const TextStyle title = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 28 / 24,
    letterSpacing: -0.24,
    color: BkColors.ink,
  );

  static const TextStyle displayLg = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 34,
    fontWeight: FontWeight.w700,
    height: 36 / 34,
    letterSpacing: -0.68,
    color: BkColors.ink,
  );

  static const TextStyle display = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 34 / 30,
    letterSpacing: -0.6,
    color: BkColors.ink,
  );

  static const TextStyle field = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 15,
    color: BkColors.ink,
  );

  static const TextStyle headline = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 26 / 20,
    color: BkColors.ink,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 26 / 22,
    color: BkColors.ink,
  );

  static const TextStyle streakNumber = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 88,
    fontWeight: FontWeight.w700,
    height: 1,
    letterSpacing: -3.52,
    color: BkColors.accent,
  );

  static const TextStyle celebrateNumber = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 44 / 40,
    color: BkColors.ink,
  );

  static const TextStyle holdLabel = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.96,
    color: BkColors.screen,
  );

  static const TextStyle timeLarge = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 52,
    fontWeight: FontWeight.w700,
    color: BkColors.screen,
  );

  static const TextStyle time = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: BkColors.ink,
  );

  static const TextStyle itemTitle = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: BkColors.ink,
  );

  static const TextStyle button = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: BkColors.ink,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 16,
    height: 26 / 16,
    color: BkColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 14,
    height: 21 / 14,
    color: BkColors.ink,
  );

  static const TextStyle bodySm = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 13,
    height: 19 / 13,
    color: BkColors.ink,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 12,
    height: 17 / 12,
    color: BkColors.inkSoft,
  );

  static const TextStyle label = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 12,
    letterSpacing: 2.4,
    color: BkColors.inkSoft,
  );

  static const TextStyle labelStrong = TextStyle(
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.44,
    color: BkColors.ink,
  );

  static const TextStyle arabic = TextStyle(
    fontFamily: BkFonts.arabic,
    fontSize: 26,
    height: 50 / 26,
    color: BkColors.ink,
  );
}
