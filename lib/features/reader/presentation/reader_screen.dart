import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_config.dart';
import '../../../core/progress/progress_controller.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import 'widgets/celebrate_overlay.dart';
import 'widgets/hadith_card.dart';

/// Pembaca hadist layar penuh (F-02): kartu digeser, penanda posisi, tombol Tutup.
class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late final PageController _pages;
  late int _index;
  bool _celebrating = false;

  static const _pageCurve = Cubic(.2, .8, .2, 1);
  static const _celebrateDelay = Duration(milliseconds: 450);

  @override
  void initState() {
    super.initState();
    // Dilanjutkan dari hadist terakhir; dibaca sebelum markShown mengubah hitungan.
    _index = context.read<ProgressController>().readerStartIndex;
    _pages = PageController(initialPage: _index);
    WidgetsBinding.instance.addPostFrameCallback((_) => _shown(_index));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _shown(int i) async {
    final completed = context.read<ProgressController>().markShown(i);
    if (!completed) return;
    await Future<void>.delayed(_celebrateDelay);
    if (mounted) setState(() => _celebrating = true);
  }

  void _go(int i) {
    if (i < 0 || i >= AppConfig.dailyTarget) return;
    _pages.animateToPage(
      i,
      duration: const Duration(milliseconds: 280),
      curve: _pageCurve,
    );
  }

  void _close() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressController>();
    final hadith = p.todayHadith;
    final last = AppConfig.dailyTarget - 1;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                BkSpace.s18,
                BkSpace.s8,
                BkSpace.s18,
                BkSpace.s24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      BkButton(
                        label: 'Tutup',
                        icon: Icons.close_sharp,
                        variant: BkButtonVariant.outline,
                        expand: false,
                        onPressed: _close,
                      ),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const BkLabel('Hadist hari ini'),
                              const SizedBox(height: BkSpace.s2),
                              Text(
                                '${_index + 1} / ${AppConfig.dailyTarget}',
                                style: BkType.headline,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BkSpace.s12),
                  _Segments(current: _index, count: p.count),
                  const SizedBox(height: BkSpace.s12),
                  Expanded(
                    child: PageView.builder(
                      controller: _pages,
                      itemCount: hadith.length,
                      onPageChanged: (i) {
                        setState(() => _index = i);
                        _shown(i);
                      },
                      itemBuilder:
                          (context, i) => Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: BkSpace.s2,
                            ),
                            child: HadithCard(hadith: hadith[i], number: i + 1),
                          ),
                    ),
                  ),
                  const SizedBox(height: BkSpace.s12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      BkIconButton(
                        icon: Icons.arrow_back_sharp,
                        semanticLabel: 'Hadist sebelumnya',
                        size: BkSize.nav,
                        iconSize: 24,
                        opacity: _index == 0 ? 0.3 : 1,
                        onPressed: _index == 0 ? null : () => _go(_index - 1),
                      ),
                      const BkLabel('← Geser →'),
                      BkIconButton(
                        icon: Icons.arrow_forward_sharp,
                        semanticLabel: 'Hadist berikutnya',
                        size: BkSize.nav,
                        iconSize: 24,
                        filled: true,
                        opacity: _index == last ? 0.3 : 1,
                        onPressed:
                            _index == last ? null : () => _go(_index + 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_celebrating)
            Positioned.fill(
              child: CelebrateOverlay(
                streak: p.streak,
                cheer: p.cheer,
                onHome: _close,
              ),
            ),
        ],
      ),
    );
  }
}

/// Tiga segmen penanda: aktif aksen, sudah dibaca ink, belum putus-putus.
class _Segments extends StatelessWidget {
  const _Segments({required this.current, required this.count});

  final int current;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < AppConfig.dailyTarget; i++) ...[
          if (i > 0) const SizedBox(width: BkSpace.s4),
          Expanded(child: _segment(i)),
        ],
      ],
    );
  }

  Widget _segment(int i) {
    const bar = SizedBox(height: 6);
    final color =
        i == current ? BkColors.accent : (i < count ? BkColors.ink : null);
    if (color != null) return ColoredBox(color: color, child: bar);
    return const BkDashedBorder(child: bar);
  }
}
