import 'package:flutter/material.dart';

import '../../../../core/utils/date_labels.dart';
import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Hasil pilihan jam.
typedef ReminderTime = ({int hour, int minute});

const _presets = <ReminderTime>[
  (hour: 5, minute: 0),
  (hour: 7, minute: 0),
  (hour: 21, minute: 0),
];

/// Membuka sheet "Jam pengingat". Mengembalikan jam baru bila "Simpan" ditekan.
Future<ReminderTime?> showTimeSheet(
  BuildContext context,
  ReminderTime initial,
) {
  return showBkSheet<ReminderTime>(
    context,
    builder: (_) => _TimeSheet(initial: initial),
  );
}

class _TimeSheet extends StatefulWidget {
  const _TimeSheet({required this.initial});

  final ReminderTime initial;

  @override
  State<_TimeSheet> createState() => _TimeSheetState();
}

class _TimeSheetState extends State<_TimeSheet> {
  late int _h = widget.initial.hour;
  late int _m = widget.initial.minute;

  static const _minuteStep = 5;

  @override
  Widget build(BuildContext context) {
    final text = DateLabels.time(_h, _m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Jam pengingat'.toUpperCase(),
              style: BkType.headline.copyWith(fontSize: 18),
            ),
            BkIconButton(
              icon: Icons.close_sharp,
              semanticLabel: 'Tutup',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
        const SizedBox(height: BkSpace.s14),
        Row(
          children: [
            Expanded(
              child: _Spinner(
                value: _h,
                label: 'jam',
                onUp: () => setState(() => _h = (_h + 1) % 24),
                onDown: () => setState(() => _h = (_h + 23) % 24),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: BkSpace.s8),
              child: Text(
                ':',
                style: TextStyle(fontSize: 44, fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: _Spinner(
                value: _m,
                label: 'menit',
                onUp: () => setState(() => _m = (_m + _minuteStep) % 60),
                onDown: () => setState(() => _m = (_m + 60 - _minuteStep) % 60),
              ),
            ),
          ],
        ),
        const SizedBox(height: BkSpace.s14),
        Row(
          children: [
            for (final (i, preset) in _presets.indexed) ...[
              if (i > 0) const SizedBox(width: BkSpace.s8),
              Expanded(
                child: _Preset(
                  label: DateLabels.time(preset.hour, preset.minute),
                  selected: preset.hour == _h && preset.minute == _m,
                  onTap:
                      () => setState(() {
                        _h = preset.hour;
                        _m = preset.minute;
                      }),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: BkSpace.s14),
        BkButton(
          label: 'Simpan · $text',
          onPressed: () => Navigator.pop(context, (hour: _h, minute: _m)),
        ),
      ],
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner({
    required this.value,
    required this.label,
    required this.onUp,
    required this.onDown,
  });

  final int value;
  final String label;
  final VoidCallback onUp;
  final VoidCallback onDown;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(border: BkBorders.all),
      child: Column(
        children: [
          _Step(
            icon: Icons.expand_less_sharp,
            semanticLabel: 'Tambah $label',
            onTap: onUp,
            top: false,
          ),
          Container(
            height: 88,
            alignment: Alignment.center,
            color: BkColors.ink,
            child: Text(
              value.toString().padLeft(2, '0'),
              style: BkType.timeLarge,
            ),
          ),
          _Step(
            icon: Icons.expand_more_sharp,
            semanticLabel: 'Kurangi $label',
            onTap: onDown,
            top: true,
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    required this.top,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  /// Garis pemisah di sisi atas (tombol bawah) atau bawah (tombol atas).
  final bool top;

  @override
  Widget build(BuildContext context) {
    const line = BorderSide(color: BkColors.divider, width: BkBorderWidth.thin);
    return BkPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      builder:
          (context, pressed) => Container(
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pressed ? BkColors.pressed : BkColors.screen,
              border: Border(
                top: top ? line : BorderSide.none,
                bottom: top ? BorderSide.none : line,
              ),
            ),
            child: Icon(icon, size: 22, color: BkColors.ink),
          ),
    );
  }
}

class _Preset extends StatelessWidget {
  const _Preset({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BkPressable(
      onTap: onTap,
      builder:
          (context, _) => Container(
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? BkColors.ink : BkColors.screen,
              border: const Border.fromBorderSide(
                BorderSide(color: BkColors.ink, width: BkBorderWidth.thin),
              ),
            ),
            child: Text(
              label,
              style: BkType.button.copyWith(
                fontSize: 13,
                color: selected ? BkColors.screen : BkColors.ink,
              ),
            ),
          ),
    );
  }
}
