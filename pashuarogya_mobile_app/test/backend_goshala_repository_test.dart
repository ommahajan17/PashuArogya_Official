import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pashuarogya_mobile_app/Services/backend_api_client.dart';
import 'package:pashuarogya_mobile_app/Services/backend_goshala_repository.dart';

void main() {
  test('care-log reads decode tasks and preserve the requested date', () async {
    final client = BackendApiClient(
      baseUri: Uri.parse('https://api.example.test/api/v1/'),
      idTokenProvider: () async => 'test-token',
      httpClient: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/goshala/animals/animal-1/care-logs');
        expect(request.url.queryParameters['date'], '2026-03-15');
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'version': 2,
              'tasks': jsonEncode([
                {
                  'id': 'feed',
                  'title': 'Feed',
                  'subtitle': 'Morning feed',
                  'status': 'COMPLETED',
                  'isCustom': false,
                  'isTreatmentTask': false,
                },
              ]),
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final repository = BackendGoshalaRepository(client: client);

    final result = await repository.getCareLog(
      animalId: 'animal-1',
      date: DateTime(2026, 3, 15),
    );

    expect(result['version'], 2);
    expect((result['tasks']! as List).single['status'], 'COMPLETED');
  });

  test('care-log writes include optimistic version and task list', () async {
    final client = BackendApiClient(
      baseUri: Uri.parse('https://api.example.test/api/v1/'),
      idTokenProvider: () async => 'test-token',
      httpClient: MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/api/v1/goshala/animals/animal-1/care-logs');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['careDate'], '2026-03-15');
        expect(body['expectedVersion'], 4);
        expect((body['tasks'] as List).length, 1);
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {'version': 5, 'tasks': body['tasks']},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final repository = BackendGoshalaRepository(client: client);

    final result = await repository.saveCareLog(
      animalId: 'animal-1',
      date: DateTime(2026, 3, 15),
      expectedVersion: 4,
      tasks: const [
        {
          'id': 'feed',
          'title': 'Feed',
          'subtitle': '',
          'status': 'completed',
          'isCustom': false,
          'isTreatmentTask': false,
        },
      ],
    );

    expect(result['version'], 5);
  });

  test('supply request create, list with mode filter, and cancel use Spring routes', () async {
    final requests = <http.Request>[];
    final client = BackendApiClient(
      baseUri: Uri.parse('https://api.example.test/api/v1/'),
      idTokenProvider: () async => 'test-token',
      httpClient: MockClient((request) async {
        requests.add(request);
        final payload = {
          'id': 'req-1',
          'mode': 'FOOD',
          'items': jsonEncode([
            {
              'productId': 'FOOD-001',
              'name': 'Green Fodder',
              'packSize': '100 kg',
              'quantity': 2,
            },
          ]),
          'recipient_name': 'Shelter Trust',
          'delivery_address': 'Pune',
          'phone': '+91 98220 00000',
          'status': request.method == 'PATCH' ? 'CANCELLED' : 'REQUESTED',
        };
        return http.Response(
          jsonEncode({
            'success': true,
            'data': request.method == 'GET' ? [payload] : payload,
          }),
          request.method == 'POST' ? 201 : 200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final repository = BackendGoshalaRepository(client: client);

    final created = await repository.createSupplyRequest(
      mode: 'FOOD',
      items: const [
        {
          'productId': 'FOOD-001',
          'name': 'Green Fodder',
          'packSize': '100 kg',
          'quantity': 2,
        },
      ],
      recipientName: 'Shelter Trust',
      deliveryAddress: 'Pune',
      phone: '+91 98220 00000',
    );
    expect(created['id'], 'req-1');
    expect((created['items']! as List).single['quantity'], 2);

    final list = await repository.getSupplyRequests(mode: 'FOOD');
    expect(list.single['status'], 'REQUESTED');
    expect(requests[1].url.queryParameters['mode'], 'FOOD');

    final cancelled = await repository.cancelSupplyRequest('req-1');
    expect(cancelled['status'], 'CANCELLED');
    expect(requests[2].url.path, '/api/v1/goshala/supply-requests/req-1/cancel');
  });

  test('donation appeals and pledges use authoritative Spring routes', () async {
    final seen = <String>[];
    final client = BackendApiClient(
      baseUri: Uri.parse('https://api.example.test/api/v1/'),
      idTokenProvider: () async => 'test-token',
      httpClient: MockClient((request) async {
        seen.add('${request.method} ${request.url.path}');
        final isList = request.method == 'GET';
        final data = isList
            ? [
                {'id': 'd-1', 'category': 'FUNDS', 'status': 'OPEN'},
              ]
            : {
                'id': 'd-1',
                'category': 'FUNDS',
                'status': request.url.path.endsWith('/receipt') ? 'RECEIVED' : 'PLEDGED',
                'receipt_issued': request.url.path.endsWith('/receipt'),
              };
        return http.Response(
          jsonEncode({'success': true, 'data': data}),
          request.method == 'POST' && !request.url.path.endsWith('/receipt') ? 201 : 200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final repository = BackendGoshalaRepository(client: client);

    await repository.createDonationAppeal(
      category: 'FUNDS',
      title: 'Winter Shed Repair',
      targetSummary: '₹20,000',
      targetAmount: 20000,
    );
    await repository.getDonationAppeals(category: 'funds');
    await repository.updateDonationAppealStatus(appealId: 'd-1', status: 'FULFILLED');
    await repository.createDonationPledge(
      appealId: 'd-1',
      donorName: 'Donor',
      category: 'FUNDS',
      title: 'Winter Shed Repair',
      pledgeSummary: '₹5,000',
      pledgedAmount: 5000,
    );
    await repository.getDonationPledges(category: 'funds');
    await repository.updateDonationPledgeStatus(pledgeId: 'd-1', status: 'RECEIVED');
    final receipt = await repository.issueDonationReceipt('d-1');
    expect(receipt['receipt_issued'], true);

    expect(seen, [
      'POST /api/v1/goshala/donation-appeals',
      'GET /api/v1/goshala/donation-appeals',
      'PATCH /api/v1/goshala/donation-appeals/d-1/status',
      'POST /api/v1/goshala/donation-pledges',
      'GET /api/v1/goshala/donation-pledges',
      'PATCH /api/v1/goshala/donation-pledges/d-1/status',
      'POST /api/v1/goshala/donation-pledges/d-1/receipt',
    ]);
  });

  test('operations endpoints (volunteers, camps, awareness, inventory, reports) hit Spring routes', () async {
    final seen = <String>[];
    final client = BackendApiClient(
      baseUri: Uri.parse('https://api.example.test/api/v1/'),
      idTokenProvider: () async => 'test-token',
      httpClient: MockClient((request) async {
        seen.add('${request.method} ${request.url.path}');
        final Object data;
        if (request.method == 'DELETE') {
          data = <String, Object?>{};
        } else if (request.method == 'GET' &&
            (request.url.path.endsWith('/volunteers') ||
                request.url.path.endsWith('/medical-camps') ||
                request.url.path.endsWith('/awareness-programs'))) {
          data = request.url.path.endsWith('/awareness-programs')
              ? [
                  {'id': 'a-1', 'key_points': jsonEncode(['Point 1'])},
                ]
              : [
                  {'id': 'x-1'},
                ];
        } else {
          data = {'id': 'x-1', 'period': 'MONTH', 'totalAnimals': 3};
        }
        return http.Response(
          jsonEncode({'success': true, 'data': data}),
          request.method == 'POST' ? 201 : 200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final repository = BackendGoshalaRepository(client: client);

    await repository.getVolunteers();
    await repository.createVolunteer(name: 'Amit', roleTitle: 'Care', phone: '+91 98220 00000');
    await repository.updateVolunteer(volunteerId: 'v-1', assignedTask: 'Feed', onDuty: true);
    await repository.deleteVolunteer('v-1');
    await repository.getMedicalCamps();
    await repository.createMedicalCamp(
      title: 'Camp',
      scheduleLabel: 'Today',
      venue: 'Hall',
      partnerTeam: 'Team',
      services: 'Vaccination',
    );
    await repository.updateCampParticipation(campId: 'c-1', joined: false);
    final programs = await repository.getAwarenessPrograms();
    expect(programs.single['keyPoints'], ['Point 1']);
    await repository.createAwarenessProgram(
      title: 'Drive',
      audience: 'Farmers',
      place: 'Village',
      scheduleLabel: 'Tomorrow',
      agenda: 'Biosecurity',
      keyPoints: const ['Point 1'],
    );
    await repository.deleteAwarenessProgram('a-1');
    await repository.getInventory();
    await repository.updateInventory(
      foodAvailableKg: 100,
      foodCapacityKg: 200,
      medicineAvailableUnits: 20,
      medicineCapacityUnits: 50,
    );
    final summary = await repository.getReportsSummary(period: 'month');
    expect(summary['totalAnimals'], 3);

    expect(seen, [
      'GET /api/v1/goshala/volunteers',
      'POST /api/v1/goshala/volunteers',
      'PATCH /api/v1/goshala/volunteers/v-1',
      'DELETE /api/v1/goshala/volunteers/v-1',
      'GET /api/v1/goshala/medical-camps',
      'POST /api/v1/goshala/medical-camps',
      'PATCH /api/v1/goshala/medical-camps/c-1/participation',
      'GET /api/v1/goshala/awareness-programs',
      'POST /api/v1/goshala/awareness-programs',
      'DELETE /api/v1/goshala/awareness-programs/a-1',
      'GET /api/v1/goshala/inventory',
      'PUT /api/v1/goshala/inventory',
      'GET /api/v1/goshala/reports/summary',
    ]);
  });
}
