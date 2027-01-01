import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendVeterinaryRepository {
  BackendVeterinaryRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<List<Map<String, Object?>>> getAssignments() {
    return _requestList(method: 'GET', path: 'veterinarians/me/assignments');
  }

  Future<List<Map<String, Object?>>> getConsultations() {
    return _requestList(method: 'GET', path: 'consultations/me');
  }

  Future<Map<String, Object?>> getCase(String caseId) {
    return _requestMap(method: 'GET', path: 'health-cases/$caseId');
  }

  Future<Map<String, Object?>> getAnimal(String animalId) {
    return _requestMap(method: 'GET', path: 'animals/$animalId');
  }

  Future<List<Map<String, Object?>>> getSymptoms(String caseId) {
    return _requestList(method: 'GET', path: 'health-cases/$caseId/symptoms');
  }

  Future<Map<String, Object?>> respondToAssignment({
    required String assignmentId,
    required bool accept,
    String? reason,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'veterinary/assignments/$assignmentId/response',
      body: {'accept': accept, 'reason': reason},
    );
  }

  Future<Map<String, Object?>> setAvailability(String status) {
    return _requestMap(
      method: 'PATCH',
      path: 'veterinarians/me/availability',
      body: {'status': status},
    );
  }

  Future<Map<String, Object?>> addAvailabilitySlot({
    required String startsAt,
    required String endsAt,
    required String mode,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'veterinarians/me/availability-slots',
      body: {'startsAt': startsAt, 'endsAt': endsAt, 'mode': mode},
    );
  }

  Future<List<Map<String, Object?>>> getMyAvailabilitySlots() {
    return _requestList(
      method: 'GET',
      path: 'veterinarians/me/availability-slots',
    );
  }

  Future<void> deleteAvailabilitySlot(String slotId) async {
    await _client.request<Object?>(
      method: 'DELETE',
      path: 'veterinarians/me/availability-slots/$slotId',
      decode: (data) => data,
    );
  }

  Future<List<Map<String, Object?>>> getVetAvailabilitySlots(String vetUserId) {
    return _requestList(
      method: 'GET',
      path: 'veterinarians/$vetUserId/availability-slots',
    );
  }

  Future<List<Map<String, Object?>>> getCaseDiagnoses(String caseId) {
    return _requestList(method: 'GET', path: 'health-cases/$caseId/diagnoses');
  }

  Future<List<Map<String, Object?>>> getCasePrescriptions(String caseId) {
    return _requestList(
      method: 'GET',
      path: 'health-cases/$caseId/prescriptions',
    );
  }

  Future<List<Map<String, Object?>>> getCaseFollowUps(String caseId) {
    return _requestList(method: 'GET', path: 'health-cases/$caseId/follow-ups');
  }

  Future<List<Map<String, Object?>>> findNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 15000,
    int limit = 20,
  }) {
    return _requestList(
      method: 'GET',
      path: 'veterinarians/nearby',
      queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'radiusMeters': radiusMeters.toString(),
        'limit': limit.toString(),
      },
    );
  }

  Future<Map<String, Object?>> requestConsultation({
    required String caseId,
    required String type,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'health-cases/$caseId/consultations',
      body: {'type': type},
    );
  }

  Future<Map<String, Object?>> transitionConsultation({
    required String consultationId,
    required String command,
    String? scheduledAt,
  }) {
    return _requestMap(
      method: 'PATCH',
      path: 'consultations/$consultationId/transition',
      body: {'command': command, 'scheduledAt': scheduledAt},
    );
  }

  Future<List<Map<String, Object?>>> getMessages(String consultationId) {
    return _requestList(
      method: 'GET',
      path: 'consultations/$consultationId/messages',
    );
  }

  Future<Map<String, Object?>> sendMessage({
    required String consultationId,
    required String content,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'consultations/$consultationId/messages',
      body: {'content': content},
    );
  }

  Future<Map<String, Object?>> diagnose({
    required String caseId,
    String? clinicalFindings,
    required String diagnosis,
    String? severity,
    String? recommendations,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'health-cases/$caseId/diagnoses',
      body: {
        'clinicalFindings': clinicalFindings,
        'diagnosis': diagnosis,
        'severity': severity,
        'recommendations': recommendations,
      },
    );
  }

  Future<Map<String, Object?>> prescribe({
    required String caseId,
    String? instructions,
    required List<Map<String, String>> items,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'health-cases/$caseId/prescriptions',
      body: {'instructions': instructions, 'items': items},
    );
  }

  Future<Map<String, Object?>> _requestMap({
    required String method,
    required String path,
    Object? body,
    Map<String, String> queryParameters = const {},
  }) {
    return _client.request<Map<String, Object?>>(
      method: method,
      path: path,
      body: body,
      queryParameters: queryParameters,
      decode: (data) {
        if (data is Map) return Map<String, Object?>.from(data);
        throw const FormatException('Expected an object response.');
      },
    );
  }

  Future<List<Map<String, Object?>>> _requestList({
    required String method,
    required String path,
    Map<String, String> queryParameters = const {},
  }) {
    return _client.request<List<Map<String, Object?>>>(
      method: method,
      path: path,
      queryParameters: queryParameters,
      decode: (data) {
        if (data is! List) {
          throw const FormatException('Expected a list response.');
        }
        return data
            .whereType<Map>()
            .map((row) => Map<String, Object?>.from(row))
            .toList();
      },
    );
  }
}
