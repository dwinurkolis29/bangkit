import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Garis buku tiap 28dp (baris ke-28 dari atas), seperti kertas bergaris.
class BkRuledPainter extends CustomPainter {
  const BkRuledPainter({this.lineColor = BkColors.ruled});

  final Color lineColor;
  static const double spacing = 28;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = lineColor;
    for (var y = spacing - 1; y < size.height; y += spacing) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), paint);
    }
  }

  @override
  bool shouldRepaint(BkRuledPainter old) => old.lineColor != lineColor;
}

/// Kertas bergaris sebagai latar. Dengan [binder] ada garis margin titik-titik
/// dan tiga lubang binder di kiri (kartu hadist).
class BkPaper extends StatelessWidget {
  const BkPaper({
    super.key,
    required this.child,
    this.binder = false,
    this.lineColor = BkColors.ruled,
    this.color = BkColors.paper,
    this.border,
  });

  final Widget child;
  final bool binder;
  final Color lineColor;
  final Color color;
  final BoxBorder? border;

  /// Lebar jalur margin di kiri bila [binder].
  static const double binderGutter = 26;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color, border: border),
      child: CustomPaint(
        painter: BkRuledPainter(lineColor: lineColor),
        foregroundPainter: binder ? const _BinderPainter() : null,
        child: child,
      ),
    );
  }
}

class _BinderPainter extends CustomPainter {
  const _BinderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Garis margin titik-titik.
    final dot = Paint()..color = BkColors.muted;
    for (var y = 0.0; y < size.height; y += 3) {
      canvas.drawRect(Rect.fromLTWH(BkPaper.binderGutter, y, 1, 1), dot);
    }
    // Tiga lubang binder.
    final fill = Paint()..color = BkColors.screen;
    final edge =
        Paint()
          ..color = BkColors.margin
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
    for (final top in [16.0, 50.0, 84.0]) {
      final c = Offset(13, top + 5);
      canvas.drawCircle(c, 5, fill);
      canvas.drawCircle(c, 4.5, edge);
    }
  }

  @override
  bool shouldRepaint(_BinderPainter old) => false;
}

/// Garis vertikal titik-titik (sisi kiri layar penyemangat).
class BkDottedLine extends StatelessWidget {
  const BkDottedLine({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _DottedPainter(),
    size: const Size(1, double.infinity),
  );
}

class _DottedPainter extends CustomPainter {
  const _DottedPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final dot = Paint()..color = BkColors.muted;
    for (var y = 0.0; y < size.height; y += 3) {
      canvas.drawRect(Rect.fromLTWH(0, y, 1, 1), dot);
    }
  }

  @override
  bool shouldRepaint(_DottedPainter old) => false;
}
