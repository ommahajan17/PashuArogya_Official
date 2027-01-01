import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_identity_repository.dart';
import '../../Services/firebase_auth_service.dart';
import '../../Services/user_role_service.dart';
import 'otp_screen.dart';
import 'profile_verification_screen.dart';
import 'registration_screen.dart';
import 'sign_in_screen.dart';

enum AuthFlowStep { signIn, register, otp, verification }

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    required this.state,
    required this.authService,
    super.key,
  });

  final AppState state;
  final FirebaseAuthService authService;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthFlowStep _currentStep = AuthFlowStep.signIn;
  String _activeEmail = '';
  String? _activeSignUpId;
  String? _activeSignInId;
  RegistrationPayload? _registrationPayload;

  void _onNavigateToRegister() {
    setState(() => _currentStep = AuthFlowStep.register);
  }

  void _onNavigateToSignIn() {
    setState(() => _currentStep = AuthFlowStep.signIn);
  }

  void _onSignInOtpRequested(String email, String? signInId) {
    setState(() {
      _activeEmail = email;
      if (signInId != null && signInId.startsWith('sua_')) {
        _activeSignUpId = signInId;
        _activeSignInId = null;
      } else {
        _activeSignInId = signInId;
        _activeSignUpId = null;
      }
      _registrationPayload = null;
      _currentStep = AuthFlowStep.otp;
    });
  }

  void _onRegisterOtpRequested(RegistrationPayload payload, String signUpId) {
    setState(() {
      _activeEmail = payload.email;
      _activeSignUpId = signUpId;
      _activeSignInId = null;
      _registrationPayload = payload;
      _currentStep = AuthFlowStep.otp;
    });
  }

  Future<void> _onOtpVerified() async {
    final targetRole = widget.state.role ?? UserRole.farmer;
    if (_registrationPayload != null) {
      if (mounted) setState(() => _currentStep = AuthFlowStep.verification);
      return;
    }

    try {
      final identity = BackendIdentityRepository();
      final backendUser = await identity.getCurrentUser();
      final role = UserRoleService().parseRole(backendUser['role']?.toString());
      final accountStatus = backendUser['accountStatus']?.toString();
      final verificationStatus =
          backendUser['verificationStatus']?.toString();

      if (role == null || role != targetRole || accountStatus != 'ACTIVE') {
        await widget.authService.signOut();
        throw const BackendApiException(
          code: 'ACCOUNT_NOT_AUTHORIZED',
          message:
              'This account does not have active access to the selected portal.',
          statusCode: 403,
        );
      }
      if (role != UserRole.farmer && verificationStatus != 'VERIFIED') {
        await widget.authService.signOut();
        throw const BackendApiException(
          code: 'ACCOUNT_PENDING_VERIFICATION',
          message:
              'Your professional account is awaiting backend verification.',
          statusCode: 403,
        );
      }

      final profile = await identity.getCurrentProfile() ??
          const <String, Object?>{};
      await widget.state.loginWithEmail(_activeEmail);
      await widget.state.setRole(role);
      final resolvedOwnerName =
          (profile['contact_person'] ?? profile['contactPerson'])
              ?.toString()
              .trim();
      final profileName = role == UserRole.goshala
          ? profile['name'] ?? backendUser['fullName']
          : backendUser['fullName'] ?? profile['name'];
      final profilePhone = role == UserRole.goshala
          ? profile['phone'] ?? backendUser['mobile']
          : backendUser['mobile'] ?? profile['phone'];
      await widget.state.updateProfile(
        name: (profileName != null && profileName.toString().trim().isNotEmpty)
            ? profileName.toString().trim()
            : widget.state.resolvedUserName,
        ownerName: (resolvedOwnerName != null && resolvedOwnerName.isNotEmpty)
            ? resolvedOwnerName
            : null,
        phoneNum: profilePhone?.toString().trim(),
        villageName: profile['village']?.toString() ?? widget.state.village ?? '',
        districtName:
            profile['district']?.toString() ?? widget.state.district ?? '',
        farmCapacity: profile['capacity']?.toString(),
      );
    } on BackendApiException catch (error) {
      await widget.authService.signOut();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: Colors.red.shade700,
          ),
        );
        setState(() => _currentStep = AuthFlowStep.signIn);
      }
    } on Object {
      await widget.authService.signOut();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not verify this account with the service.'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _currentStep = AuthFlowStep.signIn);
      }
    }
  }

  void _onOtpBack() {
    setState(() {
      _currentStep = _registrationPayload != null ? AuthFlowStep.register : AuthFlowStep.signIn;
    });
  }

  void _onVerificationFinished() {
    // Flow complete: AppState listeners will automatically transition root to MainShell
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      switchInCurve: Curves.easeInOutCubic,
      switchOutCurve: Curves.easeInOutCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: switch (_currentStep) {
        AuthFlowStep.signIn => KeyedSubtree(
            key: const ValueKey('auth_sign_in'),
            child: SignInScreen(
              state: widget.state,
              authService: widget.authService,
              onNavigateToRegister: _onNavigateToRegister,
              onOtpRequested: _onSignInOtpRequested,
            ),
          ),
        AuthFlowStep.register => KeyedSubtree(
            key: const ValueKey('auth_register'),
            child: RegistrationScreen(
              state: widget.state,
              authService: widget.authService,
              onNavigateToSignIn: _onNavigateToSignIn,
              onOtpRequested: _onRegisterOtpRequested,
            ),
          ),
        AuthFlowStep.otp => KeyedSubtree(
            key: const ValueKey('auth_otp'),
            child: OtpScreen(
              email: _activeEmail,
              signUpId: _activeSignUpId,
              signInId: _activeSignInId,
              authService: widget.authService,
              onVerified: _onOtpVerified,
              onBack: _onOtpBack,
            ),
          ),
        AuthFlowStep.verification => KeyedSubtree(
            key: const ValueKey('auth_verification'),
            child: ProfileVerificationScreen(
              state: widget.state,
              authService: widget.authService,
              registrationPayload: _registrationPayload,
              onFinished: _onVerificationFinished,
            ),
          ),
      },
    );
  }
}
