import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Status hari ini: stempel Belum/Selesai, "1 dari 3 hadist", dan tiga kotak penanda.
class TodayProgress extends StatelessWidget {
  const TodayProgress({super.key, required this.count, required this.done});

  final int count;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final shown = done ? AppConfig.dailyTarget : count;
    return Container(
      padding: const EdgeInsets.only(top: BkSpace.s10),
      decoration: const BoxDecoration(border: BkBorders.top),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BkLabel('Hari ini'),
                    const SizedBox(width: BkSpace.s8),
                    BkStamp(done ? 'Selesai' : 'Belum', filled: done),
                  ],
                ),
                const SizedBox(height: BkSpace.s6),
                Text(
                  '$shown dari ${AppConfig.dailyTarget} hadist',
                  style: BkType.body.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < AppConfig.dailyTarget; i++) ...[
                if (i > 0) const SizedBox(width: BkSpace.s4),
                _Block(filled: i < shown),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    const box = SizedBox(width: 22, height: 30);
    if (filled) return const ColoredBox(color: BkColors.ink, child: box);
    return const BkDashedBorder(child: box);
  }
}
