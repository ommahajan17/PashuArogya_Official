import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'backend_api_client.dart';
import 'backend_config.dart';

class BackendApiProvider {
  BackendApiProvider._();

  static BackendApiClient? _sharedClient;

  static BackendApiClient get client =>
      _sharedClient ??= createClient();

  static BackendApiClient createClient({
    String? baseUrl,
    FirebaseIdTokenProvider? idTokenProvider,
    http.Client? httpClient,
  }) {
    final configuredUrl = (baseUrl ?? BackendConfig.springBootBaseUrl).trim();
    final uri = Uri.tryParse(configuredUrl);
    final apiPath = uri?.path.replaceFirst(RegExp(r'/+$'), '');

    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        apiPath == null ||
        !apiPath.endsWith('/api/v1')) {
      throw const BackendApiException(
        code: 'BACKEND_NOT_CONFIGURED',
        message:
            'The PashuArogya service is not configured for this build. Please contact support.',
      );
    }

    if (kReleaseMode && uri.scheme != 'https') {
      throw const BackendApiException(
        code: 'INSECURE_BACKEND_URL',
        message:
            'The service connection is not secure. Please contact support.',
      );
    }

    return BackendApiClient(
      baseUri: uri,
      idTokenProvider: idTokenProvider ?? _firebaseIdToken,
      httpClient: httpClient,
    );
  }

  static Future<String?> _firebaseIdToken() async {
    if (Firebase.apps.isEmpty) return null;
    final user = FirebaseAuth.instance.currentUser;
    return user?.getIdToken();
  }
}
