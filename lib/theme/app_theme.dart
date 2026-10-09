import 'package:flutter/material.dart';

import 'bk_colors.dart';
import 'bk_typography.dart';

/// ThemeData yang merangkai token. Hanya mode terang.
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: BkColors.screen,
    colorScheme: ColorScheme.fromSeed(
      seedColor: BkColors.accent,
      brightness: Brightness.light,
    ).copyWith(
      surface: BkColors.screen,
      primary: BkColors.ink,
      onPrimary: BkColors.screen,
      error: BkColors.error,
    ),
    fontFamily: BkFonts.mono,
    fontFamilyFallback: BkFonts.monoFallback,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
