import 'dart:async';

import 'package:flutter/foundation.dart';

import '../progress/progress_controller.dart';
import '../storage/app_prefs.dart';
import '../sync/cloud_profile.dart';
import '../sync/cloud_store.dart';
import 'auth_gateway.dart';

/// Hasil masuk: akun lama (data sudah digabung) atau akun baru (isi nama panggilan).
enum SignInOutcome { existing, newAccount }

/// Akun opsional (login boleh dilewati) dan sinkronisasi hari berturut-turut.
///
/// Prinsip offline-first: tampilan selalu membaca dari ponsel (`ProgressController`).
/// Cloud hanya salinan: ditulis saat data berubah, dibaca saat masuk dan saat
/// aplikasi dibuka kembali.
class AccountController extends ChangeNotifier {
  AccountController({
    required AppPrefs prefs,
    required AuthGateway auth,
    required CloudStore store,
    required ProgressController progress,
  }) : _prefs = prefs,
       _auth = auth,
       _store = store,
       _progress = progress {
    _user = auth.currentUser;
    _nickname = _user == null ? null : prefs.nickname;
    _skipped = prefs.authSkipped;
    _lastPushed = _signature();
    _progress.addListener(_onProgressChanged);
  }

  final AppPrefs _prefs;
  final AuthGateway _auth;
  final CloudStore _store;
  final ProgressController _progress;

  AuthUser? _user;
  String? _nickname;
  late bool _skipped;
  bool _busy = false;
  String _lastPushed = '';

  static const _pendingWritesWait = Duration(seconds: 3);
  static const _deleteWait = Duration(seconds: 12);
  static const maxNicknameLength = 24;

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

  /// Usulan nama panggilan dari nama Google: kata pertama.
  String get suggestedNickname {
    final name = _user?.displayName.trim() ?? '';
    return name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;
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
        throw AuthFailed('store:$e');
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
      _lastPushed = '';
      _push();
      notifyListeners();
      return SignInOutcome.existing;
    } finally {
      _setBusy(false);
    }
  }

  /// Langkah akhir akun baru: simpan nama panggilan dan kemajuan awal ke cloud.
  void completeProfile(String nickname) {
    final nick = nickname.trim();
    _nickname =
        nick.isEmpty
            ? suggestedNickname
            : String.fromCharCodes(nick.runes.take(maxNicknameLength));
    _prefs.nickname = _nickname;
    _lastPushed = '';
    _push();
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
  /// bila akun lain masuk di ponsel yang sama.
  Future<void> signOut() async {
    _setBusy(true);
    try {
      try {
        await _store.waitForPendingWrites().timeout(_pendingWritesWait);
      } catch (_) {
        // Offline: perubahan terakhir mungkin belum terkirim. Dibiarkan.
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
        throw const AuthFailed('store:timeout');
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

  void _onProgressChanged() {
    if (_user == null || needsProfile) return;
    if (_signature() != _lastPushed) _push();
  }

  String _signature() {
    final p = _progress.progress;
    return '${p.streak}|${p.best}|${p.lastSuccess}|$_nickname';
  }

  /// Tulis ke cloud tanpa menunggu: Firestore mengantre saat offline.
  void _push() {
    final user = _user;
    final nick = _nickname;
    if (user == null || nick == null) return;
    _lastPushed = _signature();
    unawaited(
      _store
          .write(
            user.uid,
            CloudProfile.from(nickname: nick, progress: _progress.progress),
          )
          .catchError((Object e) => debugPrint('Gagal menyimpan ke akun: $e')),
    );
  }

  void _clearLocal() {
    _user = null;
    _nickname = null;
    _skipped = false;
    _prefs
      ..nickname = null
      ..authSkipped = false;
    _progress.resetLocal();
    _lastPushed = _signature();
    notifyListeners();
  }

  void _setBusy(bool v) {
    if (_busy == v) return;
    _busy = v;
    notifyListeners();
  }

  @override
  void dispose() {
    _progress.removeListener(_onProgressChanged);
    super.dispose();
  }
}
