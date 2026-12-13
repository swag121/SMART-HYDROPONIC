/// Satu catatan panen dari `GET /harvests`.
class Harvest {
  const Harvest({
    required this.id,
    required this.plantId,
    required this.plantName,
    required this.harvestedAt,
    this.weightKg,
    this.note,
    this.plantedAt,
    this.durationDays,
  });

  final int id;
  final int plantId;
  final String plantName;
  final DateTime harvestedAt;

  /// Null berarti berat belum ditimbang; jangan diisi angka contoh.
  final double? weightKg;
  final String? note;
  final DateTime? plantedAt;
  final int? durationDays;

  factory Harvest.fromJson(Map<String, dynamic> json) => Harvest(
        id: int.tryParse('${json['id']}') ?? 0,
        plantId: int.tryParse('${json['plant_id']}') ?? 0,
        plantName: json['plant_name']?.toString() ?? '',
        harvestedAt: DateTime.tryParse(
                json['harvested_at']?.toString() ?? '') ??
            DateTime.now(),
        weightKg: json['weight_kg'] == null
            ? null
            : double.tryParse('${json['weight_kg']}'),
        note: json['note']?.toString(),
        plantedAt:
            DateTime.tryParse(json['planted_at']?.toString() ?? ''),
        durationDays: json['duration_days'] == null
            ? null
            : int.tryParse('${json['duration_days']}'),
      );
}
