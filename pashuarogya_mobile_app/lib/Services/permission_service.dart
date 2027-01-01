import 'package:permission_handler/permission_handler.dart';

/// Permissions are requested only when the user enters a feature that needs them.
class PermissionService {
  Future<bool> requestCamera() async =>
      (await Permission.camera.request()).isGranted;
  Future<bool> requestMicrophone() async =>
      (await Permission.microphone.request()).isGranted;
  Future<bool> requestNotifications() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<void> openSettings() => openAppSettings();
}
