import 'package:flutter/material.dart';

import '../../../../core/account/account_controller.dart';
import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';
import 'settings_row.dart';

/// Bagian "Akun" di Pengaturan. Sudah masuk: kartu akun, Keluar, Hapus akun.
/// Belum masuk: ajakan masuk (akun itu pilihan). Tanpa Firebase: tidak tampil.
class AccountSection extends StatelessWidget {
  const AccountSection({
    super.key,
    required this.account,
    required this.onSignIn,
    required this.onSignOut,
    required this.onDelete,
  });

  final AccountController account;
  final VoidCallback onSignIn;
  final VoidCallback onSignOut;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final user = account.user;
    if (user == null && !account.available) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: BkSpace.s18),
        const BkSectionHeader('Akun'),
        if (user != null) ...[
          Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(vertical: BkSpace.s8),
            decoration: const BoxDecoration(border: BkBorders.listDivider),
            child: Row(
              children: [
                BkAvatar(initials: user.initials),
                const SizedBox(width: BkSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName.isEmpty
                            ? user.email
                            : user.displayName,
                        style: BkType.itemTitle,
                      ),
                      const SizedBox(height: 1),
                      Text('${user.email} · Google', style: BkType.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SettingsRow(
            title: 'Keluar',
            leading: Icons.logout_sharp,
            tone: SettingsTone.danger,
            minHeight: 56,
            onTap: account.isBusy ? null : onSignOut,
          ),
          SettingsRow(
            title: 'Hapus akun',
            subtitle: 'Hapus akun dan data di cloud',
            leading: Icons.delete_outline_sharp,
            tone: SettingsTone.danger,
            minHeight: 56,
            onTap: account.isBusy ? null : onDelete,
          ),
        ] else
          SettingsRow(
            title: 'Masuk dengan Google',
            subtitle: 'Simpan hari berturut-turut agar aman saat ganti ponsel',
            leading: Icons.account_circle_sharp,
            minHeight: 64,
            trailing: const SettingsChevron(),
            onTap: onSignIn,
          ),
      ],
    );
  }
}
