import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'bk_pressable.dart';

enum BkButtonVariant {
  /// Aksen coklat muda + bayangan keras. Satu per layar: aksi utama.
  primary,

  /// Hitam penuh, teks krem. Aksi utama di layar penyemangat.
  ink,

  /// Krem dengan garis tepi 1,5px. Aksi sekunder (Tutup, Buka pengaturan ponsel).
  outline,

  /// Tanpa latar dan garis. Aksi paling ringan (Nanti saja).
  text,

  /// Merah penuh (`error`), teks `screen`. Aksi merusak yang dikonfirmasi: Hapus akun.
  danger,

  /// Putih dengan garis ink, khusus Masuk dengan Google (ikuti pedoman merek Google).
  google,
}

/// Tombol bersudut tajam dengan area sentuh besar.
class BkButton extends StatelessWidget {
  const BkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BkButtonVariant.primary,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.height,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final BkButtonVariant variant;
  final IconData? icon;

  /// Widget kustom di kiri label (logo Google); menggantikan [icon].
  final Widget? leading;

  /// Ikon di kanan label (mis. open_in_new).
  final IconData? trailingIcon;

  /// Tinggi bawaan: 52 (primary/ink), 44 (outline/text).
  final double? height;
  final bool expand;

  double get _height =>
      height ??
      (variant == BkButtonVariant.primary ||
              variant == BkButtonVariant.ink ||
              variant == BkButtonVariant.danger ||
              variant == BkButtonVariant.google
          ? BkSize.nav
          : BkSize.tap);

  @override
  Widget build(BuildContext context) {
    return BkPressable(
      onTap: onPressed,
      builder: (context, pressed) {
        final (bg, fg, border, shadow) = switch (variant) {
          BkButtonVariant.primary => (
            BkColors.accent,
            BkColors.ink,
            null,
            pressed ? BkShadows.hardPressed : BkShadows.hard,
          ),
          BkButtonVariant.ink => (BkColors.ink, BkColors.screen, null, null),
          BkButtonVariant.outline => (
            pressed ? BkColors.pressed : BkColors.screen,
            BkColors.ink,
            BkBorders.all,
            null,
          ),
          BkButtonVariant.text => (
            Colors.transparent,
            BkColors.ink,
            null,
            null,
          ),
          BkButtonVariant.danger => (
            BkColors.error,
            BkColors.screen,
            null,
            null,
          ),
          BkButtonVariant.google => (
            pressed ? BkColors.paper : BkColors.surface,
            BkColors.ink,
            BkBorders.all,
            null,
          ),
        };
        final offset =
            variant == BkButtonVariant.primary && pressed ? 2.0 : 0.0;
        return Transform.translate(
          offset: Offset(0, offset),
          child: Container(
            height: _height,
            constraints: BoxConstraints(minWidth: expand ? 0 : BkSize.tap),
            padding: const EdgeInsets.symmetric(horizontal: BkSpace.s14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              border: border,
              boxShadow: shadow,
            ),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: BkSpace.s12),
                ] else if (icon != null) ...[
                  Icon(icon, size: 20, color: fg),
                  const SizedBox(width: BkSpace.s6),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: BkType.button.copyWith(
                      color: fg,
                      fontSize: _height >= BkSize.nav ? 15 : 14,
                    ),
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: BkSpace.s8),
                  Icon(trailingIcon, size: 18, color: fg),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
