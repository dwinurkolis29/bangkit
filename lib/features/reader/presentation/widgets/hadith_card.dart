import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/hadith/hadith.dart';
import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Satu kartu hadist di atas kertas bergaris: teks Arab, terjemahan, sumber, dan
/// derajat. Teks panjang bisa digulir di dalam kartu.
class HadithCard extends StatelessWidget {
  const HadithCard({super.key, required this.hadith, required this.number});

  final Hadith hadith;

  /// Urutan 1..3 pada hari ini.
  final int number;

  @override
  Widget build(BuildContext context) {
    return BkPaper(
      binder: true,
      border: BkBorders.all,
      child: ClipRect(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            BkPaper.binderGutter + BkSpace.s12,
            BkSpace.s14,
            BkSpace.s14,
            BkSpace.s20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BkLabel('Hadist $number / ${AppConfig.dailyTarget}'),
                  _GradeChip(hadith.grade),
                ],
              ),
              const SizedBox(height: BkSpace.s14),
              Text(
                hadith.arabic,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: BkType.arabic,
                locale: const Locale('ar'),
              ),
              const SizedBox(height: BkSpace.s14),
              Text(hadith.translation, style: BkType.bodyLg),
              const SizedBox(height: BkSpace.s14),
              Container(
                padding: const EdgeInsets.only(top: BkSpace.s8),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: BkColors.ink,
                      width: BkBorderWidth.thin,
                    ),
                  ),
                ),
                child: Text(
                  hadith.source,
                  style: BkType.caption.copyWith(
                    color: BkColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradeChip extends StatelessWidget {
  const _GradeChip(this.grade);

  final String grade;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: BkColors.ink,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BkSpace.s6,
          vertical: 3,
        ),
        child: Text(
          grade.toUpperCase(),
          style: BkType.labelStrong.copyWith(color: BkColors.screen),
        ),
      ),
    );
  }
}
