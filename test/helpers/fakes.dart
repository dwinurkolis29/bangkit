import 'dart:async';

import 'package:bangkit/core/account/auth_gateway.dart';
import 'package:bangkit/core/hadith/hadith.dart';
import 'package:bangkit/core/hadith/hadith_repository.dart';
import 'package:bangkit/core/reminder/notification_gateway.dart';
import 'package:bangkit/core/report/report_gateway.dart';
import 'package:bangkit/core/reminder/reminder_planner.dart';
import 'package:bangkit/core/storage/app_prefs.dart';
import 'package:bangkit/core/sync/cloud_profile.dart';
import 'package:bangkit/core/sync/cloud_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gateway palsu: mencatat jadwal terakhir dan meniru izin ponsel.
class FakeGateway implements NotificationGateway {
  FakeGateway({this.granted = true});

  bool granted;
  int permissionRequests = 0;
  int settingsOpened = 0;
  List<ReminderSlot> slots = const [];

  @override
  Future<bool> isGranted() async => granted;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return granted;
  }

  @override
  Future<void> openSystemSettings() async => settingsOpened++;

  @override
  Future<void> replaceAll(List<ReminderSlot> slots) async => this.slots = slots;
}

HadithRepository fakeHadith([int n = 5]) => HadithRepository([
  for (var i = 1; i <= n; i++)
    Hadith(
      id: i,
      arabic: 'نص $i',
      translation: 'Terjemahan $i',
      source: 'HR. Bukhari no. $i',
      grade: 'Shahih',
    ),
]);

Future<AppPrefs> memoryPrefs([Map<String, Object> initial = const {}]) async {
  SharedPreferences.setMockInitialValues(initial);
  return AppPrefs.open();
}

const fulan = AuthUser(
  uid: 'u1',
  displayName: 'Fulan Ahmad',
  email: 'fulan.ahmad@gmail.com',
);

/// Auth palsu: tanpa Firebase dan tanpa pemilih akun.
class FakeAuth implements AuthGateway {
  FakeAuth({this.available = true, this.user, this.next = fulan});

  bool available;
  AuthUser? user;

  /// Akun yang dipilih pada panggilan masuk berikutnya.
  AuthUser next;

  /// Dilempar pada panggilan berikutnya (AuthCancelled / AuthFailed), lalu dikosongkan.
  Object? failWith;

  /// Bila diisi, masuk menunggu sampai completer ini selesai (uji keadaan memuat).
  Completer<void>? gate;

  /// Sama untuk konfirmasi ulang sebelum hapus akun (uji keadaan "Menghapus…").
  Completer<void>? reauthGate;

  int signIns = 0;
  int signOuts = 0;
  int reauths = 0;
  int deletes = 0;

  @override
  bool get isAvailable => available;

  @override
  AuthUser? get currentUser => user;

  void _maybeFail() {
    final e = failWith;
    if (e != null) {
      failWith = null;
      throw e;
    }
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    signIns++;
    await gate?.future;
    _maybeFail();
    return user = next;
  }

  @override
  Future<void> reauthenticate() async {
    reauths++;
    await reauthGate?.future;
    _maybeFail();
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    user = null;
  }

  @override
  Future<void> deleteAuthUser() async {
    deletes++;
    user = null;
  }
}

/// Cloud palsu di memori.
class FakeCloud implements CloudStore {
  final Map<String, CloudProfile> data = {};
  final List<CloudProfile> writes = [];
  bool failRead = false;

  /// Bila true, pembacaan gagal karena offline ([NetworkUnavailable]), bukan izin.
  bool readOffline = false;

  /// Bila diisi, penulisan menunggu sampai selesai (meniru offline: antrean belum terkirim).
  Completer<void>? writeGate;

  @override
  Future<CloudProfile?> read(String uid) async {
    if (readOffline) throw const NetworkUnavailable('offline');
    if (failRead) throw Exception('permission-denied');
    return data[uid];
  }

  @override
  Future<void> write(String uid, CloudProfile profile) async {
    writes.add(profile);
    data[uid] = profile;
    await writeGate?.future;
  }

  @override
  Future<void> delete(String uid) async => data.remove(uid);

  @override
  Future<void> waitForPendingWrites() async {}
}

/// Laporan palsu: mencatat yang dikirim.
class FakeReports implements ReportGateway {
  FakeReports({this.available = true});

  bool available;
  final List<ProblemReport> sent = [];

  @override
  bool get isAvailable => available;

  @override
  void submit(ProblemReport report) {
    if (!available) throw const ReportUnavailable();
    sent.add(report);
  }
}
