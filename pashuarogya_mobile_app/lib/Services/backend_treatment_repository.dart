import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendTreatmentRepository {
  BackendTreatmentRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<Map<String, Object?>> getPreventiveRecords(String animalId) {
    return _requestMap(
      method: 'GET',
      path: 'animals/$animalId/preventive-records',
    );
  }

  Future<List<Map<String, Object?>>> getCaseTreatments(String caseId) {
    return _client.request<List<Map<String, Object?>>>(
      method: 'GET',
      path: 'health-cases/$caseId/treatments',
      decode: (data) {
        if (data is! List) {
          throw const FormatException('Expected treatment list.');
        }
        return data
            .whereType<Map>()
            .map((row) => Map<String, Object?>.from(row))
            .toList();
      },
    );
  }

  Future<Map<String, Object?>> createTreatment({
    required String caseId,
    String? diagnosis,
    required String treatmentPlan,
    String? startDate,
    String? expectedEndDate,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'health-cases/$caseId/treatments',
      body: {
        'diagnosis': diagnosis,
        'treatmentPlan': treatmentPlan,
        'startDate': startDate,
        'expectedEndDate': expectedEndDate,
      },
    );
  }

  Future<Map<String, Object?>> updateTreatment({
    required String treatmentId,
    required String status,
    String? outcome,
    String? notes,
  }) {
    return _requestMap(
      method: 'PATCH',
      path: 'treatments/$treatmentId',
      body: {'status': status, 'outcome': outcome, 'notes': notes},
    );
  }

  Future<Map<String, Object?>> createFollowUp({
    required String caseId,
    required String scheduledAt,
    String? type,
    String? notes,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'health-cases/$caseId/follow-ups',
      body: {'scheduledAt': scheduledAt, 'type': type, 'notes': notes},
    );
  }

  Future<Map<String, Object?>> updateFollowUp({
    required String followUpId,
    required String status,
    String? notes,
    String? outcome,
  }) {
    return _requestMap(
      method: 'PATCH',
      path: 'follow-ups/$followUpId',
      body: {'status': status, 'notes': notes, 'outcome': outcome},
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
