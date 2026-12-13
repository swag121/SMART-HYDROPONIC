import '../models/plant.dart';
import 'api_client.dart';
import 'token_store.dart';

/// Klien tanaman. Endpoint `/plants` **belum ada** di backend (lihat
/// `docs/API_CONTRACT_PLANTS.md`), jadi setiap panggilan di sini akan berakhir
/// dengan [ApiException] 404 sampai migrasi disetujui. Service tidak pernah
/// mengarang hasil: tidak ada daftar cadangan dan tidak ada tanaman contoh.
class PlantService {
  PlantService({ApiClient? api, TokenStore? tokenStore})
      : _api = api ?? ApiClient(),
        _store = tokenStore ?? SecureTokenStore();

  final ApiClient _api;
  final TokenStore _store;

  Future<List<Plant>> list() async {
    final body = await _api.get('/plants', token: await _store.read());
    if (body == null) return [];
    return (body as List)
        .map((row) => Plant.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<Plant> create({
    required String name,
    required String variety,
    required DateTime plantedAt,
    required int slotCount,
    required String rack,
    int? harvestDays,
  }) async {
    final body = await _api.post('/plants', token: await _store.read(), body: {
      'name': name,
      'variety': variety,
      'planted_at': plantedAt.toIso8601String().split('T').first,
      'slot_count': slotCount,
      'rack_position': rack,
      if (harvestDays != null) 'harvest_days': harvestDays,
    });
    if (body == null) throw ApiException('Server tidak mengembalikan tanaman');
    return Plant.fromJson(body as Map<String, dynamic>);
  }

  Future<void> markHarvested(int plantId) async {
    await _api.post('/plants/$plantId/harvest',
        token: await _store.read(), body: const {});
  }
}
