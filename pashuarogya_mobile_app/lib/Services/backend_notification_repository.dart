import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendNotificationRepository {
  BackendNotificationRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<Map<String, Object?>> registerDevice({
    required String token,
    required String platform,
    String? deviceId,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'devices',
      body: {'token': token, 'platform': platform, 'deviceId': deviceId},
    );
  }

  Future<List<Map<String, Object?>>> list({int page = 0, int size = 20}) {
    return _client.request<List<Map<String, Object?>>>(
      method: 'GET',
      path: 'notifications',
      queryParameters: {'page': '$page', 'size': '$size'},
      decode: (data) {
        if (data is! List) {
          throw const FormatException('Expected notification list.');
        }
        return data
            .whereType<Map>()
            .map((row) => Map<String, Object?>.from(row))
            .toList();
      },
    );
  }

  Future<void> markRead(String notificationId) async {
    await _client.request<Object?>(
      method: 'PATCH',
      path: 'notifications/$notificationId/read',
      decode: (data) => data,
    );
  }

  Future<void> unregisterDevice(String deviceId) async {
    await _client.request<Object?>(
      method: 'DELETE',
      path: 'devices/$deviceId',
      decode: (data) => data,
    );
  }

  Future<Map<String, Object?>> getPreferences() {
    return _requestMap(method: 'GET', path: 'notifications/preferences');
  }

  Future<int> getUnreadCount() {
    return _client.request<int>(
      method: 'GET',
      path: 'notifications/unread-count',
      decode: (data) {
        if (data is Map && data['count'] is num) {
          return (data['count'] as num).toInt();
        }
        return 0;
      },
    );
  }

  Future<void> markAllRead() async {
    await _client.request<Object?>(
      method: 'POST',
      path: 'notifications/read-all',
      decode: (data) => data,
    );
  }

  Future<Map<String, Object?>> updatePreferences({
    required bool pushEnabled,
    required bool caseUpdates,
    required bool appointmentUpdates,
    required bool preventiveReminders,
    required bool communityAlerts,
    required bool marketing,
  }) {
    return _requestMap(
      method: 'PUT',
      path: 'notifications/preferences',
      body: {
        'pushEnabled': pushEnabled,
        'caseUpdates': caseUpdates,
        'appointmentUpdates': appointmentUpdates,
        'preventiveReminders': preventiveReminders,
        'communityAlerts': communityAlerts,
        'marketing': marketing,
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
