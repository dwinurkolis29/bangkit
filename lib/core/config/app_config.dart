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

  /// Panjang maksimum nama panggilan (desain: 20).
  static const maxNicknameLength = 20;

  /// Panjang maksimum keterangan laporan kesalahan hadist.
  static const maxReportNoteLength = 500;

  /// Tanggal terakhir ringkasan kebijakan privasi diperbarui (tampil di sheet).
  static const privacyUpdated = '10 Okt 2026';

  /// TODO(PRD bagian 11): URL kebijakan privasi lengkap belum ada. Ini placeholder;
  /// ganti dengan URL asli sebelum rilis.
  static const privacyPolicyUrl = 'https://example.com/kebijakan-privasi';
}
