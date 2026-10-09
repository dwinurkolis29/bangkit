import 'package:flutter/material.dart';

import '../../features/auth/presentation/auth_screen.dart';
import '../../features/auth/presentation/profile_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/reader/presentation/reader_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import 'routes.dart';

/// Composition root navigasi: satu-satunya tempat `core/` mengenal layar fitur.
/// Hanya 3 layar, jadi Navigator bawaan sudah cukup (PRD bagian 7).
abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return switch (settings.name) {
      Routes.reader => PageRouteBuilder<void>(
        settings: settings,
        // Pembaca terbuka layar penuh dengan pudar singkat.
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (_, _, _) => const ReaderScreen(),
        transitionsBuilder:
            (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
      ),
      Routes.settings => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const SettingsScreen(),
      ),
      Routes.auth => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const AuthScreen(),
      ),
      Routes.profile => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const ProfileScreen(),
      ),
      _ => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const HomeScreen(),
      ),
    };
  }
}
