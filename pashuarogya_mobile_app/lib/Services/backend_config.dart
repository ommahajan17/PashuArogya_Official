import 'package:firebase_core/firebase_core.dart';

/// Centralized Production Backend & Database Configuration
/// Matches the architecture defined in PashuArogya Master Blueprint & Supabase Pooler
class BackendConfig {
  // Firebase Production Configuration (from google-services.json)
  static const FirebaseOptions firebaseOptions = FirebaseOptions(
    apiKey: 'AIzaSyAHuPMleugb2vTiqg5DoDL5dv2Qr5_J9Ac',
    appId: '1:689826515844:android:607b99152e5ceed92d6bd1',
    messagingSenderId: '689826515844',
    projectId: 'pashuarogya-6f424',
    storageBucket: 'pashuarogya-6f424.firebasestorage.app',
  );

  // Configure with --dart-define=PASHUAROGYA_API_BASE_URL=<environment URL>.
  static const String springBootBaseUrl = String.fromEnvironment(
    'PASHUAROGYA_API_BASE_URL',
  );

  // Python FastAPI AI Inference Service
  static const String fastApiBaseUrl = 'https://ai.pashuarogya.in/api/v1';

  // WebSocket Live Consultation & Chat Endpoint
  static const String wsConsultationEndpoint =
      'wss://api.pashuarogya.in/ws/consultations';

  // Google OAuth Web Server Client ID for Android Credential Manager (from google-services.json)
  static const String googleServerClientId =
      '689826515844-i57eqs1s78usqb3nsi2snvknt85vcou8.apps.googleusercontent.com';
}
