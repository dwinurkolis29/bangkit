import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'bk_dashed_border.dart';

/// Stempel status kecil: terisi aksen ("Selesai") atau putus-putus ("Belum").
/// Status selalu disertai teks, tidak hanya warna.
class BkStamp extends StatelessWidget {
  const BkStamp(this.text, {super.key, required this.filled});

  final String text;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final label = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: BkSpace.s6,
        vertical: BkSpace.s2,
      ),
      child: Text(text.toUpperCase(), style: BkType.labelStrong),
    );
    if (filled) return ColoredBox(color: BkColors.accent, child: label);
    return BkDashedBorder(child: label);
  }
}
