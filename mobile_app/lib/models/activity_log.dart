/// Satu baris tabel `device_status_logs` (GET /api/device-status-logs).
class ActivityLog {
  const ActivityLog({
    required this.id,
    required this.deviceId,
    required this.status,
    this.message,
    this.command,
    this.initiatedBy,
    this.loggedAt,
  });

  final int id;
  final int deviceId;
  final String status;
  final String? message;
  final String? command;
  final String? initiatedBy;
  final DateTime? loggedAt;

  factory ActivityLog.fromJson(Map<String, dynamic> json) => ActivityLog(
        id: json['id'] as int,
        deviceId: (json['device_id'] as num?)?.toInt() ?? 0,
        status: json['status']?.toString() ?? '',
        message: json['message']?.toString(),
        command: json['command']?.toString(),
        initiatedBy: json['initiated_by']?.toString(),
        loggedAt: DateTime.tryParse(json['logged_at']?.toString() ?? ''),
      );

  /// Status mentah server → label Indonesia. `pending` bukan keberhasilan:
  /// relay baru berubah setelah perangkat mengakui perintah (B12.2).
  String get statusLabel => switch (status) {
        '' => 'Status perangkat',
        'pending' => 'Menunggu perangkat',
        'command_sent' => 'Menunggu perangkat', // baris lama sebelum antrean B12.1
        'acknowledged' => 'Dikonfirmasi perangkat',
        'failed' => 'Gagal di perangkat',
        'expired' => 'Kedaluwarsa',
        _ => status,
      };

  /// Label pelaku pada kartu desain: "Pelaku: Admin Kebun" / "SmartHydro System".
  String get pelakuLabel => switch (initiatedBy) {
        'user' => 'Admin Kebun',
        'schedule' => 'SmartHydro System',
        'system' => 'SmartHydro System',
        null => 'Tidak dilaporkan',
        _ => initiatedBy!,
      };

  String get kategoriLabel => switch (initiatedBy) {
        'user' => 'Manual',
        'schedule' => 'Otomatis',
        'system' => 'Sistem',
        _ => 'Sistem',
      };
}
