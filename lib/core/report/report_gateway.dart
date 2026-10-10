/// Jenis kesalahan pada hadist yang dilaporkan.
enum ReportType {
  arabic('Teks Arab'),
  translation('Terjemahan'),
  source('Sumber atau derajat'),
  other('Lainnya');

  const ReportType(this.label);
  final String label;
}

/// Laporan kesalahan hadist dari pengguna (anonim: tanpa identitas akun).
class ProblemReport {
  const ProblemReport({
    required this.hadithId,
    required this.hadithSource,
    required this.type,
    this.note = '',
  });

  final int hadithId;
  final String hadithSource;
  final ReportType type;
  final String note;
}

/// Laporan tidak bisa dikirim (mis. Firebase belum dikonfigurasi).
class ReportUnavailable implements Exception {
  const ReportUnavailable();
}

/// Batas ke penyimpanan laporan. Abstrak agar bisa diuji tanpa Firebase.
abstract class ReportGateway {
  bool get isAvailable;

  /// Kirim laporan. Saat offline antrean lokal mengirimnya nanti; jangan menunggu
  /// hasilnya dari UI.
  void submit(ProblemReport report);
}
