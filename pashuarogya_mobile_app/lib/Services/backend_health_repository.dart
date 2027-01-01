import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendHealthRepository {
  BackendHealthRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<Map<String, Object?>> createCase({
    required String animalId,
    required String chiefComplaint,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'health-cases',
      body: {'animalId': animalId, 'chiefComplaint': chiefComplaint},
    );
  }

  Future<Map<String, Object?>> getHealthPassport(String animalId) {
    return _requestMap(
      method: 'GET',
      path: 'animals/$animalId/health-passport',
    );
  }

  Future<Map<String, Object?>> transitionCase({
    required String caseId,
    required String command,
    String? reason,
  }) {
    return _requestMap(
      method: 'PATCH',
      path: 'health-cases/$caseId/transition',
      body: {'command': command, 'reason': reason},
    );
  }

  Future<void> addSymptom({
    required String caseId,
    required String label,
  }) async {
    final code = label
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    if (code.length < 2 || code.length > 80 || label.trim().length > 160) {
      throw const BackendApiException(
        code: 'INVALID_SYMPTOM',
        message: 'A selected symptom cannot be submitted. Please review it.',
      );
    }

    await _client.request<Object?>(
      method: 'POST',
      path: 'health-cases/$caseId/symptoms',
      body: {'code': code, 'label': label, 'severity': 'UNSPECIFIED'},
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
