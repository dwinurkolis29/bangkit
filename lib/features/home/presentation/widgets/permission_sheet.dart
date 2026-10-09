import 'package:flutter/material.dart';

import '../../../../core/utils/date_labels.dart';
import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Kartu izin notifikasi (sekali, pembukaan pertama): penjelasan satu kalimat
/// dan dua tombol. Menutup dengan true (Izinkan) atau false (Nanti saja).
Future<bool> showPermissionSheet(
  BuildContext context, {
  required int hour,
  required int minute,
}) async {
  final allow = await showBkSheet<bool>(
    context,
    builder: (_) => _PermissionContent(time: DateLabels.time(hour, minute)),
  );
  return allow ?? false;
}

class _PermissionContent extends StatelessWidget {
  const _PermissionContent({required this.time});

  final String time;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: const BoxDecoration(border: BkBorders.all),
            child: const Icon(
              Icons.notifications_sharp,
              size: 28,
              color: BkColors.ink,
            ),
          ),
        ),
        const SizedBox(height: BkSpace.s14),
        const BkLabel('Pengingat'),
        const SizedBox(height: BkSpace.s6),
        Text(
          'Boleh kami ingatkan tiap pagi?'.toUpperCase(),
          style: BkType.headline,
        ),
        const SizedBox(height: BkSpace.s6),
        Text(
          'Satu notifikasi sehari pukul $time supaya kamu tidak lupa membaca.',
          style: BkType.body.copyWith(color: BkColors.inkSoft),
        ),
        const SizedBox(height: BkSpace.s14),
        BkButton(
          label: 'Izinkan',
          onPressed: () => Navigator.pop(context, true),
        ),
        const SizedBox(height: BkSpace.s6),
        BkButton(
          label: 'Nanti saja',
          variant: BkButtonVariant.text,
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}
