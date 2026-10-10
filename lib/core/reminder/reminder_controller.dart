import 'package:flutter/foundation.dart';

import '../account/account_controller.dart';
import '../progress/progress_controller.dart';
import '../storage/app_prefs.dart';
import '../utils/clock.dart';
import 'notification_gateway.dart';
import 'reminder_planner.dart';

/// Pengaturan pengingat harian dan izin notifikasi (F-04).
class ReminderController extends ChangeNotifier {
  ReminderController({
    required AppPrefs prefs,
    required NotificationGateway gateway,
    required ProgressController progress,
    AccountController? account,
    Clock? clock,
  }) : _prefs = prefs,
       _gateway = gateway,
       _progress = progress,
       _account = account,
       _clock = clock ?? DateTime.now {
    _on = prefs.reminderOn;
    _hour = prefs.reminderHour;
    _minute = prefs.reminderMinute;
    _asked = prefs.permissionAsked;
    _lastSignature = _signature();
    _progress.addListener(_onProgressChanged);
    _account?.addListener(_onAccountChanged);
  }

  final AppPrefs _prefs;
  final NotificationGateway _gateway;
  final ProgressController _progress;
  final AccountController? _account;
  final Clock _clock;

  late bool _on;
  late int _hour;
  late int _minute;
  late bool _asked;
  bool _osDenied = false;
  late String _lastSignature;

  bool get isOn => _on;
  int get hour => _hour;
  int get minute => _minute;

  /// Kartu izin pertama sudah dijawab.
  bool get permissionAsked => _asked;

  /// Izin notifikasi ditolak di ponsel (PRD F-04): tampilkan peringatan.
  bool get isDenied => _osDenied;

  /// Mulai aplikasi atau kembali dibuka: cek izin lalu jadwalkan ulang.
  Future<void> start() async {
    await refreshPermission();
    await _reschedule();
  }

  Future<void> refreshPermission() async {
    final granted = await _gateway.isGranted();
    final denied = _asked && !granted;
    if (denied != _osDenied) {
      _osDenied = denied;
      notifyListeners();
    }
  }

  /// Jawaban kartu izin pertama: "Izinkan" atau "Nanti saja".
  Future<void> answerPermissionPrompt({required bool allow}) async {
    _asked = true;
    _prefs.permissionAsked = true;
    if (allow) {
      final granted = await _gateway.requestPermission();
      _osDenied = !granted;
      _setOn(granted);
    } else {
      _osDenied = !await _gateway.isGranted();
      _setOn(false);
    }
    notifyListeners();
    _account?.onSettingsChanged();
    await _reschedule();
  }

  Future<void> toggle() async {
    if (_on) {
      _setOn(false);
    } else {
      final granted =
          await _gateway.isGranted() || await _gateway.requestPermission();
      _osDenied = !granted;
      _setOn(granted);
    }
    notifyListeners();
    _account?.onSettingsChanged();
    await _reschedule();
  }

  Future<void> setTime(int hour, int minute) async {
    _hour = hour;
    _minute = minute;
    _prefs.writeReminderTime(hour, minute);
    notifyListeners();
    _account?.onSettingsChanged();
    await _reschedule();
  }

  Future<void> openSystemSettings() => _gateway.openSystemSettings();

  // Akun berubah: nama panggilan baru, atau pengaturan pengingat dari cloud saat masuk.
  void _onAccountChanged() {
    final changed =
        _prefs.reminderOn != _on ||
        _prefs.reminderHour != _hour ||
        _prefs.reminderMinute != _minute;
    if (changed) {
      _on = _prefs.reminderOn;
      _hour = _prefs.reminderHour;
      _minute = _prefs.reminderMinute;
      notifyListeners();
      _lastSignature = '';
    }
    _onProgressChanged();
  }

  // Hari selesai / ganti hari → jadwal berubah (hari ini tidak perlu pengingat).
  void _onProgressChanged() {
    final sig = _signature();
    if (sig == _lastSignature) return;
    _lastSignature = sig;
    _reschedule();
  }

  String _signature() {
    final p = _progress.progress;
    return '${p.streak}|${p.lastSuccess}|${p.isDone}|${p.day}|${_account?.nickname}';
  }

  void _setOn(bool value) {
    _on = value;
    _prefs.reminderOn = value;
  }

  Future<void> _reschedule() async {
    try {
      final slots =
          _on && !_osDenied
              ? ReminderPlanner.plan(
                progress: _progress.progress,
                now: _clock(),
                hour: _hour,
                minute: _minute,
                nickname: _account?.nickname,
              )
              : const <ReminderSlot>[];
      await _gateway.replaceAll(slots);
    } catch (e) {
      debugPrint('Gagal menjadwalkan pengingat: $e');
    }
  }

  @override
  void dispose() {
    _progress.removeListener(_onProgressChanged);
    _account?.removeListener(_onAccountChanged);
    super.dispose();
  }
}
