import 'package:firebase_auth/firebase_auth.dart';

import '../../Services/firebase_auth_service.dart';

class AuthController {
  AuthController(this.service);
  final FirebaseAuthService service;
  String messageFor(Object error) {
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-email' => 'Enter a valid email address.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' => 'Email or password is incorrect.',
        'email-already-in-use' => 'An account already exists for this email.',
        'weak-password' =>
          'Choose a stronger password (at least 6 characters).',
        'network-request-failed' =>
          'Network unavailable. Check your internet and retry.',
        'too-many-requests' => 'Too many attempts. Please wait and try again.',
        _ => error.message ?? 'Authentication failed. Please try again.',
      };
    }
    return 'Something went wrong. Please try again.';
  }
}
