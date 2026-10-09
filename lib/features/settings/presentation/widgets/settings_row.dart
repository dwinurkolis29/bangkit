import 'package:flutter/material.dart';

import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Satu baris daftar Pengaturan: judul, keterangan, dan elemen di kanan.
/// Warna judul dan ikon baris: normal atau merah untuk aksi merusak.
enum SettingsTone { normal, danger }

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.minHeight = 60,
    this.opacity = 1,
    this.tone = SettingsTone.normal,
  });

  final String title;
  final String? subtitle;
  final IconData? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final double minHeight;
  final double opacity;
  final SettingsTone tone;

  Color get _color =>
      tone == SettingsTone.danger ? BkColors.error : BkColors.ink;

  @override
  Widget build(BuildContext context) {
    return BkPressable(
      onTap: onTap,
      builder:
          (context, pressed) => Opacity(
            opacity: opacity,
            child: Container(
              constraints: BoxConstraints(minHeight: minHeight),
              padding: const EdgeInsets.symmetric(vertical: BkSpace.s8),
              decoration: BoxDecoration(
                color: pressed ? BkColors.pressed : Colors.transparent,
                border: BkBorders.listDivider,
              ),
              child: Row(
                children: [
                  if (leading != null) ...[
                    Icon(leading, size: 20, color: _color),
                    const SizedBox(width: BkSpace.s10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: BkType.itemTitle.copyWith(color: _color),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: BkSpace.s2),
                          Text(subtitle!, style: BkType.caption),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: BkSpace.s12),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
    );
  }
}

/// Ikon panah kanan untuk baris yang membuka sheet.
class SettingsChevron extends StatelessWidget {
  const SettingsChevron({super.key});

  @override
  Widget build(BuildContext context) =>
      const Icon(Icons.chevron_right_sharp, size: 20, color: BkColors.ink);
}
