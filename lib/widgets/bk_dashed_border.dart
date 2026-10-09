import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Kotak bergaris putus-putus: tanda "belum terisi" (kotak hadist, stempel Belum,
/// kartu petunjuk).
class BkDashedBorder extends StatelessWidget {
  const BkDashedBorder({
    super.key,
    required this.child,
    this.color = BkColors.dashed,
    this.strokeWidth = BkBorderWidth.thin,
    this.dash = 4,
    this.gap = 3,
    this.background,
  });

  final Widget child;
  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _DashedRectPainter(color, strokeWidth, dash, gap),
      child:
          background == null
              ? child
              : ColoredBox(color: background!, child: child),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  _DashedRectPainter(this.color, this.width, this.dash, this.gap);

  final Color color;
  final double width;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width;
    final rect = Rect.fromLTWH(
      width / 2,
      width / 2,
      size.width - width,
      size.height - width,
    );
    drawDashedPath(canvas, Path()..addRect(rect), paint, dash, gap);
  }

  @override
  bool shouldRepaint(_DashedRectPainter old) =>
      old.color != color ||
      old.width != width ||
      old.dash != dash ||
      old.gap != gap;
}

/// Menggambar [path] sebagai garis putus-putus.
void drawDashedPath(
  Canvas canvas,
  Path path,
  Paint paint,
  double dash,
  double gap,
) {
  for (final metric in path.computeMetrics()) {
    var d = 0.0;
    while (d < metric.length) {
      canvas.drawPath(metric.extractPath(d, d + dash), paint);
      d += dash + gap;
    }
  }
}
