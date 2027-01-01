import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'backend_api_client.dart';
import 'backend_api_provider.dart';

class BackendMediaRepository {
  BackendMediaRepository({BackendApiClient? client})
    : _client = client ?? BackendApiProvider.client;

  final BackendApiClient _client;

  Future<Map<String, Object?>> uploadCaseMedia({
    required String caseId,
    required XFile file,
  }) async {
    final bytes = await file.readAsBytes();
    final mimeType = _mimeType(file.name);
    final upload = await _client.request<Map<String, Object?>>(
      method: 'POST',
      path: 'health-cases/$caseId/media/upload-url',
      body: {
        'mimeType': mimeType,
        'sizeBytes': bytes.length,
        'fileName': file.name,
      },
      decode: (data) {
        if (data is Map) return Map<String, Object?>.from(data);
        throw const FormatException('Expected an upload response.');
      },
    );
    final uploadUrl = upload['uploadUrl']?.toString();
    final mediaId = upload['mediaId']?.toString();
    final requiredHeaders = upload['requiredHeaders'];
    if (uploadUrl == null ||
        uploadUrl.isEmpty ||
        mediaId == null ||
        mediaId.isEmpty ||
        requiredHeaders is! Map) {
      throw const BackendApiException(
        code: 'INVALID_MEDIA_UPLOAD_RESPONSE',
        message: 'The service returned an invalid media upload response.',
      );
    }

    final headers = requiredHeaders.map(
      (key, value) => MapEntry(key.toString(), value.toString()),
    );
    http.Response response;
    try {
      response = await http
          .put(Uri.parse(uploadUrl), headers: headers, body: bytes)
          .timeout(const Duration(seconds: 60));
    } on TimeoutException {
      throw const BackendApiException(
        code: 'MEDIA_UPLOAD_TIMEOUT',
        message: 'The selected media upload took too long. Please try again.',
      );
    } on http.ClientException {
      throw const BackendApiException(
        code: 'MEDIA_UPLOAD_FAILED',
        message: 'The selected media could not be uploaded.',
        statusCode: 502,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const BackendApiException(
        code: 'MEDIA_UPLOAD_FAILED',
        message: 'The selected media could not be uploaded.',
        statusCode: 502,
      );
    }

    return confirm(mediaId);
  }

  Future<Map<String, Object?>> uploadProfileDocument({
    required String documentType,
    required XFile file,
  }) async {
    final bytes = await file.readAsBytes();
    final mimeType = _mimeType(file.name);
    final upload = await _client.request<Map<String, Object?>>(
      method: 'POST',
      path: 'profiles/documents/upload-url',
      body: {
        'documentType': documentType,
        'mimeType': mimeType,
        'sizeBytes': bytes.length,
        'fileName': file.name,
      },
      decode: (data) {
        if (data is Map) return Map<String, Object?>.from(data);
        throw const FormatException(
          'Expected profile-document upload response.',
        );
      },
    );
    final uploadUrl = upload['uploadUrl']?.toString();
    final documentId = upload['documentId']?.toString();
    final requiredHeaders = upload['requiredHeaders'];
    if (uploadUrl == null ||
        uploadUrl.isEmpty ||
        documentId == null ||
        documentId.isEmpty ||
        requiredHeaders is! Map) {
      throw const BackendApiException(
        code: 'INVALID_PROFILE_DOCUMENT_RESPONSE',
        message:
            'The service returned an invalid profile-document upload response.',
      );
    }

    final headers = requiredHeaders.map(
      (key, value) => MapEntry(key.toString(), value.toString()),
    );
    try {
      final response = await http
          .put(Uri.parse(uploadUrl), headers: headers, body: bytes)
          .timeout(const Duration(seconds: 60));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const BackendApiException(
          code: 'PROFILE_DOCUMENT_UPLOAD_FAILED',
          message: 'The selected profile document could not be uploaded.',
          statusCode: 502,
        );
      }
    } on TimeoutException {
      throw const BackendApiException(
        code: 'PROFILE_DOCUMENT_UPLOAD_TIMEOUT',
        message: 'The profile-document upload took too long. Please try again.',
      );
    } on http.ClientException {
      throw const BackendApiException(
        code: 'PROFILE_DOCUMENT_UPLOAD_FAILED',
        message: 'The selected profile document could not be uploaded.',
        statusCode: 502,
      );
    }

    return _client.request<Map<String, Object?>>(
      method: 'POST',
      path: 'profile-documents/$documentId/confirm',
      decode: (data) {
        if (data is Map) return Map<String, Object?>.from(data);
        throw const FormatException('Expected profile-document confirmation.');
      },
    );
  }

  Future<Map<String, Object?>> confirm(String mediaId) {
    return _client.request<Map<String, Object?>>(
      method: 'POST',
      path: 'health-media/$mediaId/confirm',
      decode: (data) {
        if (data is Map) return Map<String, Object?>.from(data);
        throw const FormatException('Expected media confirmation.');
      },
    );
  }

  Future<Map<String, Object?>> downloadUrl(String mediaId) {
    return _client.request<Map<String, Object?>>(
      method: 'GET',
      path: 'health-media/$mediaId/download-url',
      decode: (data) {
        if (data is Map) return Map<String, Object?>.from(data);
        throw const FormatException('Expected a download URL.');
      },
    );
  }

  Future<void> delete(String mediaId) async {
    await _client.request<Object?>(
      method: 'DELETE',
      path: 'health-media/$mediaId',
      decode: (data) => data,
    );
  }

  static String _mimeType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.mp4')) return 'video/mp4';
    if (lower.endsWith('.mp3')) return 'audio/mpeg';
    if (lower.endsWith('.wav')) return 'audio/wav';
    if (lower.endsWith('.pdf')) return 'application/pdf';
    throw const BackendApiException(
      code: 'UNSUPPORTED_MEDIA_TYPE',
      message: 'Please select a JPG, PNG, WebP, MP4, MP3, WAV, or PDF file.',
    );
  }
}
