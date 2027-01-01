import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'Model/app/app_state.dart';
import 'Services/backend_config.dart';
import 'Services/backend_notification_repository.dart';
import 'Services/firebase_auth_service.dart';
import 'Services/offline_sync_service.dart';
import 'View/shell/app_root.dart';
import 'Widgets/app_runtime_states.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: BackendConfig.firebaseOptions);
  debugPrint('PashuArogya notification received: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Ensure any unexpected widget build error on any page displays the clean
  // PashuArogya Error State UI with a Retry button instead of a raw crash view.
  installGlobalErrorWidget();

  // Instant clean light overlay matching white launch background
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  final state = AppState();
  final authService = FirebaseAuthService(ready: false);

  // Initialize Firebase eagerly so Auth is ready immediately
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: BackendConfig.firebaseOptions);
    }
    authService.setReady(true);
  } catch (e) {
    debugPrint('Firebase eager init note: $e');
  }

  // Load local state preferences
  try {
    await state.load();
  } catch (_) {}

  // Mount the Flutter widget tree
  runApp(PashuArogyaRoot(state: state, authService: authService));

  // Background services
  _initBackgroundServices(state, authService);
}

Future<void> _initBackgroundServices(
  AppState state,
  FirebaseAuthService authService,
) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: BackendConfig.firebaseOptions);
    }
    authService.setReady(true);
    try {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: kReleaseMode
            ? const AndroidPlayIntegrityProvider()
            : const AndroidDebugProvider(),
      );
      await FirebaseAppCheck.instance.setTokenAutoRefreshEnabled(true);
    } catch (_) {}
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await _registerFcmToken();
    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      _registerFcmToken(token: token);
    });
  } catch (error) {
    debugPrint('Firebase background initialization: $error');
  }

  try {
    await OfflineSyncService().init();
  } catch (_) {}
}

Future<void> _registerFcmToken({String? token}) async {
  try {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
    final fcmToken = token ?? await FirebaseMessaging.instance.getToken();
    if (fcmToken == null || fcmToken.isEmpty) return;
    await BackendNotificationRepository().registerDevice(
      token: fcmToken,
      platform: 'ANDROID',
      deviceId: currentUser.uid,
    );
  } on Object {
    debugPrint('FCM device registration unavailable.');
  }
}
