import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendLivestockRepository {
  BackendLivestockRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<Map<String, Object?>> getProduction(String animalId) {
    return _requestMap(
      method: 'GET',
      path: 'animals/$animalId/production-records',
    );
  }

  Future<Map<String, Object?>> saveMilk({
    required String animalId,
    required String recordDate,
    required double? morningQuantity,
    required double? eveningQuantity,
    required double? fatPercentage,
    required double? snfPercentage,
  }) {
    return _requestMap(
      method: 'PUT',
      path: 'animals/$animalId/milk-records',
      body: {
        'recordDate': recordDate,
        'morningQuantity': morningQuantity,
        'eveningQuantity': eveningQuantity,
        'fatPercentage': fatPercentage,
        'snfPercentage': snfPercentage,
      },
    );
  }

  Future<Map<String, Object?>> saveNutrition({
    required String animalId,
    required String feedType,
    required double quantity,
    String? frequency,
    required String recordDate,
    String? notes,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'animals/$animalId/nutrition-records',
      body: {
        'feedType': feedType,
        'quantity': quantity,
        'frequency': frequency,
        'recordDate': recordDate,
        'notes': notes,
      },
    );
  }

  Future<List<Map<String, Object?>>> listManureListings({
    String? search,
    int page = 0,
    int size = 50,
  }) {
    return _client.request<List<Map<String, Object?>>>(
      method: 'GET',
      path: 'manure-listings',
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        'page': '$page',
        'size': '$size',
      },
      decode: (data) {
        if (data is! List) {
          throw const FormatException('Expected manure listings list.');
        }
        return data
            .whereType<Map>()
            .map((row) => Map<String, Object?>.from(row))
            .toList(growable: false);
      },
    );
  }

  Future<Map<String, Object?>> createManureListing({
    required String title,
    String? description,
    required double quantity,
    required String unit,
    double? price,
    double? latitude,
    double? longitude,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'manure-listings',
      body: {
        'title': title,
        'description': description,
        'quantity': quantity,
        'unit': unit,
        'price': price,
        'latitude': latitude,
        'longitude': longitude,
      },
    );
  }

  Future<Map<String, Object?>> updateManureListingStatus({
    required String listingId,
    required String status,
  }) {
    return _requestMap(
      method: 'PATCH',
      path: 'manure-listings/$listingId/status',
      body: {'status': status},
    );
  }

  Future<Map<String, Object?>?> getLatestDietPrescription(String animalId) {
    return _client.request<Map<String, Object?>?>(
      method: 'GET',
      path: 'animals/$animalId/diet-prescriptions/latest',
      decode: (data) {
        if (data == null) return null;
        if (data is Map) return Map<String, Object?>.from(data);
        throw const FormatException(
          'Expected a diet prescription object or null.',
        );
      },
    );
  }

  Future<Map<String, Object?>> saveDietPrescription({
    required String animalId,
    required String prescribedDate,
    required double greenFodderKg,
    required double dryFodderKg,
    required double concentrateKg,
    required int mineralMixtureGm,
    required String? supplements,
    required String? clinicalNotes,
  }) {
    return _requestMap(
      method: 'PUT',
      path: 'animals/$animalId/diet-prescriptions',
      body: {
        'prescribedDate': prescribedDate,
        'greenFodderKg': greenFodderKg,
        'dryFodderKg': dryFodderKg,
        'concentrateKg': concentrateKg,
        'mineralMixtureGm': mineralMixtureGm,
        'supplements': supplements,
        'clinicalNotes': clinicalNotes,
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
