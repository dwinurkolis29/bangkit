import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/account/account_controller.dart';
import '../../../core/progress/progress_controller.dart';
import '../../../core/reminder/reminder_controller.dart';
import '../../../core/router/routes.dart';
import '../../../core/utils/date_labels.dart';
import '../../../core/utils/greeting.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import 'widgets/hold_button.dart';
import 'widgets/permission_sheet.dart';
import 'widgets/restored_banner.dart';
import 'widgets/streak_card.dart';
import 'widgets/today_progress.dart';

/// Beranda: hari berturut-turut, status hari ini, dan tombol tahan besar (F-01, F-03).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _askPermissionOnce());
  }

  /// Izin notifikasi diminta sekali pada pembukaan pertama (PRD F-04).
  Future<void> _askPermissionOnce() async {
    final reminder = context.read<ReminderController>();
    if (!mounted || reminder.permissionAsked) return;
    final allow = await showPermissionSheet(
      context,
      hour: reminder.hour,
      minute: reminder.minute,
    );
    await reminder.answerPermissionPrompt(allow: allow);
  }

  void _openReader() {
    context.read<ProgressController>().dismissHint();
    Navigator.pushNamed(context, Routes.reader);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressController>();
    final account = context.watch<AccountController>();
    final title = Greeting.title(
      p.now,
      signedIn: account.isSignedIn,
      nickname: account.nickname,
    );
    final holdLabel = p.done ? 'BACA LAGI' : (p.count > 0 ? 'LANJUT' : 'TAHAN');
    final remaining = 3 - p.count;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            BkSpace.s18,
            BkSpace.s8,
            BkSpace.s18,
            BkSpace.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(
                date: DateLabels.today(p.now),
                title: title,
                onSettings: () => Navigator.pushNamed(context, Routes.settings),
              ),
              const SizedBox(height: BkSpace.s14),
              if (account.showRestored) ...[
                RestoredBanner(
                  streak: p.streak,
                  onClose: account.dismissRestored,
                ),
                const SizedBox(height: BkSpace.s14),
              ],
              StreakCard(
                streak: p.streak,
                best: p.best,
                broken: p.broken,
                previous: p.previousStreak,
              ),
              const SizedBox(height: BkSpace.s14),
              TodayProgress(count: p.count, done: p.done),
              if (p.showHint) ...[
                const SizedBox(height: BkSpace.s14),
                const BkHintCard(
                  icon: Icons.touch_app_sharp,
                  text: 'Tahan tombol, lalu geser untuk membaca.',
                ),
              ] else if (p.done) ...[
                const SizedBox(height: BkSpace.s14),
                const BkBanner(
                  bold: 'Hari ini selesai.',
                  text: 'Sampai jumpa besok pagi.',
                  accent: true,
                ),
              ] else if (p.broken) ...[
                const SizedBox(height: BkSpace.s14),
                const BkBanner(
                  bold: 'Kemarin terlewat. Tidak apa-apa.',
                  text:
                      'Baca 3 hadist hari ini dan mulai lagi dari hari pertama.',
                ),
              ] else if (p.count > 0) ...[
                const SizedBox(height: BkSpace.s14),
                BkBanner(
                  bold: 'Tinggal $remaining hadist lagi.',
                  text: 'Lanjutkan dari hadist terakhir.',
                ),
              ],
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: HoldButton(
                      label: holdLabel,
                      done: p.done,
                      onCompleted: _openReader,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.date,
    required this.title,
    required this.onSettings,
  });

  final String date;
  final String title;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BkLabel(date),
              const SizedBox(height: BkSpace.s4),
              Text(
                title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BkType.title,
              ),
            ],
          ),
        ),
        BkIconButton(
          icon: Icons.settings_sharp,
          semanticLabel: 'Pengaturan',
          onPressed: onSettings,
        ),
      ],
    );
  }
}
