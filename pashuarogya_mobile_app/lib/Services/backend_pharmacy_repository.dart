import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendPharmacyRepository {
  BackendPharmacyRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<List<Map<String, Object?>>> listMedicines({
    String? search,
    int page = 0,
    int size = 50,
  }) => _requestList(
    path: 'medicines',
    requiresAuthentication: false,
    queryParameters: {
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      'page': '$page',
      'size': '$size',
    },
  );

  Future<List<Map<String, Object?>>> findNearbyPharmacies({
    String? medicine,
    required double latitude,
    required double longitude,
    int radiusMeters = 25000,
    int limit = 20,
  }) => _requestList(
    path: 'pharmacies/nearby',
    requiresAuthentication: false,
    queryParameters: {
      if (medicine != null && medicine.trim().isNotEmpty)
        'medicine': medicine.trim(),
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'radiusMeters': '$radiusMeters',
      'limit': '$limit',
    },
  );

  Future<List<Map<String, Object?>>> listRequests() =>
      _requestList(path: 'pharmacy-requests');

  Future<Map<String, Object?>> createRequest({
    required String pharmacyId,
    required String prescriptionId,
    String? notes,
  }) => _client.request<Map<String, Object?>>(
    method: 'POST',
    path: 'pharmacy-requests',
    body: {
      'pharmacyId': pharmacyId,
      'prescriptionId': prescriptionId,
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    },
    decode: (data) {
      if (data is Map) return Map<String, Object?>.from(data);
      throw const FormatException('Expected a pharmacy request object.');
    },
  );

  Future<List<Map<String, Object?>>> _requestList({
    required String path,
    Map<String, String> queryParameters = const {},
    bool requiresAuthentication = true,
  }) => _client.request<List<Map<String, Object?>>>(
    method: 'GET',
    path: path,
    queryParameters: queryParameters,
    requiresAuthentication: requiresAuthentication,
    decode: (data) {
      if (data is! List) {
        throw const FormatException('Expected a list response.');
      }
      return data
          .whereType<Map>()
          .map((row) => Map<String, Object?>.from(row))
          .toList(growable: false);
    },
  );
}
