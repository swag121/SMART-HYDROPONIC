class Device {
  const Device({
    required this.id,
    required this.name,
    this.type,
    required this.status,
    this.lastSeen,
    this.ipAddress,
    this.port,
  });

  final int id;
  final String name;
  final String? type;
  final String status;
  final DateTime? lastSeen;
  final String? ipAddress;
  final int? port;

  bool get isOnline => status == 'online';

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: json['id'] as int,
      name: json['name'] as String? ?? '--',
      type: json['type'] as String?,
      status: json['status'] as String? ?? 'offline',
      lastSeen: DateTime.tryParse(json['last_seen']?.toString() ?? ''),
      ipAddress: json['ip_address'] as String?,
      port: json['port'] as int?,
    );
  }
}
