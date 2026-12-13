import '../models/care_log.dart';
import '../models/harvest.dart';
import '../models/plant.dart';
import 'api_client.dart';
import 'token_store.dart';

/// Klien tanaman & panen. Tidak pernah mengarang hasil: tanpa data server,
/// daftar kosong atau [ApiException] diteruskan apa adanya.
class PlantService {
  PlantService({ApiClient? api, TokenStore? tokenStore})
      : _api = api ?? ApiClient(),
        _store = tokenStore ?? SecureTokenStore();

  final ApiClient _api;
  final TokenStore _store;

  Future<List<Plant>> list({
    String? status,
    String? stage,
    int? deviceId,
  }) async {
    final body = await _api.get('/plants', token: await _store.read(), query: {
      if (status != null) 'status': status,
      if (stage != null) 'stage': stage,
      if (deviceId != null) 'device_id': '$deviceId',
    });
    if (body == null) return [];
    final rows = body is Map ? (body['data'] as List? ?? const []) : body;
    return (rows as List)
        .map((row) => Plant.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<Plant> get(int id) async {
    final body = await _api.get('/plants/$id', token: await _store.read());
    if (body == null) throw ApiException('Server tidak mengembalikan tanaman');
    final map = body is Map && body['data'] is Map ? body['data'] : body;
    return Plant.fromJson(map as Map<String, dynamic>);
  }

  Future<Plant> create({
    required String name,
    required String variety,
    required DateTime plantedAt,
    required int slotCount,
    required String rack,
    int? harvestDays,
    int? deviceId,
    String? notes,
  }) async {
    final body = await _api.post('/plants', token: await _store.read(), body: {
      'name': name,
      'variety': variety,
      'planted_at': plantedAt.toIso8601String().split('T').first,
      'slot_count': slotCount,
      'rack_position': rack,
      if (harvestDays != null) 'harvest_days': harvestDays,
      if (deviceId != null) 'device_id': deviceId,
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    });
    if (body == null) throw ApiException('Server tidak mengembalikan tanaman');
    final map = body is Map && body['data'] is Map ? body['data'] : body;
    return Plant.fromJson(map as Map<String, dynamic>);
  }

  Future<Plant> markHarvested(
    int plantId, {
    double? weightKg,
    String? note,
    DateTime? harvestedAt,
  }) async {
    final body = await _api.post('/plants/$plantId/harvest',
        token: await _store.read(),
        body: {
          if (weightKg != null) 'weight_kg': weightKg,
          if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
          if (harvestedAt != null)
            'harvested_at': harvestedAt.toIso8601String(),
        });
    if (body == null) throw ApiException('Server tidak mengembalikan tanaman');
    final map = body is Map && body['data'] is Map ? body['data'] : body;
    return Plant.fromJson(map as Map<String, dynamic>);
  }

  Future<List<Harvest>> history({
    required DateTime from,
    required DateTime to,
  }) async {
    final body = await _api.get('/harvests', token: await _store.read(), query: {
      'from': from.toIso8601String().split('T').first,
      'to': to.toIso8601String().split('T').first,
    });
    if (body == null) return [];
    final rows = body is Map ? (body['data'] as List? ?? const []) : body;
    return (rows as List)
        .map((row) => Harvest.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<List<CareLog>> careLogs(int plantId) async {
    final body = await _api.get('/plants/$plantId/care-logs',
        token: await _store.read());
    if (body == null) return [];
    return (body as List)
        .map((row) => CareLog.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<CareLog> addCareLog(
    int plantId, {
    required String kind,
    String? note,
    DateTime? loggedAt,
  }) async {
    final body = await _api.post('/plants/$plantId/care-logs',
        token: await _store.read(),
        body: {
          'kind': kind,
          if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
          if (loggedAt != null) 'logged_at': loggedAt.toIso8601String(),
        });
    if (body == null) throw ApiException('Server tidak mengembalikan catatan');
    return CareLog.fromJson(body as Map<String, dynamic>);
  }
}
