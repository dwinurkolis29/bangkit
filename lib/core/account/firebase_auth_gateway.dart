import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_gateway.dart';

/// Implementasi nyata: `google_sign_in` (pemilih akun bawaan Android) → Firebase Auth.
class FirebaseAuthGateway implements AuthGateway {
  FirebaseAuthGateway({
    required this.ready,
    FirebaseAuth? auth,
    GoogleSignIn? google,
  }) : _authOverride = auth,
       _googleOverride = google;

  /// Hasil `Firebase.initializeApp()` di `main`.
  final bool ready;
  final FirebaseAuth? _authOverride;
  final GoogleSignIn? _googleOverride;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  GoogleSignIn get _google => _googleOverride ?? GoogleSignIn.instance;

  bool _googleInitialized = false;

  @override
  bool get isAvailable => ready;

  @override
  AuthUser? get currentUser => ready ? _map(_auth.currentUser) : null;

  static AuthUser? _map(User? u) =>
      u == null
          ? null
          : AuthUser(
            uid: u.uid,
            displayName: u.displayName ?? '',
            email: u.email ?? '',
          );

  Future<void> _ensureGoogle() async {
    if (_googleInitialized) return;
    await _google.initialize();
    _googleInitialized = true;
  }

  Future<AuthCredential> _googleCredential() async {
    if (!ready) throw const AuthFailed('Firebase belum dikonfigurasi');
    try {
      await _ensureGoogle();
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const AuthFailed('Token Google kosong');
      return GoogleAuthProvider.credential(idToken: idToken);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthCancelled();
      }
      debugPrint('Google Sign-In gagal: ${e.code} ${e.description}');
      throw AuthFailed(
        'google:${e.code.name}',
        network: e.code == GoogleSignInExceptionCode.interrupted,
      );
    }
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    final credential = await _googleCredential();
    try {
      final result = await _auth.signInWithCredential(credential);
      return _map(result.user)!;
    } on FirebaseAuthException catch (e) {
      throw AuthFailed(
        'firebase:${e.code}',
        network: e.code == 'network-request-failed',
      );
    }
  }

  @override
  Future<void> reauthenticate() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthFailed('Belum masuk');
    final credential = await _googleCredential();
    try {
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw AuthFailed(
        'firebase:${e.code}',
        network: e.code == 'network-request-failed',
      );
    }
  }

  @override
  Future<void> signOut() async {
    if (!ready) return;
    try {
      await _ensureGoogle();
      await _google.signOut();
    } catch (e) {
      debugPrint('Google signOut: $e');
    }
    await _auth.signOut();
  }

  @override
  Future<void> deleteAuthUser() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw AuthFailed(
        'firebase:${e.code}',
        network: e.code == 'network-request-failed',
      );
    }
    try {
      await _ensureGoogle();
      await _google.signOut();
    } catch (_) {}
  }
}
