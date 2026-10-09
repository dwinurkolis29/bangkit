/// Format tanggal dan jam Bahasa Indonesia tanpa paket tambahan.
abstract final class DateLabels {
  static const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// "Jum · 09 Okt 2026"
  static String today(DateTime d) =>
      '${_days[d.weekday - 1]} · ${_two(d.day)} ${_months[d.month - 1]} ${d.year}';

  /// "07:00"
  static String time(int hour, int minute) => '${_two(hour)}:${_two(minute)}';

  static String _two(int n) => n.toString().padLeft(2, '0');
}
