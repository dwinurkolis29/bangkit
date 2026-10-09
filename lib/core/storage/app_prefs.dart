import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../progress/progress.dart';

/// Pembungkus `shared_preferences`: satu-satunya tempat kunci penyimpanan.
/// Semua data hanya di ponsel (PRD bagian 6, Privasi).
class AppPrefs {
  const AppPrefs(this._prefs);

  final SharedPreferences _prefs;

  static Future<AppPrefs> open() async =>
      AppPrefs(await SharedPreferences.getInstance());

  static const _kStreak = 'streak';
  static const _kBest = 'best';
  static const _kLastSuccess = 'lastSuccess';
  static const _kDay = 'day';
  static const _kCount = 'count';
  static const _kReminderOn = 'reminderOn';
  static const _kReminderHour = 'reminderHour';
  static const _kReminderMinute = 'reminderMinute';
  static const _kPermissionAsked = 'permissionAsked';
  static const _kHintSeen = 'hintSeen';
  static const _kNickname = 'nickname';
  static const _kAuthSkipped = 'authSkipped';

  Progress readProgress() => Progress(
    streak: _prefs.getInt(_kStreak) ?? 0,
    best: _prefs.getInt(_kBest) ?? 0,
    lastSuccess: _date(_kLastSuccess),
    day: _date(_kDay),
    count: _prefs.getInt(_kCount) ?? 0,
  );

  void writeProgress(Progress p) {
    _prefs.setInt(_kStreak, p.streak);
    _prefs.setInt(_kBest, p.best);
    _prefs.setInt(_kCount, p.count);
    final last = p.lastSuccess;
    if (last != null) _prefs.setString(_kLastSuccess, _iso(last));
    if (p.day != null) _prefs.setString(_kDay, _iso(p.day!));
  }

  bool get reminderOn => _prefs.getBool(_kReminderOn) ?? true;
  set reminderOn(bool v) => _prefs.setBool(_kReminderOn, v);

  int get reminderHour =>
      _prefs.getInt(_kReminderHour) ?? AppConfig.defaultReminderHour;
  int get reminderMinute =>
      _prefs.getInt(_kReminderMinute) ?? AppConfig.defaultReminderMinute;

  void writeReminderTime(int hour, int minute) {
    _prefs.setInt(_kReminderHour, hour);
    _prefs.setInt(_kReminderMinute, minute);
  }

  bool get permissionAsked => _prefs.getBool(_kPermissionAsked) ?? false;
  set permissionAsked(bool v) => _prefs.setBool(_kPermissionAsked, v);

  /// Nama panggilan akun (null = belum masuk atau belum mengisi).
  String? get nickname => _prefs.getString(_kNickname);
  set nickname(String? v) =>
      v == null ? _prefs.remove(_kNickname) : _prefs.setString(_kNickname, v);

  /// Pengguna memilih "Lewati": pakai tanpa akun.
  bool get authSkipped => _prefs.getBool(_kAuthSkipped) ?? false;
  set authSkipped(bool v) => _prefs.setBool(_kAuthSkipped, v);

  void clearProgress() {
    for (final k in [_kStreak, _kBest, _kLastSuccess, _kDay, _kCount]) {
      _prefs.remove(k);
    }
  }

  bool get hintSeen => _prefs.getBool(_kHintSeen) ?? false;
  set hintSeen(bool v) => _prefs.setBool(_kHintSeen, v);

  DateTime? _date(String key) {
    final s = _prefs.getString(key);
    return s == null ? null : DateTime.tryParse(s);
  }

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
