import 'package:flutter/material.dart';

import '../../../../core/account/account_controller.dart';
import '../../../../theme/theme.dart';
import '../../../../widgets/widgets.dart';
import 'settings_row.dart';

/// Bagian "Akun" di Pengaturan. Sudah masuk: kartu akun dengan status sinkron, Nama
/// panggilan, Keluar, Hapus akun. Belum masuk: ajakan masuk. Tanpa Firebase: tidak tampil.
class AccountSection extends StatelessWidget {
  const AccountSection({
    super.key,
    required this.account,
    required this.onSignIn,
    required this.onNickname,
    required this.onSignOut,
    required this.onDelete,
  });

  final AccountController account;
  final VoidCallback onSignIn;
  final VoidCallback onNickname;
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
                      Text(user.email, style: BkType.caption),
                      _SyncStatus(unsynced: account.unsyncedChanges),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SettingsRow(
            title: 'Nama panggilan',
            leading: Icons.badge_sharp,
            minHeight: 56,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Text(
                    account.nickname ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BkType.body,
                  ),
                ),
                const SizedBox(width: BkSpace.s4),
                const SettingsChevron(),
              ],
            ),
            onTap: onNickname,
          ),
          SettingsRow(
            title: 'Keluar',
            leading: Icons.logout_sharp,
            minHeight: 56,
            onTap: account.isBusy ? null : onSignOut,
          ),
          SettingsRow(
            title: 'Hapus akun',
            leading: Icons.delete_forever_sharp,
            tone: SettingsTone.danger,
            minHeight: 56,
            onTap: account.isBusy ? null : onDelete,
          ),
        ] else
          BkPressable(
            onTap: onSignIn,
            builder:
                (context, pressed) => Container(
                  constraints: const BoxConstraints(minHeight: 72),
                  padding: const EdgeInsets.symmetric(vertical: BkSpace.s8),
                  decoration: BoxDecoration(
                    color: pressed ? BkColors.pressed : Colors.transparent,
                    border: BkBorders.listDivider,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: BkColors.surface,
                          border: BkBorders.all,
                        ),
                        child: const BkGoogleLogo(),
                      ),
                      const SizedBox(width: BkSpace.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Masuk dengan Google',
                              style: BkType.itemTitle,
                            ),
                            const SizedBox(height: BkSpace.s2),
                            const Text(
                              'Simpan hari berturut-turut ke akun',
                              style: BkType.caption,
                            ),
                          ],
                        ),
                      ),
                      const SettingsChevron(),
                    ],
                  ),
                ),
          ),
      ],
    );
  }
}

/// "Tersinkron" atau "Offline · N perubahan belum terkirim" (merah).
class _SyncStatus extends StatelessWidget {
  const _SyncStatus({required this.unsynced});

  final int unsynced;

  @override
  Widget build(BuildContext context) {
    final offline = unsynced > 0;
    final color = offline ? BkColors.error : BkColors.inkSoft;
    return Padding(
      padding: const EdgeInsets.only(top: BkSpace.s2),
      child: Row(
        children: [
          Icon(
            offline ? Icons.cloud_off_sharp : Icons.cloud_done_sharp,
            size: 14,
            color: color,
          ),
          const SizedBox(width: BkSpace.s4),
          Flexible(
            child: Text(
              offline
                  ? 'Offline · $unsynced perubahan belum terkirim'
                  : 'Tersinkron',
              style: BkType.caption.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
