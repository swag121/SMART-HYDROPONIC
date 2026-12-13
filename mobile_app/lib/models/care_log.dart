/// Satu catatan perawatan tanaman (`/plants/{id}/care-logs`).
class CareLog {
  const CareLog({
    required this.id,
    required this.kind,
    required this.loggedAt,
    this.note,
  });

  final int id;

  /// nutrisi | penggantian_air | pengecekan | panen
  final String kind;
  final DateTime loggedAt;
  final String? note;

  static const labels = {
    'nutrisi': 'Pemupukan nutrisi',
    'penggantian_air': 'Ganti air',
    'pengecekan': 'Pengecekan',
    'panen': 'Panen',
  };

  String get label => labels[kind] ?? kind;

  factory CareLog.fromJson(Map<String, dynamic> json) => CareLog(
        id: int.tryParse('${json['id']}') ?? 0,
        kind: json['kind']?.toString() ?? '',
        loggedAt:
            DateTime.tryParse(json['logged_at']?.toString() ?? '') ??
                DateTime.now(),
        note: json['note']?.toString(),
      );
}
