import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/account/account_controller.dart';
import 'core/config/app_config.dart';
import 'core/progress/progress_controller.dart';
import 'core/reminder/reminder_controller.dart';
import 'core/report/report_gateway.dart';
import 'core/router/app_router.dart';
import 'core/router/routes.dart';
import 'theme/theme.dart';

/// Akar aplikasi: menyediakan controller, tema, dan navigasi.
class BangkitApp extends StatefulWidget {
  const BangkitApp({
    super.key,
    required this.progress,
    required this.reminder,
    required this.account,
    required this.reports,
  });

  final ProgressController progress;
  final AccountController account;
  final ReportGateway reports;
  final ReminderController reminder;

  @override
  State<BangkitApp> createState() => _BangkitAppState();
}

class _BangkitAppState extends State<BangkitApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Pengingat dijadwalkan ulang setiap aplikasi dibuka (PRD bagian 7).
    widget.reminder.start();
    widget.account.sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Bisa jadi sudah ganti hari saat aplikasi dibuka kembali.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    widget.progress.onResume();
    widget.reminder.start();
    widget.account.sync();
  }

  /// Pembukaan pertama: Masuk (bisa dilewati). Masuk tapi belum isi nama: lanjutkan
  /// profil. Selain itu langsung Beranda, juga saat Firebase belum dikonfigurasi.
  String get _initialRoute {
    if (widget.account.needsProfile) return Routes.profile;
    if (widget.account.needsAuth) return Routes.auth;
    return Routes.home;
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.progress),
        ChangeNotifierProvider.value(value: widget.reminder),
        ChangeNotifierProvider.value(value: widget.account),
        Provider<ReportGateway>.value(value: widget.reports),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        themeMode: ThemeMode.light,
        initialRoute: _initialRoute,
        onGenerateRoute: AppRouter.onGenerateRoute,
        // Hanya satu layar awal. Tanpa ini Flutter ikut membangun "/" di bawah
        // "/auth", sehingga Beranda (dan kartu izin) muncul di balik layar Masuk.
        onGenerateInitialRoutes:
            (name) => [AppRouter.onGenerateRoute(RouteSettings(name: name))],
      ),
    );
  }
}
