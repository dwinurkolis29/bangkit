import 'dart:async';

import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../progress/progress_controller.dart';
import '../storage/app_prefs.dart';
import '../sync/cloud_profile.dart';
import '../sync/cloud_store.dart';
import 'auth_gateway.dart';

/// Hasil masuk: akun lama (data sudah digabung) atau akun baru (isi nama panggilan).
enum SignInOutcome { existing, newAccount }

/// Akun opsional (login boleh dilewati) dan sinkronisasi ke cloud.
///
/// Prinsip offline-first: tampilan selalu membaca dari ponsel (`ProgressController`,
/// `AppPrefs`). Cloud hanya salinan: ditulis saat data berubah, dibaca saat masuk
/// dan saat aplikasi dibuka kembali.
class AccountController extends ChangeNotifier {
  AccountController({
    required AppPrefs prefs,
    required AuthGateway auth,
    required CloudStore store,
    required ProgressController progress,
    Duration unsyncedAfter = const Duration(seconds: 3),
  }) : _prefs = prefs,
       _auth = auth,
       _store = store,
       _progress = progress,
       _unsyncedAfter = unsyncedAfter {
    _user = auth.currentUser;
    _nickname = _user == null ? null : prefs.nickname;
    _skipped = prefs.authSkipped;
    _lastPushed = _signature();
    _progress.addListener(onSettingsChanged);
  }

  final AppPrefs _prefs;
  final AuthGateway _auth;
  final CloudStore _store;
  final ProgressController _progress;
  final Duration _unsyncedAfter;

  AuthUser? _user;
  String? _nickname;
  late bool _skipped;
  bool _busy = false;
  bool _showRestored = false;
  String _lastPushed = '';

  // Penulisan yang belum dikonfirmasi server. Bila lebih dari [_unsyncedAfter]
  // berarti kemungkinan offline: UI menampilkan "belum terkirim".
  int _inFlight = 0;
  bool _stalled = false;
  Timer? _stallTimer;

  static const _pendingWritesWait = Duration(seconds: 3);
  static const _deleteWait = Duration(seconds: 12);
  static const maxNicknameLength = AppConfig.maxNicknameLength;

  /// Firebase siap dipakai. False → aplikasi jalan tanpa fitur akun.
  bool get available => _auth.isAvailable;
  AuthUser? get user => _user;
  bool get isSignedIn => _user != null;
  String? get nickname => _nickname;
  bool get isBusy => _busy;

  /// Pembukaan pertama: tampilkan layar Masuk (bisa dilewati).
  bool get needsAuth => available && !isSignedIn && !_skipped;

  /// Sudah masuk tetapi belum mengisi nama panggilan (mis. aplikasi ditutup di tengah).
  bool get needsProfile =>
      isSignedIn && (_nickname == null || _nickname!.isEmpty);

  /// Banner "dipulihkan" di Beranda setelah masuk ke akun lama.
  bool get showRestored => _showRestored;

  /// Jumlah perubahan yang belum terkirim ke cloud (0 bila tersinkron).
  int get unsyncedChanges => _stalled ? _inFlight : 0;
  bool get hasUnsynced => unsyncedChanges > 0;

  /// Usulan nama panggilan dari nama Google: kata pertama, dipotong ke batas.
  String get suggestedNickname {
    final name = _user?.displayName.trim() ?? '';
    return name.isEmpty ? '' : _fit(name.split(RegExp(r'\s+')).first);
  }

  // ---- Masuk -------------------------------------------------------------

  /// Pilih akun Google lalu masuk. Melempar [AuthCancelled] atau [AuthFailed].
  Future<SignInOutcome> signInWithGoogle() async {
    _setBusy(true);
    try {
      final user = await _auth.signInWithGoogle();
      CloudProfile? remote;
      try {
        remote = await _store.read(user.uid);
      } catch (e) {
        // Jangan biarkan setengah masuk: tanpa data cloud tidak aman menimpa.
        debugPrint('Masuk dibatalkan: gagal membaca data akun: $e');
        await _auth.signOut();
        throw AuthFailed('store:$e', network: e is NetworkUnavailable);
      }
      _user = user;
      _skipped = false;
      _prefs.authSkipped = false;
      if (remote == null) {
        _nickname = null;
        _prefs.nickname = null;
        notifyListeners();
        return SignInOutcome.newAccount;
      }
      _nickname = remote.nickname.isEmpty ? suggestedNickname : remote.nickname;
      _prefs.nickname = _nickname;
      _progress.applyRemote(remote.progress);
      _applyRemoteReminder(remote);
      _showRestored = _progress.streak > 0;
      _lastPushed = '';
      _push();
      notifyListeners();
      return SignInOutcome.existing;
    } finally {
      _setBusy(false);
    }
  }

  /// Langkah akhir akun baru: simpan nama panggilan dan kemajuan awal ke cloud.
  void completeProfile(String nickname) => updateNickname(nickname);

  /// Simpan nama panggilan (akun baru atau ubah dari Pengaturan).
  void updateNickname(String nickname) {
    final nick = nickname.trim();
    _nickname = nick.isEmpty ? suggestedNickname : _fit(nick);
    _prefs.nickname = _nickname;
    _lastPushed = '';
    _push();
    notifyListeners();
  }

  void dismissRestored() {
    if (!_showRestored) return;
    _showRestored = false;
    notifyListeners();
  }

  /// "Lewati": pakai tanpa akun. Bisa masuk nanti dari Pengaturan.
  void skip() {
    _skipped = true;
    _prefs.authSkipped = true;
    notifyListeners();
  }

  // ---- Keluar dan hapus --------------------------------------------------

  /// Keluar: data ponsel dikosongkan (salinan ada di akun) agar tidak tercampur
  /// bila akun lain masuk di ponsel yang sama. Bila sudah jelas offline, tidak
  /// menunggu penulisan yang tertunda.
  Future<void> signOut() async {
    _setBusy(true);
    try {
      if (!hasUnsynced) {
        try {
          await _store.waitForPendingWrites().timeout(_pendingWritesWait);
        } catch (_) {
          // Offline: perubahan terakhir mungkin belum terkirim. Dibiarkan.
        }
      }
      await _auth.signOut();
      _clearLocal();
    } finally {
      _setBusy(false);
    }
  }

  /// Hapus akun dan seluruh data cloud (syarat Google Play). Melempar [AuthFailed]
  /// atau [AuthCancelled] bila konfirmasi Google dibatalkan.
  Future<void> deleteAccount() async {
    final user = _user;
    if (user == null) return;
    _setBusy(true);
    try {
      await _auth.reauthenticate();
      try {
        await _store.delete(user.uid).timeout(_deleteWait);
      } on TimeoutException {
        throw const AuthFailed('store:timeout', network: true);
      }
      await _auth.deleteAuthUser();
      _clearLocal();
    } finally {
      _setBusy(false);
    }
  }

  // ---- Sinkronisasi ------------------------------------------------------

  /// Dipanggil saat aplikasi dibuka kembali: ambil dari cloud, gabungkan, lalu
  /// kirim bila ponsel lebih baru.
  Future<void> sync() async {
    final user = _user;
    if (user == null || needsProfile) return;
    try {
      final remote = await _store.read(user.uid);
      if (remote != null) _progress.applyRemote(remote.progress);
      _push();
    } catch (e) {
      debugPrint('Sinkronisasi ditunda (offline?): $e');
    }
  }

  /// Dipanggil saat data ponsel berubah (kemajuan baca, nama, pengaturan pengingat).
  void onSettingsChanged() {
    if (_user == null || needsProfile) return;
    if (_signature() != _lastPushed) _push();
  }

  String _signature() {
    final p = _progress.progress;
    return '${p.streak}|${p.best}|${p.lastSuccess}|$_nickname|'
        '${_prefs.reminderOn}|${_prefs.reminderHour}|${_prefs.reminderMinute}';
  }

  /// Tulis ke cloud tanpa menunggu: Firestore mengantre saat offline.
  void _push() {
    final user = _user;
    final nick = _nickname;
    if (user == null || nick == null) return;
    _lastPushed = _signature();
    final profile = CloudProfile.from(
      nickname: nick,
      progress: _progress.progress,
      reminderOn: _prefs.reminderOn,
      reminderHour: _prefs.reminderHour,
      reminderMinute: _prefs.reminderMinute,
    );
    _inFlight++;
    _armStallTimer();
    unawaited(
      _store
          .write(user.uid, profile)
          .then<void>((_) => _writeDone())
          .catchError((Object e) {
            debugPrint('Gagal menyimpan ke akun: $e');
            _writeDone();
          }),
    );
  }

  void _armStallTimer() {
    if (_stallTimer?.isActive ?? false) return;
    _stallTimer = Timer(_unsyncedAfter, () {
      if (_inFlight > 0 && !_stalled) {
        _stalled = true;
        notifyListeners();
      }
    });
  }

  void _writeDone() {
    if (_inFlight > 0) _inFlight--;
    if (_inFlight == 0) {
      _stallTimer?.cancel();
      if (_stalled) {
        _stalled = false;
        notifyListeners();
      }
    } else if (_stalled) {
      notifyListeners();
    }
  }

  /// Pengaturan pengingat dari akun menggantikan milik ponsel saat masuk.
  void _applyRemoteReminder(CloudProfile remote) {
    if (!remote.hasReminder) return;
    _prefs.reminderOn = remote.reminderOn!;
    _prefs.writeReminderTime(remote.reminderHour!, remote.reminderMinute!);
  }

  void _clearLocal() {
    _user = null;
    _nickname = null;
    _skipped = false;
    _showRestored = false;
    _prefs
      ..nickname = null
      ..authSkipped = false;
    _progress.resetLocal();
    _lastPushed = _signature();
    notifyListeners();
  }

  String _fit(String s) =>
      String.fromCharCodes(s.runes.take(maxNicknameLength));

  void _setBusy(bool v) {
    if (_busy == v) return;
    _busy = v;
    notifyListeners();
  }

  @override
  void dispose() {
    _stallTimer?.cancel();
    _progress.removeListener(onSettingsChanged);
    super.dispose();
  }
}
