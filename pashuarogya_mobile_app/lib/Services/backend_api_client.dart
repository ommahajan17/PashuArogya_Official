import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

typedef FirebaseIdTokenProvider = Future<String?> Function();

class BackendApiException implements Exception {
  const BackendApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.requestId,
    this.fieldErrors = const [],
  });

  final String code;
  final String message;
  final int? statusCode;
  final String? requestId;
  final List<Map<String, Object?>> fieldErrors;

  @override
  String toString() => message;
}

class BackendApiClient {
  BackendApiClient({
    required Uri baseUri,
    required this.idTokenProvider,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 20),
  }) : _baseUri = _withTrailingSlash(baseUri),
       _httpClient = httpClient ?? http.Client();

  final Uri _baseUri;
  final FirebaseIdTokenProvider idTokenProvider;
  final http.Client _httpClient;
  final Duration timeout;

  Future<T> request<T>({
    required String method,
    required String path,
    required T Function(Object? data) decode,
    Map<String, String> queryParameters = const {},
    Object? body,
    bool requiresAuthentication = true,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) {
      headers['Content-Type'] = 'application/json';
    }

    if (requiresAuthentication) {
      final token = await _readIdToken();
      if (token == null || token.trim().isEmpty) {
        throw const BackendApiException(
          code: 'AUTHENTICATION_REQUIRED',
          message: 'Please sign in again to continue.',
          statusCode: 401,
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }

    final uri = _requestUri(path, queryParameters);
    final request = http.Request(method.toUpperCase(), uri)
      ..headers.addAll(headers);
    if (body != null) {
      request.body = jsonEncode(body);
    }

    try {
      final response = await _httpClient
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
      return await _decodeResponse(response, decode);
    } on TimeoutException {
      throw const BackendApiException(
        code: 'REQUEST_TIMEOUT',
        message: 'The service took too long to respond. Please try again.',
      );
    } on SocketException {
      throw const BackendApiException(
        code: 'NETWORK_UNAVAILABLE',
        message:
            'You appear to be offline. Check your connection and try again.',
      );
    } on http.ClientException {
      throw const BackendApiException(
        code: 'NETWORK_UNAVAILABLE',
        message: 'The service could not be reached. Check your connection and try again.',
      );
    } on FormatException {
      throw const BackendApiException(
        code: 'INVALID_RESPONSE',
        message: 'The service returned an unexpected response. Please try again later.',
      );
    }
  }

  Future<String?> _readIdToken() async {
    try {
      return await idTokenProvider();
    } on Object {
      throw const BackendApiException(
        code: 'AUTHENTICATION_REQUIRED',
        message: 'Your sign-in could not be verified. Please sign in again.',
        statusCode: 401,
      );
    }
  }

  T _decodeResponse<T>(
    http.Response response,
    T Function(Object? data) decode,
  ) {
    Object? payload;
    if (response.body.isNotEmpty) {
      try {
        payload = jsonDecode(response.body);
      } on FormatException {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          throw const BackendApiException(
            code: 'INVALID_RESPONSE',
            message: 'The service returned an unexpected response. Please try again later.',
          );
        }
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = payload is Map<String, dynamic> ? payload : const {};
      final status = response.statusCode;
      final code = error['code'] is String
          ? error['code'] as String
          : 'HTTP_$status';
      final requestId = error['requestId'] is String
          ? error['requestId'] as String
          : response.headers['x-request-id'];
      final rawFieldErrors = error['fieldErrors'];
      final fieldErrors = rawFieldErrors is List
          ? rawFieldErrors
                .whereType<Map>()
                .map((item) => Map<String, Object?>.from(item))
                .toList()
          : const <Map<String, Object?>>[];

      final serverMessage = error['message'];
      final allowServerMessage =
          status == 400 || status == 404 || status == 409 || status == 422;
      final usableMessage =
          allowServerMessage &&
              serverMessage is String &&
              serverMessage.trim().isNotEmpty
          ? serverMessage.trim()
          : _messageForStatus(status);

      throw BackendApiException(
        code: code,
        message: usableMessage,
        statusCode: status,
        requestId: requestId,
        fieldErrors: fieldErrors,
      );
    }

    if (payload is! Map<String, dynamic> || payload['success'] != true) {
      throw const BackendApiException(
        code: 'INVALID_RESPONSE',
        message: 'The service returned an unexpected response. Please try again later.',
      );
    }

    try {
      return decode(payload['data']);
    } on BackendApiException {
      rethrow;
    } on Object {
      throw const BackendApiException(
        code: 'INVALID_RESPONSE',
        message: 'The service returned data the app could not understand.',
      );
    }
  }

  Uri _requestUri(String path, Map<String, String> queryParameters) {
    final relativePath = path.startsWith('/') ? path.substring(1) : path;
    final uri = _baseUri.resolve(relativePath);
    return queryParameters.isEmpty
        ? uri
        : uri.replace(queryParameters: queryParameters);
  }

  static Uri _withTrailingSlash(Uri uri) {
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw ArgumentError.value(uri, 'baseUri', 'Must use HTTP or HTTPS.');
    }
    final path = uri.path.endsWith('/') ? uri.path : '${uri.path}/';
    return uri.replace(path: path);
  }

  static String _messageForStatus(int status) => switch (status) {
    400 => 'Please check the information and try again.',
    401 => 'Please sign in again to continue.',
    403 => 'You do not have permission to perform this action.',
    404 => 'The requested information could not be found.',
    409 => 'This action conflicts with the current record status.',
    422 => 'Some of the information could not be accepted.',
    429 => 'Too many requests. Please wait a moment and try again.',
    >= 500 => 'The service is temporarily unavailable. Please try again later.',
    _ => 'The request could not be completed. Please try again.',
  };
}
