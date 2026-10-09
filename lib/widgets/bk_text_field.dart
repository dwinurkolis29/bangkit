import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Kolom isian bersudut tajam: label kecil di atas, garis tebal 2px, keterangan di bawah.
class BkTextField extends StatelessWidget {
  const BkTextField({
    super.key,
    required this.label,
    required this.controller,
    this.helper,
    this.maxLength,
    this.onChanged,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? helper;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label.toUpperCase(), style: BkType.label),
        const SizedBox(height: BkSpace.s6),
        TextField(
          controller: controller,
          maxLength: maxLength,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textInputAction: textInputAction,
          style: BkType.field,
          cursorColor: BkColors.accent,
          cursorWidth: 2,
          decoration: const InputDecoration(
            counterText: '',
            isDense: false,
            filled: true,
            fillColor: BkColors.screen,
            contentPadding: EdgeInsets.symmetric(horizontal: 13, vertical: 14),
            border: _border,
            enabledBorder: _border,
            focusedBorder: _border,
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: BkSpace.s6),
          Text(helper!, style: BkType.caption),
        ],
      ],
    );
  }

  static const _border = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: BkColors.ink, width: 2),
  );
}
