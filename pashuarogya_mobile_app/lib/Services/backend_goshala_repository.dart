import 'dart:convert';

import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendGoshalaRepository {
  BackendGoshalaRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<List<Map<String, Object?>>> getGoshalas({String? search, int limit = 30}) {
    return _client.request<List<Map<String, Object?>>>(
      method: 'GET',
      path: 'goshalas',
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        'limit': '$limit',
      },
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

  Future<Map<String, Object?>> cancelIntake(String requestId) {
    return _requestMap(
      method: 'PATCH',
      path: 'goshala/intake-requests/$requestId/cancel',
    );
  }

  Future<Map<String, Object?>> requestIntake({
    required String animalId,
    required String goshalaProfileId,
    String? reason,
  }) {
    return _requestMap(
      method: 'POST',
      path: 'goshala/intake-requests',
      body: {
        'animalId': animalId,
        'goshalaProfileId': goshalaProfileId,
        'reason': reason,
      },
    );
  }

  Future<List<Map<String, Object?>>> getRequests() {
    return _client.request<List<Map<String, Object?>>>(
      method: 'GET',
      path: 'goshala/intake-requests',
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

  Future<Map<String, Object?>> respond({
    required String requestId,
    required bool accept,
    String? reason,
  }) {
    return _requestMap(
      method: 'PATCH',
      path: 'goshala/intake-requests/$requestId/response',
      body: {'accept': accept, 'reason': reason},
    );
  }

  Future<Map<String, Object?>> complete(String requestId) {
    return _requestMap(
      method: 'POST',
      path: 'goshala/intake-requests/$requestId/complete',
    );
  }

  Future<Map<String, Object?>> getCareLog({
    required String animalId,
    required DateTime date,
  }) async {
    final response = await _requestMap(
      method: 'GET',
      path: 'goshala/animals/$animalId/care-logs',
      queryParameters: {'date': _dateKey(date)},
    );
    final rawTasks = response['tasks'];
    final decodedTasks = rawTasks is String ? jsonDecode(rawTasks) : rawTasks;
    if (decodedTasks is! List) {
      throw const BackendApiException(
        code: 'INVALID_RESPONSE',
        message: 'The service returned an unexpected care log.',
      );
    }
    return {
      ...response,
      'tasks': decodedTasks
          .whereType<Map>()
          .map((task) => Map<String, Object?>.from(task))
          .toList(growable: false),
    };
  }

  Future<Map<String, Object?>> saveCareLog({
    required String animalId,
    required DateTime date,
    required int expectedVersion,
    required List<Map<String, Object?>> tasks,
  }) => _requestMap(
    method: 'PUT',
    path: 'goshala/animals/$animalId/care-logs',
    body: {
      'careDate': _dateKey(date),
      'expectedVersion': expectedVersion,
      'tasks': tasks,
    },
  );

  Future<Map<String, Object?>> createSupplyRequest({
    required String mode,
    required List<Map<String, Object?>> items,
    required String recipientName,
    required String deliveryAddress,
    required String phone,
  }) async {
    final request = await _requestMap(
      method: 'POST',
      path: 'goshala/supply-requests',
      body: {
        'mode': mode,
        'items': items,
        'recipientName': recipientName,
        'deliveryAddress': deliveryAddress,
        'phone': phone,
      },
    );
    return _decodeSupplyRequest(request);
  }

  Future<List<Map<String, Object?>>> getSupplyRequests({String? mode}) =>
      _client.request<List<Map<String, Object?>>>(
        method: 'GET',
        path: 'goshala/supply-requests',
        queryParameters: mode == null || mode.isEmpty ? const {} : {'mode': mode},
        decode: (data) {
          if (data is! List) {
            throw const FormatException('Expected a list response.');
          }
          return data
              .whereType<Map>()
              .map((row) => _decodeSupplyRequest(Map<String, Object?>.from(row)))
              .toList(growable: false);
        },
      );

  Future<Map<String, Object?>> cancelSupplyRequest(String requestId) async {
    final request = await _requestMap(
      method: 'PATCH',
      path: 'goshala/supply-requests/$requestId/cancel',
    );
    return _decodeSupplyRequest(request);
  }

  Future<Map<String, Object?>> createDonationAppeal({
    required String category,
    required String title,
    required String targetSummary,
    double? targetAmount,
    String? notes,
  }) => _requestMap(
    method: 'POST',
    path: 'goshala/donation-appeals',
    body: {
      'category': category.toUpperCase(),
      'title': title,
      'targetSummary': targetSummary,
      'targetAmount': ?targetAmount,
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    },
  );

  Future<List<Map<String, Object?>>> getDonationAppeals({String? category}) =>
      _client.request<List<Map<String, Object?>>>(
        method: 'GET',
        path: 'goshala/donation-appeals',
        queryParameters: category == null || category.isEmpty
            ? const {}
            : {'category': category.toUpperCase()},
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

  Future<Map<String, Object?>> updateDonationAppealStatus({
    required String appealId,
    required String status,
  }) => _requestMap(
    method: 'PATCH',
    path: 'goshala/donation-appeals/$appealId/status',
    body: {'status': status.toUpperCase()},
  );

  Future<Map<String, Object?>> createDonationPledge({
    String? appealId,
    required String donorName,
    required String category,
    required String title,
    required String pledgeSummary,
    double? pledgedAmount,
    String? notes,
  }) => _requestMap(
    method: 'POST',
    path: 'goshala/donation-pledges',
    body: {
      if (appealId != null && appealId.trim().isNotEmpty) 'appealId': appealId,
      'donorName': donorName,
      'category': category.toUpperCase(),
      'title': title,
      'pledgeSummary': pledgeSummary,
      'pledgedAmount': ?pledgedAmount,
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    },
  );

  Future<List<Map<String, Object?>>> getDonationPledges({String? category}) =>
      _client.request<List<Map<String, Object?>>>(
        method: 'GET',
        path: 'goshala/donation-pledges',
        queryParameters: category == null || category.isEmpty
            ? const {}
            : {'category': category.toUpperCase()},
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

  Future<Map<String, Object?>> updateDonationPledgeStatus({
    required String pledgeId,
    required String status,
  }) => _requestMap(
    method: 'PATCH',
    path: 'goshala/donation-pledges/$pledgeId/status',
    body: {'status': status.toUpperCase()},
  );

  Future<Map<String, Object?>> issueDonationReceipt(String pledgeId) =>
      _requestMap(
        method: 'POST',
        path: 'goshala/donation-pledges/$pledgeId/receipt',
      );

  // ---- Volunteers ----
  Future<List<Map<String, Object?>>> getVolunteers() =>
      _requestList('goshala/volunteers');

  Future<Map<String, Object?>> createVolunteer({
    required String name,
    required String roleTitle,
    required String phone,
    String? assignedTask,
    bool onDuty = true,
  }) => _requestMap(
    method: 'POST',
    path: 'goshala/volunteers',
    body: {
      'name': name,
      'roleTitle': roleTitle,
      'phone': phone,
      if (assignedTask != null && assignedTask.trim().isNotEmpty)
        'assignedTask': assignedTask.trim(),
      'onDuty': onDuty,
    },
  );

  Future<Map<String, Object?>> updateVolunteer({
    required String volunteerId,
    String? assignedTask,
    bool? onDuty,
  }) => _requestMap(
    method: 'PATCH',
    path: 'goshala/volunteers/$volunteerId',
    body: {
      'assignedTask': ?assignedTask,
      'onDuty': ?onDuty,
    },
  );

  Future<void> deleteVolunteer(String volunteerId) => _client.request<void>(
    method: 'DELETE',
    path: 'goshala/volunteers/$volunteerId',
    decode: (_) {},
  );

  // ---- Medical Camps ----
  Future<List<Map<String, Object?>>> getMedicalCamps() =>
      _requestList('goshala/medical-camps');

  Future<Map<String, Object?>> createMedicalCamp({
    required String title,
    required String scheduleLabel,
    required String venue,
    required String partnerTeam,
    required String services,
    bool joined = true,
  }) => _requestMap(
    method: 'POST',
    path: 'goshala/medical-camps',
    body: {
      'title': title,
      'scheduleLabel': scheduleLabel,
      'venue': venue,
      'partnerTeam': partnerTeam,
      'services': services,
      'joined': joined,
    },
  );

  Future<Map<String, Object?>> updateCampParticipation({
    required String campId,
    required bool joined,
  }) => _requestMap(
    method: 'PATCH',
    path: 'goshala/medical-camps/$campId/participation',
    body: {'joined': joined},
  );

  // ---- Awareness Programs ----
  Future<List<Map<String, Object?>>> getAwarenessPrograms() async {
    final rows = await _requestList('goshala/awareness-programs');
    return rows.map((row) {
      final rawPoints = row['key_points'] ?? row['keyPoints'];
      final decoded = rawPoints is String ? jsonDecode(rawPoints) : rawPoints;
      return {
        ...row,
        'keyPoints': decoded is List
            ? decoded.map((e) => e.toString()).toList(growable: false)
            : const <String>[],
      };
    }).toList(growable: false);
  }

  Future<Map<String, Object?>> createAwarenessProgram({
    required String title,
    required String audience,
    required String place,
    required String scheduleLabel,
    required String agenda,
    required List<String> keyPoints,
  }) => _requestMap(
    method: 'POST',
    path: 'goshala/awareness-programs',
    body: {
      'title': title,
      'audience': audience,
      'place': place,
      'scheduleLabel': scheduleLabel,
      'agenda': agenda,
      'keyPoints': keyPoints,
    },
  );

  Future<void> deleteAwarenessProgram(String programId) => _client.request<void>(
    method: 'DELETE',
    path: 'goshala/awareness-programs/$programId',
    decode: (_) {},
  );

  // ---- Inventory ----
  Future<Map<String, Object?>> getInventory() => _requestMap(
    method: 'GET',
    path: 'goshala/inventory',
  );

  Future<Map<String, Object?>> updateInventory({
    required int foodAvailableKg,
    required int foodCapacityKg,
    required int medicineAvailableUnits,
    required int medicineCapacityUnits,
  }) => _requestMap(
    method: 'PUT',
    path: 'goshala/inventory',
    body: {
      'foodAvailableKg': foodAvailableKg,
      'foodCapacityKg': foodCapacityKg,
      'medicineAvailableUnits': medicineAvailableUnits,
      'medicineCapacityUnits': medicineCapacityUnits,
    },
  );

  // ---- Reports ----
  Future<Map<String, Object?>> getReportsSummary({String period = 'MONTH'}) =>
      _requestMap(
        method: 'GET',
        path: 'goshala/reports/summary',
        queryParameters: {'period': period.toUpperCase()},
      );

  Future<List<Map<String, Object?>>> _requestList(String path) =>
      _client.request<List<Map<String, Object?>>>(
        method: 'GET',
        path: path,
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

  Map<String, Object?> _decodeSupplyRequest(Map<String, Object?> request) {
    final rawItems = request['items'];
    final decodedItems = rawItems is String ? jsonDecode(rawItems) : rawItems;
    if (decodedItems is! List) {
      throw const BackendApiException(
        code: 'INVALID_RESPONSE',
        message: 'The service returned an unexpected supply request.',
      );
    }
    return {
      ...request,
      'items': decodedItems
          .whereType<Map>()
          .map((item) => Map<String, Object?>.from(item))
          .toList(growable: false),
    };
  }

  Future<Map<String, Object?>> _requestMap({
    required String method,
    required String path,
    Map<String, String> queryParameters = const {},
    Object? body,
  }) {
    return _client.request<Map<String, Object?>>(
      method: method,
      path: path,
      queryParameters: queryParameters,
      body: body,
      decode: (data) {
        if (data is Map) return Map<String, Object?>.from(data);
        throw const FormatException('Expected an object response.');
      },
    );
  }

  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
