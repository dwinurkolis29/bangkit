/// Konfigurasi tetap aplikasi.
abstract final class AppConfig {
  static const appName = 'Bangkit';
  static const version = '1.0';

  /// Jumlah hadist yang harus ditampilkan agar satu hari dianggap berhasil.
  static const dailyTarget = 3;

  /// Jam pengingat bawaan (PRD F-04).
  static const defaultReminderHour = 7;
  static const defaultReminderMinute = 0;

  /// Berapa hari ke depan pengingat dijadwalkan sekaligus.
  static const reminderHorizonDays = 7;

  /// TODO(PRD bagian 11): alamat email "Laporkan kesalahan hadist" belum ditetapkan.
  /// Ganti sebelum rilis.
  static const reportEmail = 'laporan@contoh.com';
}
