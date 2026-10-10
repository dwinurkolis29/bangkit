import 'package:flutter/material.dart';

/// Logo "G" Google berwarna, digambar dari path SVG resmi (viewBox 48x48) agar
/// tidak perlu paket SVG. Jangan diubah warna atau bentuknya (pedoman merek Google).
class BkGoogleLogo extends StatelessWidget {
  const BkGoogleLogo({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _GooglePainter()),
    ),
  );
}

const _segments = <(Color, String)>[
  (
    Color(0xFFEA4335),
    'M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z',
  ),
  (
    Color(0xFF4285F4),
    'M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z',
  ),
  (
    Color(0xFFFBBC05),
    'M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z',
  ),
  (
    Color(0xFF34A853),
    'M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z',
  ),
];

class _GooglePainter extends CustomPainter {
  const _GooglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    for (final (color, d) in _segments) {
      canvas.drawPath(
        parseSvgPath(d),
        Paint()
          ..color = color
          ..isAntiAlias = true,
      );
    }
  }

  @override
  bool shouldRepaint(_GooglePainter old) => false;
}

final _numberPattern = RegExp(r'-?(?:\d+\.?\d*|\.\d+)(?:e[-+]?\d+)?');

/// Penafsir path SVG minimal: M m L l H h V v C c S s Z z (cukup untuk logo ini).
Path parseSvgPath(String d) {
  final path = Path();
  final tokens = RegExp(
    r'([MmLlHhVvCcSsZz])([^MmLlHhVvCcSsZz]*)',
  ).allMatches(d);
  var x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
  double? lastCx, lastCy; // titik kendali kedua kurva sebelumnya, untuk S/s

  for (final m in tokens) {
    final cmd = m.group(1)!;
    final n =
        _numberPattern
            .allMatches(m.group(2)!)
            .map((e) => double.parse(e.group(0)!))
            .toList();
    final rel = cmd == cmd.toLowerCase();
    var i = 0;

    switch (cmd.toUpperCase()) {
      case 'M':
        while (i + 1 < n.length) {
          x = rel ? x + n[i] : n[i];
          y = rel ? y + n[i + 1] : n[i + 1];
          if (i == 0) {
            path.moveTo(x, y);
            startX = x;
            startY = y;
          } else {
            path.lineTo(x, y);
          }
          i += 2;
        }
        lastCx = lastCy = null;
      case 'L':
        while (i + 1 < n.length) {
          x = rel ? x + n[i] : n[i];
          y = rel ? y + n[i + 1] : n[i + 1];
          path.lineTo(x, y);
          i += 2;
        }
        lastCx = lastCy = null;
      case 'H':
        for (final v in n) {
          x = rel ? x + v : v;
          path.lineTo(x, y);
        }
        lastCx = lastCy = null;
      case 'V':
        for (final v in n) {
          y = rel ? y + v : v;
          path.lineTo(x, y);
        }
        lastCx = lastCy = null;
      case 'C':
        while (i + 5 < n.length) {
          final c1x = rel ? x + n[i] : n[i];
          final c1y = rel ? y + n[i + 1] : n[i + 1];
          final c2x = rel ? x + n[i + 2] : n[i + 2];
          final c2y = rel ? y + n[i + 3] : n[i + 3];
          final ex = rel ? x + n[i + 4] : n[i + 4];
          final ey = rel ? y + n[i + 5] : n[i + 5];
          path.cubicTo(c1x, c1y, c2x, c2y, ex, ey);
          lastCx = c2x;
          lastCy = c2y;
          x = ex;
          y = ey;
          i += 6;
        }
      case 'S':
        while (i + 3 < n.length) {
          final c1x = lastCx == null ? x : 2 * x - lastCx;
          final c1y = lastCy == null ? y : 2 * y - lastCy;
          final c2x = rel ? x + n[i] : n[i];
          final c2y = rel ? y + n[i + 1] : n[i + 1];
          final ex = rel ? x + n[i + 2] : n[i + 2];
          final ey = rel ? y + n[i + 3] : n[i + 3];
          path.cubicTo(c1x, c1y, c2x, c2y, ex, ey);
          lastCx = c2x;
          lastCy = c2y;
          x = ex;
          y = ey;
          i += 4;
        }
      case 'Z':
        path.close();
        x = startX;
        y = startY;
        lastCx = lastCy = null;
    }
  }
  return path;
}
