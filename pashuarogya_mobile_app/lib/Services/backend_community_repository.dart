import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendCommunityRepository {
  BackendCommunityRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<List<Map<String, Object?>>> getPublishedAlerts() {
    return _client.request<List<Map<String, Object?>>>(
      method: 'GET',
      path: 'community/alerts',
      decode: (data) {
        if (data is! List) {
          throw const FormatException('Expected community alert list.');
        }
        return data
            .whereType<Map>()
            .map((row) => Map<String, Object?>.from(row))
            .toList();
      },
    );
  }
}
