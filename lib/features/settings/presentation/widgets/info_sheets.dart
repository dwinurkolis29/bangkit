import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/config/app_config.dart';
import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// "Laporkan kesalahan hadist": tampilkan alamat email dan tombol salin.
/// Memakai salin agar tidak perlu paket tambahan (PRD bagian 7: hanya 4 package).
Future<void> showReportSheet(BuildContext context) {
  return showBkSheet<void>(context, builder: (_) => const _ReportContent());
}

class _ReportContent extends StatelessWidget {
  const _ReportContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BkLabel('Laporkan kesalahan'),
        const SizedBox(height: BkSpace.s6),
        Text('Ada yang keliru?'.toUpperCase(), style: BkType.headline),
        const SizedBox(height: BkSpace.s8),
        Text(
          'Kirim email berisi kitab dan nomor hadist yang menurutmu keliru, beserta '
          'alasannya. Kami periksa bersama peninjau hadist.',
          style: BkType.body.copyWith(color: BkColors.inkSoft),
        ),
        const SizedBox(height: BkSpace.s12),
        Container(
          padding: const EdgeInsets.all(BkSpace.s12),
          decoration: const BoxDecoration(border: BkBorders.all),
          child: SelectableText(AppConfig.reportEmail, style: BkType.itemTitle),
        ),
        const SizedBox(height: BkSpace.s14),
        BkButton(
          label: 'Salin alamat email',
          icon: Icons.mail_sharp,
          onPressed: () async {
            await Clipboard.setData(
              const ClipboardData(text: AppConfig.reportEmail),
            );
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ],
    );
  }
}
