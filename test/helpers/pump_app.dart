import 'package:bangkit/app.dart';
import 'package:bangkit/core/account/account_controller.dart';
import 'package:bangkit/core/progress/progress_controller.dart';
import 'package:bangkit/core/reminder/reminder_controller.dart';
import 'package:bangkit/core/account/auth_gateway.dart';
import 'package:bangkit/core/sync/cloud_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class AppHarness {
  AppHarness({
    required this.progress,
    required this.reminder,
    required this.gateway,
    required this.account,
    required this.auth,
    required this.cloud,
    required this.reports,
  });

  final ProgressController progress;
  final ReminderController reminder;
  final FakeGateway gateway;
  final AccountController account;
  final FakeAuth auth;
  final FakeCloud cloud;
  final FakeReports reports;
}

/// Menjalankan BangkitApp dengan penyimpanan di memori dan notifikasi palsu.
Future<AppHarness> pumpApp(
  WidgetTester tester, {
  Map<String, Object> saved = const {'permissionAsked': true},
  DateTime? now,
  bool granted = true,
  bool authAvailable = false,
  bool reportsAvailable = true,
  double logicalHeight = 720,
  AuthUser? signedIn,
  Map<String, CloudProfile> cloudData = const {},
}) async {
  tester.view.physicalSize = Size(1080, logicalHeight * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final clock = now ?? DateTime(2026, 10, 9, 8);
  final prefs = await memoryPrefs(saved);
  final gateway = FakeGateway(granted: granted);
  final auth = FakeAuth(available: authAvailable, user: signedIn);
  final cloud = FakeCloud()..data.addAll(cloudData);
  final reports = FakeReports(available: reportsAvailable);
  final progress = ProgressController(
    prefs: prefs,
    hadith: fakeHadith(),
    clock: () => clock,
  );
  final account = AccountController(
    prefs: prefs,
    auth: auth,
    store: cloud,
    progress: progress,
    unsyncedAfter: const Duration(milliseconds: 100),
  );
  final reminder = ReminderController(
    prefs: prefs,
    gateway: gateway,
    progress: progress,
    account: account,
    clock: () => clock,
  );
  await tester.pumpWidget(
    BangkitApp(
      progress: progress,
      reminder: reminder,
      account: account,
      reports: reports,
    ),
  );
  await tester.pump();
  return AppHarness(
    progress: progress,
    reminder: reminder,
    gateway: gateway,
    account: account,
    auth: auth,
    cloud: cloud,
    reports: reports,
  );
}

/// Menahan tombol besar sampai penuh (2 detik) lalu melepas.
Future<void> holdToOpen(WidgetTester tester, {String label = 'TAHAN'}) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.text(label).first),
  );
  await tester.pump(); // ticker baru mulai pada frame pertama
  await tester.pump(const Duration(milliseconds: 2100));
  await gesture.up();
  await tester.pumpAndSettle();
}
