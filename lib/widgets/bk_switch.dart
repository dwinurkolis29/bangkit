import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Sakelar persegi (bukan Switch Material): lacak 48x26, tombol 19x19.
class BkSwitch extends StatelessWidget {
  const BkSwitch({super.key, required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 26,
      decoration: BoxDecoration(
        color: value ? BkColors.ink : BkColors.screen,
        border: BkBorders.all,
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 120),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.all(BkSpace.s2),
          child: SizedBox(
            width: 19,
            height: 19,
            child: ColoredBox(color: value ? BkColors.accent : BkColors.ink),
          ),
        ),
      ),
    );
  }
}
