import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/account/account_controller.dart';
import '../../../../core/account/auth_gateway.dart';
import '../../../../core/progress/progress_controller.dart';
import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';

/// Konfirmasi hapus akun (syarat Google Play: hapus akun dari dalam aplikasi).
/// Mengembalikan true bila akun terhapus. Tidak bisa ditutup saat sedang menghapus.
Future<bool> showDeleteAccountSheet(BuildContext context) async {
  final done = await showBkSheet<bool>(
    context,
    borderColor: BkColors.error,
    enableDrag: false,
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
  bool _failed = false;

  Future<void> _delete() async {
    final account = context.read<AccountController>();
    setState(() {
      _busy = true;
      _failed = false;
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
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressController>();
    final email = context.watch<AccountController>().user?.email ?? '';

    return PopScope(
      canPop: !_busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const BkLabel('Hapus akun', color: BkColors.error),
          const SizedBox(height: BkSpace.s6),
          Text('Hapus akun permanen?'.toUpperCase(), style: BkType.headline),
          const SizedBox(height: BkSpace.s6),
          Text(
            'Tindakan ini tidak bisa dibatalkan. Yang akan dihapus:',
            style: BkType.body.copyWith(color: BkColors.inkSoft),
          ),
          const SizedBox(height: BkSpace.s14),
          Container(
            decoration: const BoxDecoration(border: BkBorders.topThin),
            child: Column(
              children: [
                _Item(
                  Icons.local_fire_department_sharp,
                  'Hari berturut-turut · ${progress.streak} hari, terbaik ${progress.best}',
                ),
                const _Item(
                  Icons.badge_sharp,
                  'Nama panggilan dan jam pengingat',
                ),
                _Item(Icons.link_off_sharp, 'Tautan ke $email'),
              ],
            ),
          ),
          if (_failed) ...[
            const SizedBox(height: BkSpace.s14),
            const BkAlertBox(
              icon: Icons.error_sharp,
              bold: 'Gagal menghapus akun.',
              text: 'Akunmu belum terhapus. Periksa koneksi lalu coba lagi.',
            ),
          ],
          const SizedBox(height: BkSpace.s14),
          Opacity(
            opacity: _busy ? 0.6 : 1,
            child: BkButton(
              label:
                  _busy ? 'Menghapus…' : (_failed ? 'Coba lagi' : 'Hapus akun'),
              variant: BkButtonVariant.danger,
              onPressed: _busy ? null : _delete,
            ),
          ),
          const SizedBox(height: BkSpace.s14),
          Opacity(
            opacity: _busy ? 0.6 : 1,
            child: BkButton(
              label: 'Batal',
              variant: BkButtonVariant.outline,
              height: BkSize.nav,
              onPressed: _busy ? null : () => Navigator.pop(context, false),
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(vertical: BkSpace.s6),
      decoration: const BoxDecoration(border: BkBorders.listDivider),
      child: Row(
        children: [
          Icon(icon, size: 18, color: BkColors.ink),
          const SizedBox(width: BkSpace.s10),
          Expanded(child: Text(text, style: BkType.bodySm)),
        ],
      ),
    );
  }
}
