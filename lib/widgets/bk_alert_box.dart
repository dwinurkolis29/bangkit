import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Peringatan berbingkai merah dengan ikon: "Gagal masuk dengan Google.",
/// "Notifikasi dimatikan di ponsel." Teks tetap `ink`; merah hanya ikon dan garis.
class BkAlertBox extends StatelessWidget {
  const BkAlertBox({
    super.key,
    required this.icon,
    required this.bold,
    required this.text,
    this.action,
  });

  final IconData icon;
  final String bold;
  final String text;

  /// Tombol di bawah teks (mis. Buka pengaturan ponsel).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: BkSpace.s12,
        vertical: BkSpace.s10,
      ),
      decoration: const BoxDecoration(
        border: Border.fromBorderSide(
          BorderSide(color: BkColors.error, width: BkBorderWidth.thick),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: BkColors.error),
              const SizedBox(width: BkSpace.s8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: BkType.bodySm,
                    children: [
                      TextSpan(
                        text: bold,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' $text'),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (action != null) ...[const SizedBox(height: BkSpace.s10), action!],
        ],
      ),
    );
  }
}
