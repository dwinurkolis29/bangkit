import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Lingkaran berisi inisial (akun Google). Satu dari sedikit bentuk bulat.
class BkAvatar extends StatelessWidget {
  const BkAvatar({super.key, required this.initials, this.size = 40});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: BkColors.ink,
      ),
      child: Text(
        initials,
        style: BkType.itemTitle.copyWith(
          color: BkColors.screen,
          fontSize: size >= 56 ? 20 : 14,
        ),
      ),
    );
  }
}
