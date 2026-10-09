import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Label kecil huruf kapital berjarak lebar, mis. "HARI BERTURUT-TURUT".
/// Pemanggil menulis teks normal; huruf kapital dibuat di sini.
class BkLabel extends StatelessWidget {
  const BkLabel(this.text, {super.key, this.color, this.strong = false});

  final String text;
  final Color? color;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final base = strong ? BkType.labelStrong : BkType.label;
    return Text(
      text.toUpperCase(),
      style: color == null ? base : base.copyWith(color: color),
    );
  }
}

/// Judul bagian dengan garis bawah tebal (Pengaturan: "Pengingat harian", "Tentang").
class BkSectionHeader extends StatelessWidget {
  const BkSectionHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: BkSpace.s8),
      decoration: const BoxDecoration(border: BkBorders.bottom),
      child: BkLabel(text),
    );
  }
}
