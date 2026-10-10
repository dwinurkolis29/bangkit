import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/account/account_controller.dart';
import '../../../core/config/app_config.dart';
import '../../../core/router/routes.dart';
import '../../../core/reminder/reminder_controller.dart';
import '../../../core/widgets/privacy_sheet.dart';
import '../../../core/utils/date_labels.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import 'widgets/account_section.dart';
import 'widgets/delete_account_sheet.dart';
import 'widgets/denied_notice.dart';
import 'widgets/logout_sheet.dart';
import 'widgets/nickname_sheet.dart';
import 'widgets/report_sheet.dart';
import 'widgets/settings_row.dart';
import 'widgets/time_sheet.dart';

/// Pengaturan: sakelar dan jam pengingat, sumber hadist, lapor kesalahan, privasi (F-04).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ReminderController>().refreshPermission();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Kembali dari pengaturan ponsel: cek lagi apakah izin sudah diberikan.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<ReminderController>().refreshPermission();
    }
  }

  Future<void> _signOut() async {
    final account = context.read<AccountController>();
    final ok = await showLogoutSheet(context, offline: account.hasUnsynced);
    if (!ok || !mounted) return;
    await account.signOut();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, Routes.auth, (_) => false);
    }
  }

  Future<void> _deleteAccount() async {
    // Toast tampil di layar Masuk setelah pindah layar: tangkap messenger dulu.
    final messenger = ScaffoldMessenger.of(context);
    final deleted = await showDeleteAccountSheet(context);
    if (!deleted || !mounted) return;
    showBkToastOn(messenger, 'Akun dan semua datanya sudah dihapus.');
    Navigator.pushNamedAndRemoveUntil(context, Routes.auth, (_) => false);
  }

  Future<void> _editNickname() async {
    final account = context.read<AccountController>();
    final nick = await showNicknameSheet(context, account.nickname ?? '');
    if (nick == null || !mounted) return;
    account.updateNickname(nick);
    showBkToast(context, 'Nama panggilan disimpan.');
  }

  Future<void> _report() async {
    final sent = await showReportSheet(context);
    if (!sent || !mounted) return;
    showBkToast(context, 'Laporan terkirim. Terima kasih.');
  }

  Future<void> _pickTime(ReminderController r) async {
    final picked = await showTimeSheet(context, (
      hour: r.hour,
      minute: r.minute,
    ));
    if (picked != null) await r.setTime(picked.hour, picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final r = context.watch<ReminderController>();
    final account = context.watch<AccountController>();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            BkSpace.s18,
            BkSpace.s8,
            BkSpace.s18,
            BkSpace.s24,
          ),
          children: [
            Row(
              children: [
                BkIconButton(
                  icon: Icons.arrow_back_sharp,
                  semanticLabel: 'Kembali',
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: BkSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BkLabel('${AppConfig.appName} · v${AppConfig.version}'),
                      const SizedBox(height: BkSpace.s2),
                      Text(
                        'Pengaturan'.toUpperCase(),
                        style: BkType.sectionTitle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: BkSpace.s18),
            const BkSectionHeader('Pengingat harian'),
            SettingsRow(
              title: 'Ingatkan saya',
              subtitle: 'Satu kali sehari',
              trailing: BkSwitch(value: r.isOn),
              onTap: r.toggle,
            ),
            SettingsRow(
              title: 'Jam pengingat',
              subtitle: 'Tidak muncul jika hari ini sudah selesai',
              minHeight: 72,
              opacity: r.isOn ? 1 : 0.4,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(DateLabels.time(r.hour, r.minute), style: BkType.time),
                  const SizedBox(width: BkSpace.s4),
                  const SettingsChevron(),
                ],
              ),
              onTap: r.isOn ? () => _pickTime(r) : null,
            ),
            if (r.isDenied) ...[
              const SizedBox(height: BkSpace.s12),
              DeniedNotice(onOpenSettings: r.openSystemSettings),
            ],
            AccountSection(
              account: account,
              onSignIn: () => Navigator.pushNamed(context, Routes.auth),
              onNickname: _editNickname,
              onSignOut: _signOut,
              onDelete: _deleteAccount,
            ),
            const SizedBox(height: BkSpace.s18),
            const BkSectionHeader('Tentang'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: BkSpace.s14),
              decoration: const BoxDecoration(border: BkBorders.listDivider),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sumber hadist', style: BkType.itemTitle),
                  const SizedBox(height: BkSpace.s6),
                  Text(
                    'Hadist diambil dari kitab induk dengan derajat shahih atau hasan. '
                    'Setiap hadist dan terjemahannya ditinjau ahli hadist sebelum dimasukkan.',
                    style: BkType.bodySm.copyWith(
                      color: BkColors.inkSoft,
                      height: 20 / 13,
                    ),
                  ),
                ],
              ),
            ),
            SettingsRow(
              title: 'Laporkan kesalahan hadist',
              leading: Icons.mail_sharp,
              minHeight: 56,
              trailing: const SettingsChevron(),
              onTap: _report,
            ),
            SettingsRow(
              title: 'Kebijakan privasi',
              leading: Icons.shield_sharp,
              minHeight: 56,
              trailing: const SettingsChevron(),
              onTap: () => showPrivacySheet(context),
            ),
            const SizedBox(height: BkSpace.s18),
            Text(
              account.isSignedIn
                  ? 'Hadist tersimpan offline\nHari berturut-turut disinkronkan ke akun'
                  : 'Belum masuk\nSemua data tersimpan di ponsel ini',
              textAlign: TextAlign.center,
              style: BkType.caption,
            ),
          ],
        ),
      ),
    );
  }
}
