import 'cloud_profile.dart';

/// Cloud tidak terjangkau (offline atau waktu habis). Berbeda dari kesalahan izin
/// atau konfigurasi, supaya layar bisa menampilkan pesan yang tepat.
class NetworkUnavailable implements Exception {
  const NetworkUnavailable([this.detail]);
  final Object? detail;

  @override
  String toString() => 'NetworkUnavailable: $detail';
}

/// Batas ke penyimpanan cloud. Abstrak agar bisa diuji tanpa Firebase.
abstract class CloudStore {
  /// Profil milik [uid], atau null bila akun belum punya data (akun baru).
  Future<CloudProfile?> read(String uid);

  /// Simpan (gabungkan) profil. Saat offline, antrean lokal dikirim ketika
  /// koneksi kembali; jangan menunggu hasilnya dari UI.
  Future<void> write(String uid, CloudProfile profile);

  /// Hapus seluruh data [uid].
  Future<void> delete(String uid);

  /// Menunggu penulisan yang tertunda terkirim (dipakai sebelum Keluar).
  Future<void> waitForPendingWrites();
}
