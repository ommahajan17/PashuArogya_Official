import '../../Model/animals/animal.dart';
import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendAnimalRepository {
  BackendAnimalRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<List<Animal>> list({int page = 0, int size = 100}) async {
    final response = await _client.request<Map<String, Object?>>(
      method: 'GET',
      path: 'animals',
      queryParameters: {'page': '$page', 'size': '$size'},
      decode: _object,
    );
    final content = response['content'];
    if (content is! List) {
      throw const BackendApiException(
        code: 'INVALID_RESPONSE',
        message: 'The service returned an unexpected animal list.',
      );
    }

    return content
        .map((item) => Animal.fromBackendResponse(_object(item)))
        .toList(growable: false);
  }

  Future<Animal> create(Animal animal) async {
    final response = await _client.request<Map<String, Object?>>(
      method: 'POST',
      path: 'animals',
      body: {
        'name': animal.name,
        'species': animal.species,
        'breed': animal.breed,
        'sex': animal.gender,
        'dateOfBirth': animal.dateOfBirth?.toIso8601String().split('T').first,
        'approximateAge': animal.age,
        'color': animal.color,
        'weight': animal.weightKg,
      },
      decode: _object,
    );
    return Animal.fromBackendResponse(response);
  }

  Future<Animal> update(Animal animal) async {
    final backendId = animal.backendId;
    if (backendId == null || backendId.trim().isEmpty) {
      throw const BackendApiException(
        code: 'ANIMAL_ID_REQUIRED',
        message: 'This animal has not been loaded from the service.',
      );
    }

    final response = await _client.request<Map<String, Object?>>(
      method: 'PATCH',
      path: 'animals/$backendId',
      body: {
        'name': animal.name,
        'breed': animal.breed,
        'sex': animal.gender,
        'dateOfBirth': animal.dateOfBirth?.toIso8601String().split('T').first,
        'approximateAge': animal.age,
        'color': animal.color,
        'weight': animal.weightKg,
      },
      decode: _object,
    );
    return Animal.fromBackendResponse(response);
  }

  Future<void> addIdentifier({
    required Animal animal,
    required String type,
    required String value,
    bool primary = false,
  }) async {
    final backendId = animal.backendId;
    if (backendId == null || backendId.trim().isEmpty) {
      throw const BackendApiException(
        code: 'ANIMAL_ID_REQUIRED',
        message: 'This animal has not been loaded from the service.',
      );
    }

    await _client.request<Object?>(
      method: 'POST',
      path: 'animals/$backendId/identifiers',
      body: {'type': type, 'value': value, 'primary': primary},
      decode: (data) => data,
    );
  }

  Future<Map<String, Object?>> requestTransferByMobile({
    required Animal animal,
    required String targetMobile,
    String? reason,
  }) async {
    final backendId = animal.backendId;
    if (backendId == null || backendId.trim().isEmpty) {
      throw const BackendApiException(
        code: 'ANIMAL_ID_REQUIRED',
        message: 'This animal has not been loaded from the service.',
      );
    }

    return _client.request<Map<String, Object?>>(
      method: 'POST',
      path: 'animals/$backendId/transfer-requests',
      body: {'targetMobile': targetMobile, 'reason': reason},
      decode: _object,
    );
  }

  Future<List<Map<String, Object?>>> listTransfers({
    required String direction,
  }) async {
    final response = await _client.request<Object?>(
      method: 'GET',
      path: 'animal-transfers',
      queryParameters: {'direction': direction},
      decode: (data) => data,
    );
    if (response is! List) {
      throw const BackendApiException(
        code: 'INVALID_RESPONSE',
        message: 'The service returned an unexpected transfer list.',
      );
    }
    return response.map((item) {
      if (item is! Map) {
        throw const BackendApiException(
          code: 'INVALID_RESPONSE',
          message: 'The service returned an unexpected transfer record.',
        );
      }
      return Map<String, Object?>.from(item);
    }).toList(growable: false);
  }

  Future<Map<String, Object?>> respondToTransfer({
    required String transferId,
    required bool accept,
    String? reason,
  }) => _transferAction(
    method: 'POST',
    path: 'animal-transfers/$transferId/response',
    body: {'accept': accept, 'reason': reason},
  );

  Future<Map<String, Object?>> completeTransfer(String transferId) =>
      _transferAction(
        method: 'POST',
        path: 'animal-transfers/$transferId/complete',
      );

  Future<Map<String, Object?>> cancelTransfer(
    String transferId, {
    String? reason,
  }) => _transferAction(
    method: 'POST',
    path: 'animal-transfers/$transferId/cancel',
    body: {'accept': false, 'reason': reason},
  );

  Future<Map<String, Object?>> _transferAction({
    required String method,
    required String path,
    Object? body,
  }) => _client.request<Map<String, Object?>>(
    method: method,
    path: path,
    body: body,
    decode: _object,
  );

  static Map<String, Object?> _object(Object? value) {
    if (value is Map) return Map<String, Object?>.from(value);
    throw const FormatException('Expected an object response.');
  }
}
