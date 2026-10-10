import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Kolom isian bersudut tajam: label kecil di atas (opsional), garis tebal 2px,
/// keterangan di bawah dengan penghitung huruf di kanan (opsional).
class BkTextField extends StatelessWidget {
  const BkTextField({
    super.key,
    required this.controller,
    this.label,
    this.helper,
    this.showCounter = false,
    this.maxLength,
    this.onChanged,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String? label;
  final String? helper;

  /// Tampilkan "n/maks" di kanan keterangan (perlu [maxLength]).
  final bool showCounter;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) ...[
          Text(label!.toUpperCase(), style: BkType.label),
          const SizedBox(height: BkSpace.s6),
        ],
        TextField(
          controller: controller,
          maxLength: maxLength,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textInputAction: textInputAction,
          autofocus: autofocus,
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
        if (helper != null || showCounter) ...[
          const SizedBox(height: BkSpace.s6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(helper ?? '', style: BkType.caption)),
              if (showCounter && maxLength != null)
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder:
                      (context, value, _) => Padding(
                        padding: const EdgeInsets.only(left: BkSpace.s8),
                        child: Text(
                          '${value.text.characters.length}/$maxLength',
                          style: BkType.caption,
                        ),
                      ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  static const _border = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: BkColors.ink, width: 2),
  );
}
