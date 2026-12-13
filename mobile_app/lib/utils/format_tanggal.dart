/// Format tanggal Indonesia: `6 November 2026`, `4 Jan 2027`.
class TanggalId {
  TanggalId._();

  static const _bulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const _bulanPendek = [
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

  static String panjang(DateTime d) =>
      '${d.day} ${_bulan[d.month - 1]} ${d.year}';

  static String pendek(DateTime d) =>
      '${d.day} ${_bulanPendek[d.month - 1]} ${d.year}';

  static String jam(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';
}
