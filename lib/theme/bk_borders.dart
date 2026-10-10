// Mengikuti design/tokens.json (border, radius, shadow).

import 'package:flutter/painting.dart';

import 'bk_colors.dart';

/// Tebal garis tepi.
abstract final class BkBorderWidth {
  /// Tombol, kartu, sakelar.
  static const double thick = 1.5;

  /// Pemisah daftar dan garis tipis.
  static const double thin = 1;
}

/// Garis tepi siap pakai.
abstract final class BkBorders {
  static const Border all = Border.fromBorderSide(
    BorderSide(color: BkColors.ink, width: BkBorderWidth.thick),
  );
  static const Border top = Border(
    top: BorderSide(color: BkColors.ink, width: BkBorderWidth.thick),
  );
  static const Border bottom = Border(
    bottom: BorderSide(color: BkColors.ink, width: BkBorderWidth.thick),
  );
  static const Border topThin = Border(
    top: BorderSide(color: BkColors.divider, width: BkBorderWidth.thin),
  );
  static const Border listDivider = Border(
    bottom: BorderSide(color: BkColors.divider, width: BkBorderWidth.thin),
  );
}

/// Bayangan keras (tanpa blur): tombol utama dan tombol tahan.
abstract final class BkShadows {
  /// `hard` — 0 4px 0 divider.
  static const List<BoxShadow> hard = [
    BoxShadow(color: BkColors.divider, offset: Offset(0, 4)),
  ];

  /// `hard` saat ditekan.
  static const List<BoxShadow> hardPressed = [
    BoxShadow(color: BkColors.divider, offset: Offset(0, 2)),
  ];

  /// `hold` — 0 6px 0 divider.
  static const List<BoxShadow> hold = [
    BoxShadow(color: BkColors.divider, offset: Offset(0, 6)),
  ];
}
