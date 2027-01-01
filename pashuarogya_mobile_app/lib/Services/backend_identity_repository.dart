import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendIdentityRepository {
  BackendIdentityRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<Map<String, Object?>> register({
    required String requestedRole,
    String? fullName,
    String? language,
    String? mobile,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'identity/register',
      body: {
        'requestedRole': requestedRole.toUpperCase(),
        'fullName': ?fullName,
        'language': ?language,
        'mobile': ?mobile,
      },
    );
  }

  Future<Map<String, Object?>> getCurrentUser() =>
      _requestMap(method: 'GET', path: 'identity/me');

  Future<void> deactivateCurrentUser() async {
    await _client.request<Object?>(
      method: 'DELETE',
      path: 'identity/me',
      decode: (data) => data,
    );
  }

  Future<Map<String, Object?>?> getCurrentProfile() async {
    try {
      return await _requestMap(method: 'GET', path: 'profiles/me');
    } on BackendApiException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<Map<String, Object?>> saveFarmerProfile({
    String? fullName,
    String? village,
    String? district,
    String? state,
    String? address,
    String? farmName,
    num? farmSize,
    double? latitude,
    double? longitude,
  }) {
    return _requestMap(
      method: 'PUT',
      path: 'profiles/farmer',
      body: {
        'fullName': fullName,
        'village': village,
        'district': district,
        'state': state,
        'address': address,
        'farmName': farmName,
        'farmSize': farmSize,
        'latitude': latitude,
        'longitude': longitude,
      },
    );
  }

  Future<Map<String, Object?>> saveVeterinarianProfile({
    required String qualification,
    required String registrationNumber,
    String? specialization,
    int? experienceYears,
    String? serviceArea,
    String? consultationMode,
    double? latitude,
    double? longitude,
  }) {
    return _requestMap(
      method: 'PUT',
      path: 'profiles/veterinarian',
      body: {
        'qualification': qualification,
        'registrationNumber': registrationNumber,
        'specialization': specialization,
        'experienceYears': experienceYears,
        'serviceArea': serviceArea,
        'consultationMode': consultationMode,
        'latitude': latitude,
        'longitude': longitude,
      },
    );
  }

  Future<Map<String, Object?>> saveGoshalaProfile({
    required String name,
    String? contactPerson,
    String? phone,
    String? village,
    String? district,
    String? address,
    int? capacity,
    double? latitude,
    double? longitude,
  }) {
    return _requestMap(
      method: 'PUT',
      path: 'profiles/goshala',
      body: {
        'name': name,
        'contactPerson': contactPerson,
        'phone': phone,
        'village': village,
        'district': district,
        'address': address,
        'capacity': capacity,
        'latitude': latitude,
        'longitude': longitude,
      },
    );
  }

  Future<Map<String, Object?>> savePharmacyProfile({
    required String name,
    String? ownerName,
    String? phone,
    String? email,
    String? address,
    required String licenseNumber,
    String? openingTime,
    String? closingTime,
    required bool emergencyAvailable,
    double? latitude,
    double? longitude,
  }) {
    return _requestMap(
      method: 'PUT',
      path: 'profiles/pharmacy',
      body: {
        'name': name,
        'ownerName': ownerName,
        'phone': phone,
        'email': email,
        'address': address,
        'licenseNumber': licenseNumber,
        'openingTime': openingTime,
        'closingTime': closingTime,
        'emergencyAvailable': emergencyAvailable,
        'latitude': latitude,
        'longitude': longitude,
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
        if (data is! Map) {
          throw const FormatException('Expected an object response.');
        }
        return Map<String, Object?>.from(data);
      },
    );
  }
}
