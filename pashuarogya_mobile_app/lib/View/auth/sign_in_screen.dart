import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_identity_repository.dart';
import '../../Services/firebase_auth_service.dart';
import '../../Services/user_role_service.dart';
import '../../core/utils/validators.dart';
import '../legal/privacy_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({
    required this.state,
    required this.authService,
    required this.onNavigateToRegister,
    required this.onOtpRequested,
    this.initialEmail,
    this.initialPassword,
    super.key,
  });

  final AppState state;
  final FirebaseAuthService authService;
  final VoidCallback onNavigateToRegister;
  final void Function(String email, String? signInId) onOtpRequested;
  final String? initialEmail;
  final String? initialPassword;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _usePassword = true; // Default to password or email OTP
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void initState() {
    super.initState();
    // Always keep email and password blank so the user enters credentials manually.
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _showRoleMismatchDialog({
    required BuildContext context,
    required String email,
    required UserRole registeredRole,
    required UserRole attemptedRole,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Icon(
                  Icons.shield_outlined,
                  color: Colors.red.shade700,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Access Restricted',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Brand.forest,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Brand.cream,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Brand.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.account_circle_outlined,
                      size: 18,
                      color: Brand.forest,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        email,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Brand.forest,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: Brand.ink,
                  ),
                  children: [
                    const TextSpan(
                      text: 'This account is officially registered as a ',
                    ),
                    TextSpan(
                      text: registeredRole.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Brand.forest,
                      ),
                    ),
                    const TextSpan(text: '.\n\nYou cannot sign in to the '),
                    TextSpan(
                      text: attemptedRole.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.red.shade700,
                      ),
                    ),
                    const TextSpan(text: ' portal using '),
                    TextSpan(
                      text: '${registeredRole.label} credentials.',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              if (registeredRole == UserRole.medicalStore) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: const Text(
                    'Medical Store accounts are managed centrally for medicine fulfillment and do not have mobile login access.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.brown,
                      height: 1.35,
                    ),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 12),
                Text(
                  'Please switch to the ${registeredRole.label} sign-in portal to access your account.',
                  style: const TextStyle(fontSize: 12, color: Brand.muted),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _passwordController.clear();
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Brand.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (registeredRole != UserRole.medicalStore)
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await widget.state.setRole(registeredRole);
                  _passwordController.clear();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Switched to ${registeredRole.label} portal.',
                        ),
                        backgroundColor: Brand.forest,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text(
                  'Switch to ${registeredRole.label}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _showVetPendingApprovalDialog({
    required BuildContext context,
    required String email,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: Icon(
                  Icons.pending_actions_rounded,
                  color: Colors.amber.shade800,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Pending Admin Verification',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Brand.forest,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Brand.cream,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Brand.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.medical_services_outlined,
                      size: 18,
                      color: Brand.forest,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        email,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Brand.forest,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Your veterinary doctor account has been registered and is currently under administrative audit by the PashuArogya Medical Administration Board.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: Brand.ink,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 20,
                      color: Colors.amber.shade900,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Statutory VCI requirement: Only verified doctors can issue digital prescriptions & consult farmers.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.brown,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'You will receive an email/SMS confirmation as soon as your veterinary council registration is approved.',
                style: TextStyle(fontSize: 12, color: Brand.muted, height: 1.3),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Close',
                style: TextStyle(
                  color: Brand.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showGoshalaPendingApprovalDialog({
    required BuildContext context,
    required String email,
  }) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          backgroundColor: Colors.white,
          titlePadding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
          contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.hourglass_top_rounded,
                  color: Colors.amber.shade800,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Goshala Pending Admin Verification',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Brand.forest,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Brand.cream,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Brand.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.home_work_outlined,
                      size: 18,
                      color: Brand.forest,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        email,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Brand.forest,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Your Goshala account and submitted trust/shelter documents are currently under administrative audit by the PashuArogya Administration Board.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: Brand.ink,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 20,
                      color: Colors.amber.shade900,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Mandatory verification: Only admin-approved Goshalas with verified trust & AWBI/land documents can log in to the application.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.brown,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'You will receive an email/SMS confirmation once your Goshala documents are approved by the admin.',
                style: TextStyle(fontSize: 12, color: Brand.muted, height: 1.3),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Close',
                style: TextStyle(
                  color: Brand.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleOtpSignIn() async {
    final email = _emailController.text.trim();
    final err = Validators.email(email);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: Colors.red.shade700),
      );
      return;
    }

    if (_passwordController.text.isEmpty) {
      setState(() => _usePassword = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter your password first to verify your account before requesting the email OTP.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await widget.authService.signIn(email, _passwordController.text);
      await widget.authService.sendEmailOtp(email);

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'A 6-digit verification code has been dispatched to $email. Please check your Inbox and Spam folder.',
            ),
            backgroundColor: Brand.forest,
            duration: const Duration(seconds: 4),
          ),
        );
        widget.onOtpRequested(email, null);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _usePassword = true;
        });
        final msg = switch (e.code) {
          'wrong-password' || 'invalid-credential' =>
            'Incorrect email or password. Tap "Forgot password?" below to reset it.',
          'user-not-found' =>
            'No Firebase account found for this email. Please register first.',
          'too-many-requests' =>
            'Too many failed attempts. Please wait a minute and try again.',
          'network-request-failed' =>
            'Network error. Please check your internet connection.',
          _ => e.message ?? 'Could not verify your account.',
        };
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        final errStr = e.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errStr),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _handlePasswordSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final emailErr = Validators.email(email);
    if (emailErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(emailErr), backgroundColor: Colors.red.shade700),
      );
      return;
    }
    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter your password'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    final targetRole = widget.state.role ?? UserRole.farmer;

    setState(() => _isLoading = true);
    try {
      // 2. Authenticate with Firebase Authentication.
      final userCredential = await widget.authService.signIn(email, password);
      final user = userCredential.user;
      if (user == null) {
        throw StateError('Firebase authentication returned no user.');
      }

      // 3. Resolve identity and profile from the backend after Firebase auth.
      final identityRepository = BackendIdentityRepository();
      Map<String, Object?> backendUser;
      try {
        backendUser = await identityRepository.getCurrentUser();
      } on BackendApiException catch (error) {
        if (error.code != 'PROFILE_NOT_REGISTERED') rethrow;
        if (targetRole != UserRole.farmer) {
          await widget.authService.signOut();
          if (mounted) {
            setState(() => _isLoading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Firebase sign-in succeeded, but no PashuArogya profile exists for this account yet. Please complete registration for this role.',
                ),
                backgroundColor: Colors.orange,
                duration: Duration(seconds: 5),
              ),
            );
          }
          return;
        }
        backendUser = await identityRepository.register(
          requestedRole: 'FARMER',
          fullName: user.displayName?.trim().isNotEmpty == true
              ? user.displayName!.trim()
              : email.split('@').first,
          language: widget.state.language,
          mobile: user.phoneNumber,
        );
      }
      final profile =
          await identityRepository.getCurrentProfile() ??
          const <String, Object?>{};

      final resolvedRole = UserRoleService().parseRole(
        backendUser['role']?.toString(),
      );
      if (resolvedRole == null) {
        await widget.authService.signOut();
        throw StateError('The backend account has no assigned role.');
      }

      final accountStatus = backendUser['accountStatus']?.toString();
      if (accountStatus != 'ACTIVE') {
        await widget.authService.signOut();
        throw StateError('This account is not active.');
      }

      // Check for role mismatch post-auth
      if (resolvedRole != targetRole) {
        await widget.authService.signOut();
        if (mounted) {
          setState(() => _isLoading = false);
          await _showRoleMismatchDialog(
            context: context,
            email: email,
            registeredRole: resolvedRole,
            attemptedRole: targetRole,
          );
        }
        return;
      }

      final verificationStatus = backendUser['verificationStatus']?.toString();
      if (targetRole != UserRole.farmer && verificationStatus != 'VERIFIED') {
        await widget.authService.signOut();
        if (mounted) {
          setState(() => _isLoading = false);
          if (targetRole == UserRole.veterinarian) {
            await _showVetPendingApprovalDialog(context: context, email: email);
          } else if (targetRole == UserRole.goshala) {
            await _showGoshalaPendingApprovalDialog(
              context: context,
              email: email,
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Account verification status: $verificationStatus',
                ),
                backgroundColor: Colors.orange.shade700,
              ),
            );
          }
        }
        return;
      }

      // 5. Update AppState with user session and database attributes
      await widget.state.loginWithEmail(email);
      await widget.state.setRole(targetRole);

      final profileName = targetRole == UserRole.goshala
          ? profile['name'] ?? backendUser['fullName'] ?? user.displayName
          : backendUser['fullName'] ?? profile['name'] ?? user.displayName;
      final villageName =
          profile['village']?.toString() ?? widget.state.village ?? '';
      final districtName =
          profile['district']?.toString() ?? widget.state.district ?? '';
      final fallbackName = targetRole == UserRole.veterinarian
          ? widget.state.resolvedDoctorName
          : widget.state.resolvedUserName;

      final resolvedOwnerName =
          (profile['contact_person'] ?? profile['contactPerson'])
              ?.toString()
              .trim();
      final profilePhone = targetRole == UserRole.goshala
          ? profile['phone'] ?? backendUser['mobile']
          : backendUser['mobile'] ?? profile['phone'];
      final resolvedPhone = profilePhone?.toString().trim();

      await widget.state.updateProfile(
        name: (profileName != null && profileName.toString().trim().isNotEmpty)
            ? profileName.toString().trim()
            : fallbackName,
        ownerName: (resolvedOwnerName != null && resolvedOwnerName.isNotEmpty)
            ? resolvedOwnerName
            : null,
        phoneNum: (resolvedPhone != null && resolvedPhone.isNotEmpty)
            ? resolvedPhone
            : null,
        villageName: villageName,
        districtName: districtName,
        farmCapacity: profile['capacity']?.toString(),
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        final errStr = switch (e.code) {
          'user-not-found' =>
            'No Firebase account found for this email. Please register.',
          'wrong-password' || 'invalid-credential' =>
            'Incorrect password or email. Please verify and try again.',
          'invalid-email' => 'Please enter a valid email address.',
          'user-disabled' =>
            'This account has been disabled. Please contact support.',
          'too-many-requests' =>
            'Too many failed attempts. Please try again later.',
          'network-request-failed' =>
            'Network error. Please check your internet connection.',
          _ => e.message ?? 'Authentication failed. Please check credentials.',
        };

        if (e.code == 'user-not-found') {
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Account Not Found',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              content: Text(
                'No Firebase account found for $email. Would you like to create a new account?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    widget.onNavigateToRegister();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Brand.green),
                  child: const Text(
                    'Register Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errStr),
              backgroundColor: Colors.red.shade700,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      if (e is BackendApiException || e is StateError) {
        await widget.authService.signOut();
      }
      if (mounted) {
        final errStr = e.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errStr),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    final emailErr = Validators.email(email);
    if (emailErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter your email to receive password reset link: $emailErr',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    try {
      await widget.authService.resetPassword(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Password reset email sent to $email. Please check your inbox.',
            ),
            backgroundColor: Brand.forest,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? 'Failed to send password reset email.'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isGoogleLoading = true);
    try {
      final res = await widget.authService.signInWithGoogle();
      if (res != null && mounted) {
        final targetRole = widget.state.role ?? UserRole.farmer;
        final identity = BackendIdentityRepository();
        final backendUser = await identity.getCurrentUser();
        final registeredRole = UserRoleService().parseRole(
          backendUser['role']?.toString(),
        );
        if (registeredRole == null ||
            registeredRole != targetRole ||
            backendUser['accountStatus'] != 'ACTIVE') {
          await widget.authService.signOut();
          throw const BackendApiException(
            code: 'ACCOUNT_NOT_AUTHORIZED',
            message: 'This Firebase account is not registered for the selected portal.',
            statusCode: 403,
          );
        }
        if (targetRole != UserRole.farmer &&
            backendUser['verificationStatus'] != 'VERIFIED') {
          await widget.authService.signOut();
          throw const BackendApiException(
            code: 'ACCOUNT_PENDING_VERIFICATION',
            message:
                'Your professional account is awaiting backend verification.',
            statusCode: 403,
          );
        }

        final profile =
            await identity.getCurrentProfile() ?? const <String, Object?>{};
        await widget.state.loginWithGoogle(
          userEmail: res.email,
          name: res.displayName,
          photo: res.photoUrl,
        );
        await widget.state.setRole(registeredRole);
        await widget.state.updateProfile(
          name: registeredRole == UserRole.goshala
              ? profile['name']?.toString() ??
                    backendUser['fullName']?.toString() ??
                    res.displayName ??
                    res.email
              : backendUser['fullName']?.toString() ??
                    res.displayName ??
                    res.email,
          phoneNum:
              (registeredRole == UserRole.goshala
                      ? profile['phone'] ?? backendUser['mobile']
                      : backendUser['mobile'] ?? profile['phone'])
                  ?.toString(),
          villageName:
              profile['village']?.toString() ?? widget.state.village ?? '',
          districtName:
              profile['district']?.toString() ?? widget.state.district ?? '',
          farmCapacity: profile['capacity']?.toString(),
        );
      }
    } catch (e) {
      if (mounted) {
        final errText = e.toString();
        if (errText.contains('canceled') ||
            errText.contains('cancelled') ||
            errText.contains('[16]') ||
            errText.contains('12501') ||
            errText.contains('reauth failed')) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Google Sign-In canceled. You can also sign in with your Password or 6-Digit Email OTP below.',
              ),
              backgroundColor: Brand.forest,
            ),
          );
        } else if (errText.contains('clientConfigurationError') ||
            errText.contains('serverClientId') ||
            errText.contains('SHA-1')) {
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: Brand.green),
                  SizedBox(width: 8),
                  Text(
                    'Google Sign-In Setup',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                ],
              ),
              content: const Text(
                'To use 1-Tap Google Sign-In on Android, add your app’s SHA-1 fingerprint to the Firebase Console.\n\nIn the meantime, you can sign in directly using your Email Password or 6-Digit Email OTP!',
                style: TextStyle(fontSize: 14, height: 1.4),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'OK',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    if (_emailController.text.trim().isNotEmpty) {
                      _handleOtpSignIn();
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Brand.green),
                  child: const Text(
                    'Use Email OTP',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          );
        } else if (e is BackendApiException) {
          await widget.authService.signOut();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(e.message),
                backgroundColor: Colors.red.shade700,
              ),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Google Sign-In unavailable. Please sign in with your Password or Email OTP.',
              ),
              backgroundColor: Brand.forest,
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roleName = widget.state.role?.label ?? 'Farmer';

    return Scaffold(
      backgroundColor: Brand.cream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Brand.forest),
          tooltip: 'Back to Role Selection',
          onPressed: () => widget.state.clearRole(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 16,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Large Prominent Brand Logo
                      Center(
                        child: Hero(
                          tag: 'app_brand_logo',
                          child: Container(
                            width: 104,
                            height: 104,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Brand.pale,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Brand.green.withValues(alpha: 0.2),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Brand.forest.withValues(alpha: 0.08),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/pashuarogya_logo.png',
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Title & Subtitle
                      Text(
                        'Welcome Back, $roleName',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Brand.forest,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Sign in to access your digital livestock health records',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Brand.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Email / Phone Input
                      Text(
                        'Email Address',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Brand.forest.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: null,
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: InputDecoration(
                          hintText: 'name@gmail.com',
                          prefixIcon: const Icon(
                            Icons.email_outlined,
                            color: Brand.green,
                          ),
                          suffixIcon: _emailController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () =>
                                      setState(() => _emailController.clear()),
                                )
                              : null,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),

                      if (_usePassword) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Password',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Brand.forest.withValues(alpha: 0.9),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          autofillHints: null,
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: InputDecoration(
                            hintText: 'Enter your password',
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              color: Brand.green,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Brand.muted,
                              ),
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 10),

                      // Forgot password & Toggle between OTP and Password
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            if (_usePassword)
                              TextButton(
                                onPressed: _handleForgotPassword,
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 32),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'Forgot password?',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Brand.forest,
                                  ),
                                ),
                              )
                            else
                              const SizedBox.shrink(),
                            TextButton(
                              onPressed: () =>
                                  setState(() => _usePassword = !_usePassword),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 32),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                _usePassword
                                    ? 'Sign in with OTP instead'
                                    : 'Sign in with password',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Brand.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Primary Action Button
                      ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : (_usePassword
                                  ? _handlePasswordSignIn
                                  : _handleOtpSignIn),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          backgroundColor: Brand.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                        ),
                        child: _isLoading
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    _usePassword ? 'Signing In' : 'Sending OTP',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              )
                            : FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _usePassword
                                          ? Icons.login_rounded
                                          : Icons.mark_email_read_rounded,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _usePassword
                                          ? 'Sign In'
                                          : 'Send 6-Digit Email OTP',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),

                      const SizedBox(height: 20),

                      // Divider
                      Row(
                        children: [
                          Expanded(child: Divider(color: Brand.border)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'OR',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Brand.muted,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: Brand.border)),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // Google / Gmail Sign-In
                      OutlinedButton.icon(
                        onPressed: _isGoogleLoading
                            ? null
                            : _handleGoogleSignIn,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          side: const BorderSide(
                            color: Brand.border,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          backgroundColor: Colors.white,
                        ),
                        icon: _isGoogleLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Brand.green,
                                ),
                              )
                            : const Icon(
                                Icons.g_mobiledata_rounded,
                                color: Colors.red,
                                size: 28,
                              ),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _isGoogleLoading
                                ? 'Connecting Google Account...'
                                : 'Continue with Google / Gmail',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Brand.forest,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Register Navigation Link
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            "Don't have an account? ",
                            style: TextStyle(
                              color: Brand.muted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          GestureDetector(
                            onTap: widget.onNavigateToRegister,
                            child: const Text(
                              'Register Here',
                              style: TextStyle(
                                color: Brand.green,
                                fontWeight: FontWeight.w800,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Legal DPDP Notice
                      Center(
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PrivacyScreen(),
                            ),
                          ),
                          child: Text(
                            'Compliant with India DPDP Act 2023 • Privacy & Terms',
                            style: TextStyle(
                              fontSize: 11,
                              color: Brand.muted.withValues(alpha: 0.8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
