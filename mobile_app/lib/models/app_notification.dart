class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    this.createdAt,
    this.deviceId,
    this.alertKey,
  });

  final int id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime? createdAt;

  /// Perangkat terkait (dipakai detail peringatan untuk membaca sensor).
  final int? deviceId;

  /// Kunci peringatan sensor dari server, mis. "ph.high" / "tds.low".
  final String? alertKey;

  String get typeLabel {
    switch (type) {
      case 'error':
        return 'Peringatan';
      case 'warning':
        return 'Perhatian';
      default:
        return 'Informasi';
    }
  }

  bool get isAlert => type == 'error' || type == 'warning';

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      type: json['type'] as String? ?? 'info',
      isRead: json['read'] == true,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      deviceId: json['device_id'] == null
          ? null
          : int.tryParse(json['device_id'].toString()),
      alertKey: json['alert_key'] as String?,
    );
  }
}
