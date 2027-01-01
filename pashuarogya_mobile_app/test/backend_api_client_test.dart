import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pashuarogya_mobile_app/Model/animals/animal.dart';
import 'package:pashuarogya_mobile_app/Services/backend_api_client.dart';
import 'package:pashuarogya_mobile_app/Services/backend_animal_repository.dart';

void main() {
  group('BackendApiClient', () {
    test('creates an ownership transfer request using the registered mobile', () async {
      final client = BackendApiClient(
        baseUri: Uri.parse('https://api.example.test/api/v1'),
        idTokenProvider: () async => 'firebase-id-token',
        httpClient: MockClient((request) async {
          expect(request.method, 'POST');
          expect(
            request.url.path,
            '/api/v1/animals/animal-uuid/transfer-requests',
          );
          expect(
            jsonDecode(request.body),
            {
              'targetMobile': '+91 98765 43210',
              'reason': 'Farm relocation',
            },
          );
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'id': 'transfer-uuid',
                'status': 'PENDING',
                'transfer_reference': 'PA-TR-123456789ABC',
              },
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      final repository = BackendAnimalRepository(client: client);

      final transfer = await repository.requestTransferByMobile(
        animal: Animal(
          id: 'local-id',
          backendId: 'animal-uuid',
          name: 'Gauri',
          species: 'Cow',
          age: '3 years',
        ),
        targetMobile: '+91 98765 43210',
        reason: 'Farm relocation',
      );

      expect(transfer['status'], 'PENDING');
      expect(transfer['transfer_reference'], 'PA-TR-123456789ABC');
    });

    test(
      'attaches the Firebase token and unwraps the API response envelope',
      () async {
        final client = BackendApiClient(
          baseUri: Uri.parse('https://api.example.test/api/v1'),
          idTokenProvider: () async => 'firebase-id-token',
          httpClient: MockClient((request) async {
            expect(request.url.path, '/api/v1/animals');
            expect(request.url.queryParameters, {'page': '0', 'size': '20'});
            expect(
              request.headers['authorization'],
              'Bearer firebase-id-token',
            );
            return http.Response(
              jsonEncode({
                'success': true,
                'message': 'Animals retrieved.',
                'data': {'content': []},
                'timestamp': '2026-12-21T00:00:00Z',
                'requestId': 'request-123',
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }),
        );

        final result = await client.request<Map<String, Object?>>(
          method: 'GET',
          path: 'animals',
          queryParameters: const {'page': '0', 'size': '20'},
          decode: (data) => Map<String, Object?>.from(data! as Map),
        );

        expect(result['content'], isEmpty);
      },
    );

    test('does not send a request without a required Firebase token', () async {
      var sent = false;
      final client = BackendApiClient(
        baseUri: Uri.parse('https://api.example.test/api/v1'),
        idTokenProvider: () async => null,
        httpClient: MockClient((_) async {
          sent = true;
          return http.Response('', 500);
        }),
      );

      await expectLater(
        client.request<void>(
          method: 'GET',
          path: 'identity/me',
          decode: (_) {},
        ),
        throwsA(
          isA<BackendApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
      expect(sent, isFalse);
    });

    test(
      'maps backend error status without exposing the server message',
      () async {
        final client = BackendApiClient(
          baseUri: Uri.parse('https://api.example.test/api/v1'),
          idTokenProvider: () async => 'firebase-id-token',
          httpClient: MockClient(
            (_) async => http.Response(
              jsonEncode({
                'status': 403,
                'code': 'ACCESS_DENIED',
                'message': 'internal authorization details',
                'requestId': 'request-403',
              }),
              403,
              headers: {'content-type': 'application/json'},
            ),
          ),
        );

        await expectLater(
          client.request<void>(
            method: 'GET',
            path: 'animals/private',
            decode: (_) {},
          ),
          throwsA(
            isA<BackendApiException>()
                .having((error) => error.code, 'code', 'ACCESS_DENIED')
                .having((error) => error.requestId, 'requestId', 'request-403')
                .having(
                  (error) => error.message,
                  'message',
                  'You do not have permission to perform this action.',
                ),
          ),
        );
      },
    );

    test('rejects a malformed successful response', () async {
      final client = BackendApiClient(
        baseUri: Uri.parse('https://api.example.test/api/v1'),
        idTokenProvider: () async => 'firebase-id-token',
        httpClient: MockClient((_) async => http.Response('not-json', 200)),
      );

      await expectLater(
        client.request<void>(
          method: 'GET',
          path: 'identity/me',
          decode: (_) {},
        ),
        throwsA(
          isA<BackendApiException>().having(
            (error) => error.code,
            'code',
            'INVALID_RESPONSE',
          ),
        ),
      );
    });

    test('maps request timeout to a recoverable error', () async {
      final client = BackendApiClient(
        baseUri: Uri.parse('https://api.example.test/api/v1'),
        idTokenProvider: () async => 'firebase-id-token',
        timeout: const Duration(milliseconds: 1),
        httpClient: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return http.Response('', 200);
        }),
      );

      await expectLater(
        client.request<void>(
          method: 'GET',
          path: 'identity/me',
          decode: (_) {},
        ),
        throwsA(
          isA<BackendApiException>().having(
            (error) => error.code,
            'code',
            'REQUEST_TIMEOUT',
          ),
        ),
      );
    });
  });
}
