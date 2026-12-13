/// Baca/tulis cron 5 kolom (menit jam tanggal bulan hari) untuk jadwal
/// aktuator. Hanya bentuk yang dipakai layar `tambah jadwal.png`:
/// menit & jam tetap, hari berupa daftar/rentang atau `*`.
class CronSchedule {
  const CronSchedule({
    required this.minute,
    required this.hour,
    required this.days,
  });

  /// Urutan tampilan chip di desain: Senin … Minggu.
  static const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  /// cron: 0=Minggu … 6=Sabtu.
  static const cronOfChip = [1, 2, 3, 4, 5, 6, 0];

  final int minute;
  final int hour;
  final Set<int> days; // kosong = setiap hari

  String get timeLabel =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  String get daysLabel {
    if (days.isEmpty || days.length == 7) return 'Setiap hari';
    final chips = <String>[];
    for (var i = 0; i < dayNames.length; i++) {
      if (days.contains(cronOfChip[i])) chips.add(dayNames[i]);
    }
    return chips.join(', ');
  }

  String toCron() {
    final String dow;
    if (days.isEmpty || days.length == 7) {
      dow = '*';
    } else {
      dow = (days.toList()..sort()).join(',');
    }
    return '$minute $hour * * $dow';
  }

  static CronSchedule? parse(String raw) {
    final parts = raw.trim().split(RegExp(r'\s+'));
    if (parts.length < 5) return null;
    final minute = int.tryParse(parts[0]);
    final hour = int.tryParse(parts[1]);
    if (minute == null || hour == null) return null;

    final days = <int>{};
    final dowField = parts[4];
    if (dowField != '*') {
      for (final chunk in dowField.split(',')) {
        if (chunk.contains('-')) {
          final bounds = chunk.split('-');
          final a = int.tryParse(bounds[0]);
          final b = int.tryParse(bounds[1]);
          if (a == null || b == null) continue;
          for (var d = a; d <= b; d++) {
            days.add(d % 7);
          }
        } else {
          final d = int.tryParse(chunk);
          if (d != null) days.add(d % 7);
        }
      }
    }
    return CronSchedule(minute: minute, hour: hour, days: days);
  }
}
