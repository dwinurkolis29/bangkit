import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'bk_pressable.dart';

/// Tombol pilihan persegi (pilihan cepat jam, nomor hadist). Terpilih: `ink` penuh.
class BkChoiceButton extends StatelessWidget {
  const BkChoiceButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.height = 44,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return BkPressable(
      onTap: onTap,
      builder:
          (context, _) => Container(
            height: height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? BkColors.ink : BkColors.screen,
              border: const Border.fromBorderSide(
                BorderSide(color: BkColors.ink, width: BkBorderWidth.thin),
              ),
            ),
            child: Text(
              label,
              style: BkType.button.copyWith(
                fontSize: 13,
                color: selected ? BkColors.screen : BkColors.ink,
              ),
            ),
          ),
    );
  }
}

/// Baris pilihan tunggal: lingkaran 22 bergaris dengan titik aksen bila terpilih.
class BkRadioRow extends StatelessWidget {
  const BkRadioRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: BkPressable(
        onTap: onTap,
        isButton: false,
        builder:
            (context, _) => ConstrainedBox(
              constraints: const BoxConstraints(minHeight: BkSize.tap),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      border: BkBorders.all,
                    ),
                    child: Opacity(
                      opacity: selected ? 1 : 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: BkColors.accent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: BkSpace.s12),
                  Expanded(child: Text(label, style: BkType.body)),
                ],
              ),
            ),
      ),
    );
  }
}
