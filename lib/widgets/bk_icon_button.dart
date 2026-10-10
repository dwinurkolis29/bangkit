import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'bk_pressable.dart';

/// Tombol ikon persegi dengan garis tepi. [semanticLabel] wajib (aksesibilitas).
class BkIconButton extends StatelessWidget {
  const BkIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.size = BkSize.tap,
    this.iconSize = 22,
    this.filled = false,
    this.borderless = false,
    this.opacity = 1,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;

  /// Aksen penuh tanpa garis tepi (tombol "berikutnya" di Pembaca).
  final bool filled;

  /// Tanpa garis tepi dan latar (tombol Tutup di kepala sheet).
  final bool borderless;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return BkPressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      builder:
          (context, pressed) => Opacity(
            opacity: opacity,
            child: Transform.translate(
              offset: Offset(0, filled && pressed ? 2 : 0),
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      borderless
                          ? (pressed ? BkColors.pressed : Colors.transparent)
                          : filled
                          ? BkColors.accent
                          : (pressed ? BkColors.pressed : BkColors.screen),
                  border: filled || borderless ? null : BkBorders.all,
                ),
                child: Icon(icon, size: iconSize, color: BkColors.ink),
              ),
            ),
          ),
    );
  }
}
