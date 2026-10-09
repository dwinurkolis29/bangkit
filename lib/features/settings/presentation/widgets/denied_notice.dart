import 'package:flutter/material.dart';

import '../../../../widgets/widgets.dart';

/// Peringatan izin notifikasi ditolak (PRD F-04). Aplikasi tetap bisa dipakai penuh.
class DeniedNotice extends StatelessWidget {
  const DeniedNotice({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return BkAlertBox(
      icon: Icons.notifications_off_sharp,
      bold: 'Notifikasi dimatikan di ponsel.',
      text: 'Aplikasi tetap bisa dipakai penuh, hanya tanpa pengingat.',
      action: BkButton(
        label: 'Buka pengaturan ponsel',
        variant: BkButtonVariant.outline,
        height: 40,
        onPressed: onOpenSettings,
      ),
    );
  }
}
