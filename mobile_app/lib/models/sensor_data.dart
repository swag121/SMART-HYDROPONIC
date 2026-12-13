class SensorData {
  final double? ph;
  final double? tds;
  final double? waterTemp;
  final double? airTemp;
  final double? humidity;
  final DateTime? recordedAt;

  SensorData({
    this.ph,
    this.tds,
    this.waterTemp,
    this.airTemp,
    this.humidity,
    this.recordedAt,
  });

  /// Laravel casts decimal columns to strings ("6.42"), so parse leniently.
  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      ph: _toDouble(json['ph_value']),
      tds: _toDouble(json['tds_value']),
      waterTemp: _toDouble(json['temperature']),
      airTemp: _toDouble(json['air_temp']),
      humidity: _toDouble(json['humidity']),
      recordedAt: DateTime.tryParse(json['recorded_at']?.toString() ?? ''),
    );
  }

  static double? _toDouble(dynamic value) =>
      value == null ? null : double.tryParse(value.toString());

  bool get isEmpty =>
      ph == null &&
      tds == null &&
      waterTemp == null &&
      airTemp == null &&
      humidity == null;
}
