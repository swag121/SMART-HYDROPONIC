import 'package:intl/intl.dart';

/// Waktu relatif untuk daftar notifikasi, memakai waktu lokal perangkat.
String relativeTime(DateTime? time) {
  if (time == null) return '-';

  final local = time.toLocal();
  final diff = DateTime.now().difference(local);

  if (diff.isNegative || diff.inMinutes < 1) return 'Baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  if (diff.inDays < 7) return '${diff.inDays} hari lalu';

  return DateFormat('dd MMM yyyy').format(local);
}
