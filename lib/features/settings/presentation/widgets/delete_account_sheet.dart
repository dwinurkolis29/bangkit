import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/account/account_controller.dart';
import '../../../../core/account/auth_gateway.dart';
import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Konfirmasi hapus akun (syarat Google Play: hapus akun dari dalam aplikasi).
/// Mengembalikan true bila akun terhapus.
Future<bool> showDeleteAccountSheet(BuildContext context) async {
  final done = await showBkSheet<bool>(
    context,
    builder: (_) => const _DeleteContent(),
  );
  return done ?? false;
}

class _DeleteContent extends StatefulWidget {
  const _DeleteContent();

  @override
  State<_DeleteContent> createState() => _DeleteContentState();
}

class _DeleteContentState extends State<_DeleteContent> {
  bool _busy = false;
  bool _error = false;

  Future<void> _delete() async {
    final account = context.read<AccountController>();
    setState(() {
      _busy = true;
      _error = false;
    });
    try {
      await account.deleteAccount();
      if (mounted) Navigator.pop(context, true);
    } on AuthCancelled {
      if (mounted) setState(() => _busy = false);
    } on AuthFailed {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BkLabel('Hapus akun'),
        const SizedBox(height: BkSpace.s6),
        Text('Hapus akun ini?'.toUpperCase(), style: BkType.headline),
        const SizedBox(height: BkSpace.s8),
        Text(
          'Akun dan hari berturut-turutmu di cloud dihapus permanen dan tidak bisa '
          'dikembalikan. Kamu akan diminta memilih akun Google sekali lagi untuk '
          'memastikan. Hadist tetap bisa dibaca tanpa akun.',
          style: BkType.body.copyWith(color: BkColors.inkSoft),
        ),
        if (_error) ...[
          const SizedBox(height: BkSpace.s12),
          const BkAlertBox(
            icon: Icons.error_sharp,
            bold: 'Gagal menghapus akun.',
            text: 'Periksa koneksi internet lalu coba lagi.',
          ),
        ],
        const SizedBox(height: BkSpace.s14),
        BkButton(
          label: _busy ? 'Menghapus…' : 'Hapus akun',
          variant: BkButtonVariant.danger,
          onPressed: _busy ? null : _delete,
        ),
        const SizedBox(height: BkSpace.s6),
        BkButton(
          label: 'Batal',
          variant: BkButtonVariant.text,
          onPressed: _busy ? null : () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}
