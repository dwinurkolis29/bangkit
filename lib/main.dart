import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'core/account/account_controller.dart';
import 'core/account/firebase_auth_gateway.dart';
import 'core/hadith/hadith_repository.dart';
import 'core/progress/progress_controller.dart';
import 'core/reminder/notification_gateway.dart';
import 'core/reminder/reminder_controller.dart';
import 'core/report/firestore_report_gateway.dart';
import 'core/storage/app_prefs.dart';
import 'core/sync/cloud_profile.dart';
import 'core/sync/cloud_store.dart';
import 'core/sync/firestore_cloud_store.dart';
import 'theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hanya potret (PRD bagian 6) dan ikon status gelap di atas latar krem.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: BkColors.screen,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Semua dari ponsel: tanpa server, tanpa internet.
  final prefs = await AppPrefs.open();
  final hadith = await HadithRepository.load();
  final progress = ProgressController(prefs: prefs, hadith: hadith);

  // Akun itu pilihan: bila Firebase belum dikonfigurasi (tanpa google-services.json)
  // atau gagal dimulai, aplikasi tetap jalan penuh tanpa fitur akun.
  final firebaseReady = await _initFirebase();
  final account = AccountController(
    prefs: prefs,
    auth: FirebaseAuthGateway(ready: firebaseReady),
    store: firebaseReady ? FirestoreCloudStore() : _NoCloudStore(),
    progress: progress,
  );
  final reminder = ReminderController(
    prefs: prefs,
    gateway: LocalNotificationGateway(),
    progress: progress,
    account: account,
  );

  runApp(
    BangkitApp(
      progress: progress,
      reminder: reminder,
      account: account,
      reports: FirestoreReportGateway(ready: firebaseReady),
    ),
  );
}

Future<bool> _initFirebase() async {
  try {
    await Firebase.initializeApp();
    return true;
  } catch (e) {
    debugPrint('Firebase tidak aktif (jalan tanpa akun): $e');
    return false;
  }
}

/// Pengganti saat Firebase tidak aktif; tidak pernah dipanggil karena
/// `AuthGateway.isAvailable` false menonaktifkan semua jalur akun.
class _NoCloudStore implements CloudStore {
  @override
  Future<CloudProfile?> read(String uid) async => null;
  @override
  Future<void> write(String uid, CloudProfile profile) async {}
  @override
  Future<void> delete(String uid) async {}
  @override
  Future<void> waitForPendingWrites() async {}
}
