/// Ambang batas satu sensor pada satu perangkat (`pengaturan sensor.png`).
///
/// `min`/`max` null berarti belum diatur — bukan nol. Server menyimpan decimal
/// sebagai angka, tetapi tetap di-parse lenient supaya aman kalau berubah.
class SensorThreshold {
  const SensorThreshold({required this.sensor, this.min, this.max});

  final String sensor; // ph | tds | temp
  final double? min;
  final double? max;

  factory SensorThreshold.fromJson(Map<String, dynamic> json) => SensorThreshold(
        sensor: json['sensor'] as String,
        min: _num(json['min_value']),
        max: _num(json['max_value']),
      );

  static double? _num(dynamic value) =>
      value == null ? null : double.tryParse(value.toString());

  Map<String, dynamic> toJson() => {'sensor': sensor, 'min': min, 'max': max};

  bool get isConfigured => min != null && max != null;

  /// Status terhadap ambang batas; null bila ambang belum diatur.
  bool? contains(double value) =>
      isConfigured ? (value >= min! && value <= max!) : null;
}
