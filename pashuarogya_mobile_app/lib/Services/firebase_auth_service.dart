import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'backend_config.dart';

class GoogleAuthResult {
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? idToken;

  GoogleAuthResult({
    required this.email,
    this.displayName,
    this.photoUrl,
    this.idToken,
  });
}

class FirebaseAuthService {
  FirebaseAuthService({this.ready = false});
  bool ready;
  void setReady(bool val) => ready = val;
  FirebaseAuth get _auth => FirebaseAuth.instance;
  bool _googleInitialized = false;

  Future<void> _ensureGoogleInitialized() async {
    if (!_googleInitialized) {
      try {
        await GoogleSignIn.instance.initialize(
          serverClientId: BackendConfig.googleServerClientId,
        );
        _googleInitialized = true;
      } catch (e) {
        debugPrint('Google Sign-In initialization: $e');
      }
    }
  }

  /// Connect and integrate real Google / Gmail Authentication
  Future<GoogleAuthResult?> signInWithGoogle() async {
    try {
      await _ensureReady();
      await _ensureGoogleInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw FirebaseAuthException(
          code: 'missing-google-id-token',
          message: 'Google sign-in did not return an ID token.',
        );
      }
      _check();
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      await _auth.signInWithCredential(credential);

      return GoogleAuthResult(
        email: account.email,
        displayName: account.displayName,
        photoUrl: account.photoUrl,
        idToken: idToken,
      );
    } catch (e) {
      debugPrint('Google Sign-In note: $e');
      final errStr = e.toString().toLowerCase();
      if (errStr.contains('canceled') ||
          errStr.contains('cancelled') ||
          errStr.contains('12501') ||
          errStr.contains('interrupted')) {
        return null;
      }
      rethrow;
    }
  }

  /// Send Firebase email verification link (third-party Clerk dev OTP removed).
  Future<void> sendEmailOtp(String email) async {
    await _ensureReady();
    final user = _auth.currentUser;
    if (user != null &&
        (user.email?.toLowerCase() == email.trim().toLowerCase())) {
      await user.sendEmailVerification();
      return;
    }
    throw FirebaseAuthException(
      code: 'email-otp-unavailable',
      message:
          'Email OTP sign-in is disabled. Please use your email & password or Google Sign-In.',
    );
  }

  /// Third-party Clerk dev OTP verification removed; Firebase verifies links server-side.
  Future<bool> verifyEmailOtp(String email, String otp) async {
    await _ensureReady();
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<void> _ensureReady() async {
    if (ready || Firebase.apps.isNotEmpty) {
      ready = true;
      return;
    }
    try {
      await Firebase.initializeApp(options: BackendConfig.firebaseOptions)
          .timeout(const Duration(milliseconds: 500));
      setReady(true);
    } catch (e) {
      debugPrint('Firebase auto-initialization in authService: $e');
    }
  }

  Future<UserCredential> signIn(String email, String password) async {
    await _ensureReady();
    _check();
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> register(
    String email,
    String password, {
    String? displayName,
  }) async {
    await _ensureReady();
    _check();
    final result = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final name = displayName ?? email.trim().split('@').first;
    try {
      await result.user?.updateDisplayName(name);
    } catch (_) {}
    return result;
  }

  Future<void> resetPassword(String email) async {
    await _ensureReady();
    _check();
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _ensureReady();
    _check();
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'No active user is currently signed in.',
      );
    }
    final email = user.email;
    if (email == null || email.isEmpty) {
      throw FirebaseAuthException(
        code: 'no-email',
        message: 'Current account does not have an associated email address.',
      );
    }

    // 1. Re-authenticate user with current password
    final cred = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(cred);

    // 2. Update to new password
    await user.updatePassword(newPassword);
  }

  Future<void> sendPasswordResetToCurrentUser() async {
    await _ensureReady();
    final email = _auth.currentUser?.email;
    if (email != null && email.isNotEmpty) {
      await _auth.sendPasswordResetEmail(email: email);
    }
  }

  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    if (ready || Firebase.apps.isNotEmpty) {
      try {
        await _auth.signOut();
      } catch (_) {}
    }
  }

  void _check() {
    if (!ready && Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'firebase-not-initialized',
        message: 'Authentication service temporarily initializing.',
      );
    }
  }
}
