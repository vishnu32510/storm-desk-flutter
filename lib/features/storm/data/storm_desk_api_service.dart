import 'package:code_store_core/code_store_core.dart';
import 'package:dio/dio.dart';

import '../../../core/config/app_constants.dart';
import '../models/storm_models.dart';

class StormDeskApiService {
  final HttpServices _http;

  StormDeskApiService(this._http);

  Future<StormHealth> getHealth() async {
    final data = await _http.getMethod('/api/health');
    if (data is Map<String, dynamic>) {
      return StormHealth.fromJson(data);
    }
    throw Exception('Failed to reach Storm Desk health endpoint ($data)');
  }

  /// Fetches available providers/models and filters Gemini to reliable tiers
  /// (`gemini-3.1-flash-lite`, `gemini-3.5-flash-lite`, `gemini-helium`),
  /// keeping Groq models intact.
  Future<ModelsCatalog> getModels() async {
    final data = await _http.getMethod('/api/models');
    if (data is! Map<String, dynamic>) {
      throw Exception('Failed to load model catalog ($data)');
    }

    final rawProviders = (data['providers'] as List?) ?? const [];
    final filteredProviders = <ProviderCatalogItem>[];

    for (final raw in rawProviders.whereType<Map<String, dynamic>>()) {
      final item = ProviderCatalogItem.fromJson(raw);
      if (item.id == 'gemini') {
        final reliable = item.models
            .where((m) => AppConstants.isAllowedGeminiModel(m.id))
            .toList();
        if (reliable.isNotEmpty) {
          final defModel = reliable.any((m) => m.id == item.defaultModel)
              ? item.defaultModel
              : reliable.first.id;
          filteredProviders.add(
            ProviderCatalogItem(
              id: item.id,
              label: item.label,
              defaultModel: defModel,
              models: reliable,
            ),
          );
        }
      } else if (item.id == 'groq' && item.models.isNotEmpty) {
        filteredProviders.add(item);
      }
    }

    final defaultProvider = (data['default_provider'] ?? 'gemini').toString();
    final matchedProvider = filteredProviders.firstWhere(
      (p) => p.id == defaultProvider,
      orElse: () => filteredProviders.first,
    );

    return ModelsCatalog(
      defaultProvider: matchedProvider.id,
      defaultModel: matchedProvider.defaultModel,
      providers: filteredProviders,
    );
  }

  Future<({List<StormReport> reports, MapStats mapStats})> getReports({
    int limit = 500,
  }) async {
    final data = await _http.getMethod('/api/reports?limit=$limit');
    if (data is! Map<String, dynamic>) {
      throw Exception('Failed to load storm reports ($data)');
    }
    final rawList = (data['reports'] as List?) ?? const [];
    return (
      reports: rawList
          .whereType<Map<String, dynamic>>()
          .map(StormReport.fromJson)
          .toList(),
      mapStats: MapStats.fromJson(data['map_stats'] as Map<String, dynamic>?),
    );
  }

  Future<StormReport> getReportById(String reportId) async {
    final data = await _http.getMethod('/api/reports/$reportId');
    if (data is Map<String, dynamic>) {
      return StormReport.fromJson(data);
    }
    throw Exception('Report $reportId not found ($data)');
  }

  Future<AskResponse> ask({
    required String question,
    required String engine,
    String? sessionId,
    String? provider,
    String? model,
  }) async {
    final payload = <String, dynamic>{
      'question': question,
      'engine': engine,
      if (engine == 'adk' && sessionId != null && sessionId.isNotEmpty)
        'session_id': sessionId,
      if (provider != null && provider.isNotEmpty) 'provider': provider,
      if (model != null && model.isNotEmpty) 'model': model,
    };

    final data = await _http.postMethod(
      '/api/ask',
      payload,
      options: Options(receiveTimeout: const Duration(seconds: 60)),
    );
    if (data is Map<String, dynamic>) {
      return AskResponse.fromJson(data);
    }
    throw Exception('Query failed ($data). Please retry.');
  }

  Future<void> clearSession(String sessionId) async {
    await _http.deleteMethod('/api/sessions/$sessionId');
  }
}
