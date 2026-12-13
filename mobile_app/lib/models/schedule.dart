class Schedule {
  final int id;
  final int deviceId;
  final String name;
  final String cronExpression;

  /// Durasi aktuator (menit). Null bila jadwal lama belum punya durasi.
  final int? durationMinutes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Schedule({
    required this.id,
    required this.deviceId,
    required this.name,
    required this.cronExpression,
    this.durationMinutes,
    required this.isActive,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'] as int,
      deviceId: json['device_id'] as int,
      name: json['name'] as String,
      cronExpression: json['cron_expression'] as String,
      durationMinutes: json['duration_minutes'] as int?,
      isActive: json['is_active'] as bool,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'device_id': deviceId,
      'name': name,
      'cron_expression': cronExpression,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }
}