import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendAiRepository {
  BackendAiRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<Map<String, Object?>> submit({
    required String caseId,
    required String analysisType,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'health-cases/$caseId/ai-analyses',
      body: {'analysisType': analysisType},
    );
  }

  Future<Map<String, Object?>> getJob(String jobId) {
    return _requestMap(method: 'GET', path: 'ai-jobs/$jobId');
  }

  Future<List<Map<String, Object?>>> getReports(String caseId) {
    return _client.request<List<Map<String, Object?>>>(
      method: 'GET',
      path: 'health-cases/$caseId/ai-reports',
      decode: (data) {
        if (data is! List) {
          throw const FormatException('Expected AI report list.');
        }
        return data
            .whereType<Map>()
            .map((row) => Map<String, Object?>.from(row))
            .toList();
      },
    );
  }

  Future<Map<String, Object?>> _requestMap({
    required String method,
    required String path,
    Object? body,
  }) {
    return _client.request<Map<String, Object?>>(
      method: method,
      path: path,
      body: body,
      decode: (data) {
        if (data is Map) return Map<String, Object?>.from(data);
        throw const FormatException('Expected an object response.');
      },
    );
  }
}
