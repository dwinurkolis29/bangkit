/// Pengguna yang sedang masuk. Hanya yang diperlukan layar: nama dan email Google
/// untuk ditampilkan; yang disimpan ke cloud hanya [uid] sebagai kunci dokumen.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.displayName,
    required this.email,
  });

  final String uid;
  final String displayName;
  final String email;

  /// Inisial untuk lingkaran avatar: "Fulan Ahmad" → "FA".
  String get initials {
    final parts =
        displayName
            .trim()
            .split(RegExp(r'\s+'))
            .where((p) => p.isNotEmpty)
            .toList();
    if (parts.isEmpty) return email.isEmpty ? '?' : email[0].toUpperCase();
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

/// Pengguna membatalkan pemilihan akun: bukan kesalahan, tidak perlu pesan.
class AuthCancelled implements Exception {
  const AuthCancelled();
}

/// Masuk atau operasi akun gagal (internet mati, konfigurasi, dll.).
class AuthFailed implements Exception {
  const AuthFailed(this.reason, {this.network = false});
  final String reason;

  /// Penyebabnya jaringan (offline/waktu habis). Layar memakai pesan "Tidak ada
  /// koneksi internet"; selain itu "Terjadi kesalahan di pihak kami".
  final bool network;

  @override
  String toString() => 'AuthFailed: $reason';
}

/// Batas ke penyedia login (Firebase Auth + Google). Abstrak agar bisa diuji.
abstract class AuthGateway {
  /// Firebase sudah dikonfigurasi dan siap. False bila `google-services.json`
  /// belum dipasang: aplikasi tetap jalan penuh tanpa akun.
  bool get isAvailable;

  AuthUser? get currentUser;

  /// Pilih akun Google lalu masuk. Melempar [AuthCancelled] atau [AuthFailed].
  Future<AuthUser> signInWithGoogle();

  /// Konfirmasi ulang dengan Google sebelum aksi berbahaya (hapus akun).
  Future<void> reauthenticate();

  Future<void> signOut();

  /// Hapus akun Firebase Auth (data Firestore dihapus lebih dulu oleh pemanggil).
  Future<void> deleteAuthUser();
}
