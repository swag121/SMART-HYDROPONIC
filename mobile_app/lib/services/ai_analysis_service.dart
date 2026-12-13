import '../models/ai_analysis.dart';
import 'api_client.dart';
import 'token_store.dart';

class AiAnalysisService {
  AiAnalysisService({ApiClient? api, TokenStore? tokenStore})
      : _api = api ?? ApiClient(),
        _store = tokenStore ?? SecureTokenStore();

  final ApiClient _api;
  final TokenStore _store;

  Future<AiAnalysis> get({int? deviceId}) async {
    final body = await _api.get(
      '/ai-analysis',
      query: {if (deviceId != null) 'device_id': '$deviceId'},
      token: await _store.read(),
    );
    return AiAnalysis.fromJson(body as Map<String, dynamic>);
  }
}
