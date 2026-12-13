/// Preferensi notifikasi milik satu pengguna
/// (`perangkat notifikasi.png`). Sumber: `/api/notification-preferences`.
class NotificationPreference {
  const NotificationPreference({
    this.sensorAlert = true,
    this.deviceOffline = true,
    this.scheduleReminder = true,
    this.tips = false,
    this.quietHours = false,
    this.quietStart = '22:00',
    this.quietEnd = '06:00',
  });

  final bool sensorAlert;
  final bool deviceOffline;
  final bool scheduleReminder;
  final bool tips;
  final bool quietHours;
  final String quietStart;
  final String quietEnd;

  factory NotificationPreference.fromJson(Map<String, dynamic> json) =>
      NotificationPreference(
        sensorAlert: json['sensor_alert'] == true,
        deviceOffline: json['device_offline'] == true,
        scheduleReminder: json['schedule_reminder'] == true,
        tips: json['tips'] == true,
        quietHours: json['quiet_hours'] == true,
        quietStart: _jam(json['quiet_start'], '22:00'),
        quietEnd: _jam(json['quiet_end'], '06:00'),
      );

  /// Server menyimpan `H:i:s`; layar menampilkan `H:i`.
  static String _jam(dynamic value, String fallback) {
    final teks = value?.toString() ?? '';
    return teks.length >= 5 ? teks.substring(0, 5) : fallback;
  }

  Map<String, dynamic> toJson() => {
        'sensor_alert': sensorAlert,
        'device_offline': deviceOffline,
        'schedule_reminder': scheduleReminder,
        'tips': tips,
        'quiet_hours': quietHours,
        'quiet_start': quietStart,
        'quiet_end': quietEnd,
      };

  NotificationPreference copyWith({
    bool? sensorAlert,
    bool? deviceOffline,
    bool? scheduleReminder,
    bool? tips,
    bool? quietHours,
    String? quietStart,
    String? quietEnd,
  }) =>
      NotificationPreference(
        sensorAlert: sensorAlert ?? this.sensorAlert,
        deviceOffline: deviceOffline ?? this.deviceOffline,
        scheduleReminder: scheduleReminder ?? this.scheduleReminder,
        tips: tips ?? this.tips,
        quietHours: quietHours ?? this.quietHours,
        quietStart: quietStart ?? this.quietStart,
        quietEnd: quietEnd ?? this.quietEnd,
      );
}
