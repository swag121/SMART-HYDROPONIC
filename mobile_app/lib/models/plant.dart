/// Satu tanaman di kebun pengguna.
///
/// Kontraknya disiapkan bersama `docs/API_CONTRACT_PLANTS.md`; tabel `plants`
/// belum ada di backend, jadi objek ini belum dapat dimuat dari server.
class Plant {
  const Plant({
    this.id,
    required this.name,
    this.variety = '',
    this.stage = 'Semai',
    required this.plantedAt,
    this.slotCount,
    this.rack = '',
    this.progressPercent = 0,
    this.notes,
    this.harvestDays,
    this.deviceId,
    this.harvestedAt,
  });

  final int? id;
  final String name;
  final String variety;

  /// 'Semai', 'Vegetatif', atau 'Panen'.
  final String stage;
  final DateTime plantedAt;
  final int? slotCount;
  final String rack;

  /// 0..100, dihitung dari umur tanaman terhadap estimasi panen.
  final int progressPercent;
  final String? notes;

  /// Estimasi total hari sampai panen untuk jenis ini.
  final int? harvestDays;
  final int? deviceId;
  final DateTime? harvestedAt;

  bool get isHarvested => harvestedAt != null;

  int get ageInDays {
    final days = DateTime.now().difference(plantedAt).inDays;
    return days < 0 ? 0 : days;
  }

  /// Sisa hari menuju panen, null bila estimasi tidak diketahui.
  int? get daysToHarvest {
    final total = harvestDays;
    if (total == null) return null;
    final left = total - ageInDays;
    return left < 0 ? 0 : left;
  }

  DateTime? get harvestDate {
    final total = harvestDays;
    if (total == null) return null;
    return DateTime(plantedAt.year, plantedAt.month, plantedAt.day)
        .add(Duration(days: total));
  }

  static String _label(Object? raw, String fallback) {
    final text = raw?.toString() ?? '';
    if (text.isEmpty) return fallback;
    return text[0].toUpperCase() + text.substring(1);
  }

  factory Plant.fromJson(Map<String, dynamic> json) {
    final planted = DateTime.tryParse(json['planted_at']?.toString() ?? '');
    return Plant(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      name: json['name']?.toString() ?? '',
      variety: json['variety']?.toString() ?? '',
      stage: _label(json['stage'], 'Semai'),
      plantedAt: planted ?? DateTime.now(),
      slotCount: json['slot_count'] == null
          ? null
          : int.tryParse('${json['slot_count']}'),
      rack: json['rack_position']?.toString() ?? '',
      progressPercent:
          int.tryParse('${json['progress_percent'] ?? 0}')?.clamp(0, 100) ?? 0,
      notes: json['notes']?.toString(),
      harvestDays: json['harvest_days'] == null
          ? null
          : int.tryParse('${json['harvest_days']}'),
      deviceId: json['device_id'] == null
          ? null
          : int.tryParse('${json['device_id']}'),
      harvestedAt: DateTime.tryParse(json['harvested_at']?.toString() ?? ''),
    );
  }
}
