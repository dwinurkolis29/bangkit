import 'package:flutter/material.dart';

import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Konfirmasi Keluar. Bila [offline] (ada perubahan belum terkirim) tampil peringatan
/// dan tombol berubah jadi "Tetap keluar". Mengembalikan true bila pengguna setuju.
Future<bool> showLogoutSheet(
  BuildContext context, {
  required bool offline,
}) async {
  final ok = await showBkSheet<bool>(
    context,
    builder: (_) => _LogoutContent(offline: offline),
  );
  return ok ?? false;
}

class _LogoutContent extends StatelessWidget {
  const _LogoutContent({required this.offline});

  final bool offline;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BkLabel('Keluar'),
        const SizedBox(height: BkSpace.s6),
        Text('Keluar dari akun?'.toUpperCase(), style: BkType.headline),
        const SizedBox(height: BkSpace.s6),
        Text(
          'Data di ponsel ini akan dihapus. Hari berturut-turut tetap tersimpan di akun dan kembali saat kamu masuk lagi.',
          style: BkType.body.copyWith(color: BkColors.inkSoft),
        ),
        if (offline) ...[
          const SizedBox(height: BkSpace.s14),
          const BkAlertBox(
            icon: Icons.cloud_off_sharp,
            bold: 'Perubahan terakhir belum terkirim.',
            text:
                'Kamu sedang offline. Bacaan hari ini akan hilang jika keluar sekarang.',
          ),
        ],
        const SizedBox(height: BkSpace.s14),
        BkButton(
          label: offline ? 'Tetap keluar' : 'Keluar',
          variant: BkButtonVariant.ink,
          onPressed: () => Navigator.pop(context, true),
        ),
        const SizedBox(height: BkSpace.s14),
        BkButton(
          label: 'Batal',
          variant: BkButtonVariant.outline,
          height: BkSize.nav,
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}
