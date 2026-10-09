import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Tombol tahan bulat (F-01): cincin terisi dalam 2 detik, getar halus tiap
/// seperenam putaran. Lepas lebih awal → cincin kembali kosong, tidak terjadi apa-apa.
class HoldButton extends StatefulWidget {
  const HoldButton({
    super.key,
    required this.label,
    required this.done,
    required this.onCompleted,
  });

  /// "TAHAN", "LANJUT", atau "BACA LAGI".
  final String label;

  /// Hari sudah selesai: tanda cincin kosong berwarna ink.
  final bool done;
  final VoidCallback onCompleted;

  static const holdDuration = Duration(seconds: 2);
  static const _releaseDuration = Duration(milliseconds: 350);
  static const _ticks = 36;

  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: HoldButton.holdDuration)
        ..addListener(_onTick)
        ..addStatusListener(_onStatus);

  int _lastStep = 0;
  bool _holding = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _onTick() {
    final step = (_c.value * 6).floor();
    final crossed = _holding && step != _lastStep && step < 6;
    if (crossed) HapticFeedback.selectionClick();
    _lastStep = step;
  }

  void _onStatus(AnimationStatus s) {
    if (s == AnimationStatus.completed && _holding) {
      _holding = false;
      HapticFeedback.heavyImpact();
      widget.onCompleted();
      // Cincin kembali kosong begitu layar pembaca mulai terbuka.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _c.value = 0;
      });
    }
  }

  void _start() {
    if (_holding) return;
    _holding = true;
    _c.forward();
  }

  void _end() {
    if (!_holding) return;
    _holding = false;
    if (_c.value > 0) {
      _c.animateBack(0, duration: HoldButton._releaseDuration * _c.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Tahan untuk membaca',
      hint: 'Tahan 2 detik, atau ketuk dua kali untuk langsung membuka',
      onTap: widget.onCompleted,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Listener(
            onPointerDown: (_) => _start(),
            onPointerUp: (_) => _end(),
            onPointerCancel: (_) => _end(),
            onPointerMove: (e) {
              // Jari bergeser keluar dari tombol = dilepas.
              const r = BkSize.hold / 2;
              if ((e.localPosition - const Offset(r, r)).distance > r) _end();
            },
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                return Transform.scale(
                  scale: _c.value > 0 ? 0.97 : 1,
                  child: SizedBox(
                    width: BkSize.hold,
                    height: BkSize.hold,
                    child: CustomPaint(
                      painter: _TickRingPainter(
                        progress: _c.value,
                        done: widget.done,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(BkSpace.s24),
                        child: _Face(label: widget.label),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: BkSpace.s12),
          AnimatedBuilder(
            animation: _c,
            builder:
                (context, _) =>
                    BkLabel(_c.value > 0 ? 'Terus tahan…' : 'Tahan 2 detik'),
          ),
        ],
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: BkColors.ink,
        boxShadow: BkShadows.hold,
      ),
      child: CustomPaint(
        painter: const _DashedCirclePainter(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: BkType.holdLabel),
            const SizedBox(height: BkSpace.s4),
            Text(
              'untuk membaca',
              style: BkType.caption.copyWith(color: BkColors.divider),
            ),
          ],
        ),
      ),
    );
  }
}

class _TickRingPainter extends CustomPainter {
  const _TickRingPainter({required this.progress, required this.done});

  final double progress;
  final bool done;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const radius = 100.0;
    for (var i = 0; i < HoldButton._ticks; i++) {
      final color =
          i / HoldButton._ticks < progress
              ? BkColors.accent
              : (done ? BkColors.ink : BkColors.divider);
      final angle = i * 2 * math.pi / HoldButton._ticks;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawRect(
        Rect.fromCenter(center: const Offset(0, -radius), width: 4, height: 14),
        Paint()..color = color,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_TickRingPainter old) =>
      old.progress != progress || old.done != done;
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = BkColors.inkSoft
          ..style = PaintingStyle.stroke
          ..strokeWidth = BkBorderWidth.thin;
    final rect = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    drawDashedPath(canvas, Path()..addOval(rect), paint, 3, 3);
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => false;
}
