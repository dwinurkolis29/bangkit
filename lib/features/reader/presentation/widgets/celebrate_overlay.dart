import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Layar penyemangat saat hari berhasil: kertas sobek miring dengan "+1".
/// Hanya satu tombol, Kembali ke Beranda (PRD F-03).
class CelebrateOverlay extends StatelessWidget {
  const CelebrateOverlay({
    super.key,
    required this.streak,
    required this.cheer,
    required this.onHome,
  });

  final int streak;
  final String cheer;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: ColoredBox(
        color: BkColors.scrimStrong,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(BkSpace.s24),
            child: Transform.rotate(
              angle: -2 * math.pi / 180,
              child: ClipPath(
                clipper: const _TornTopClipper(),
                child: Container(
                  color: BkColors.screen,
                  child: Stack(
                    children: [
                      const Positioned(
                        left: BkSpace.s18,
                        top: 0,
                        bottom: 0,
                        child: BkDottedLine(),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(34, 20, 20, 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const BkLabel('Hari berturut-turut'),
                            const SizedBox(height: BkSpace.s14),
                            Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  alignment: Alignment.center,
                                  color: BkColors.accent,
                                  child: Text(
                                    '+1',
                                    style: BkType.sectionTitle.copyWith(
                                      color: BkColors.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: BkSpace.s12),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      '$streak HARI',
                                      style: BkType.celebrateNumber,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: BkSpace.s14),
                            Text(
                              cheer,
                              style: BkType.bodyLg.copyWith(height: 23 / 16),
                            ),
                            const SizedBox(height: BkSpace.s14),
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: BkColors.divider,
                            ),
                            const SizedBox(height: BkSpace.s14),
                            BkButton(
                              label: 'Kembali ke Beranda',
                              variant: BkButtonVariant.ink,
                              onPressed: onHome,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tepi atas bergerigi seperti kertas sobek (dari desain: clip-path polygon).
class _TornTopClipper extends CustomClipper<Path> {
  const _TornTopClipper();

  static const _edge = <(double, double)>[
    (0, 0.02),
    (0.07, 0),
    (0.15, 0.02),
    (0.24, 0),
    (0.33, 0.015),
    (0.44, 0),
    (0.56, 0.02),
    (0.68, 0),
    (0.80, 0.015),
    (0.90, 0),
    (1, 0.02),
  ];

  @override
  Path getClip(Size size) {
    final path = Path();
    for (var i = 0; i < _edge.length; i++) {
      final (x, y) = _edge[i];
      final point = Offset(x * size.width, y * size.height);
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    return path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_TornTopClipper old) => false;
}
