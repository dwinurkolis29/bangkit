import 'package:flutter/material.dart';

import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Kartu gelap berisi angka hari berturut-turut yang besar dan angka terbaik.
class StreakCard extends StatelessWidget {
  const StreakCard({
    super.key,
    required this.streak,
    required this.best,
    required this.broken,
    required this.previous,
  });

  final int streak;
  final int best;
  final bool broken;
  final int previous;

  @override
  Widget build(BuildContext context) {
    final active = streak > 0;
    return Semantics(
      container: true,
      label: '$streak hari berturut-turut. Terbaik $best hari.',
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        color: BkColors.ink,
        padding: const EdgeInsets.symmetric(
          horizontal: BkSpace.s16,
          vertical: BkSpace.s14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: BkLabel('Hari berturut-turut', color: BkColors.screen),
                ),
                Text(
                  'Terbaik $best',
                  style: BkType.caption.copyWith(color: BkColors.muted),
                ),
              ],
            ),
            const SizedBox(height: BkSpace.s6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_fire_department_sharp,
                  size: 52,
                  color: active ? BkColors.accent : BkColors.dashed,
                ),
                const SizedBox(width: BkSpace.s6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '$streak',
                      style: BkType.streakNumber.copyWith(
                        color: active ? BkColors.accent : BkColors.screen,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: BkSpace.s6),
                Text(
                  'hari',
                  style: BkType.bodySm.copyWith(
                    color: BkColors.screen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (broken) ...[
              const SizedBox(height: BkSpace.s6),
              Text.rich(
                TextSpan(
                  text: 'Sebelumnya ',
                  children: [
                    TextSpan(
                      text: '$previous hari',
                      style: const TextStyle(
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
                style: BkType.caption.copyWith(color: BkColors.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
