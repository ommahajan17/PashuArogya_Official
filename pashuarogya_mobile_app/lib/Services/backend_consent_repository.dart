import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendConsentRepository {
  BackendConsentRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<Map<String, Object?>> grant({
    required String granteeId,
    String? animalId,
    String? caseId,
    required String purpose,
    int? expiresInDays,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'consents',
      body: {
        'granteeId': granteeId,
        'animalId': animalId,
        'caseId': caseId,
        'purpose': purpose,
        'expiresInDays': expiresInDays,
      },
    );
  }

  Future<List<Map<String, Object?>>> mine() {
    return _client.request<List<Map<String, Object?>>>(
      method: 'GET',
      path: 'consents/me',
      decode: (data) {
        if (data is! List) {
          throw const FormatException('Expected consent list.');
        }
        return data
            .whereType<Map>()
            .map((row) => Map<String, Object?>.from(row))
            .toList();
      },
    );
  }

  Future<void> revoke(String consentId) async {
    await _client.request<Object?>(
      method: 'DELETE',
      path: 'consents/$consentId',
      decode: (data) => data,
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
