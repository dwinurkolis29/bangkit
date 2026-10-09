import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'bk_dashed_border.dart';
import 'bk_paper.dart';

/// Catatan singkat dengan garis tebal di kiri (Kemarin terlewat, Hari ini selesai,
/// Tinggal 2 hadist lagi). [accent] mewarnai garis dengan aksen; selain itu ink.
class BkBanner extends StatelessWidget {
  const BkBanner({
    super.key,
    required this.bold,
    required this.text,
    this.accent = false,
  });

  /// Bagian tebal di depan.
  final String bold;

  /// Lanjutan kalimat (boleh kosong).
  final String text;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: BkSpace.s12,
        vertical: BkSpace.s10,
      ),
      decoration: BoxDecoration(
        color: BkColors.paper,
        border: Border(
          left: BorderSide(
            color: accent ? BkColors.accent : BkColors.ink,
            width: 3,
          ),
        ),
      ),
      child: Text.rich(
        TextSpan(
          style: BkType.bodySm,
          children: [
            if (bold.isNotEmpty)
              TextSpan(
                text: bold,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            if (text.isNotEmpty) TextSpan(text: bold.isEmpty ? text : ' $text'),
          ],
        ),
      ),
    );
  }
}

/// Kartu petunjuk bergaris putus-putus di atas kertas bergaris (pembukaan pertama).
class BkHintCard extends StatelessWidget {
  const BkHintCard({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return BkDashedBorder(
      color: BkColors.dashed,
      strokeWidth: BkBorderWidth.thick,
      dash: 6,
      gap: 4,
      child: BkPaper(
        color: BkColors.screen,
        lineColor: BkColors.pressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BkSpace.s12,
            vertical: BkSpace.s10,
          ),
          child: Row(
            children: [
              Icon(icon, size: 22, color: BkColors.ink),
              const SizedBox(width: BkSpace.s10),
              Expanded(
                child: Text(
                  text,
                  style: BkType.bodySm.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
