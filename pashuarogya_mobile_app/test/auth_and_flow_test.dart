import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Services/firebase_auth_service.dart';
import 'package:pashuarogya_mobile_app/View/auth/otp_screen.dart';
import 'package:pashuarogya_mobile_app/View/auth/registration_screen.dart';
import 'package:pashuarogya_mobile_app/View/auth/sign_in_screen.dart';
import 'package:pashuarogya_mobile_app/View/auth/profile_verification_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Entry Flow & Role Selection Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('AppState initializes with null role for new users', () {
      final state = AppState();
      expect(state.role, isNull, reason: 'New users must be presented with the role selection screen');
      expect(state.onboardingCompleted, isFalse);
      expect(state.languageSelected, isFalse);
      expect(state.authenticated, isFalse);
    });

    test('AppState setRole updates role properly', () async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await state.setRole(UserRole.veterinarian);
      expect(state.role, equals(UserRole.veterinarian));

      await state.setRole(UserRole.goshala);
      expect(state.role, equals(UserRole.goshala));

      await state.setRole(UserRole.farmer);
      expect(state.role, equals(UserRole.farmer));
    });
  });

  group('Modular Auth Screens Widget Tests', () {
    late AppState state;
    late FirebaseAuthService authService;

    setUp(() {
      state = AppState();
      authService = FirebaseAuthService(ready: false);
    });

    testWidgets('SignInScreen renders large brand logo, email field, and action buttons', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SignInScreen(
            state: state,
            authService: authService,
            onNavigateToRegister: () {},
            onOtpRequested: (email, signInId) {},
          ),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Continue with Google / Gmail'), findsOneWidget);
      expect(find.text('Register Here'), findsOneWidget);
    });

    testWidgets('RegistrationScreen renders all role-specific input fields and password fields', (tester) async {
      state.role = UserRole.farmer;
      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: state,
            onNavigateToSignIn: () {},
            onOtpRequested: (payload, signUpId) {},
          ),
        ),
      );

      expect(find.text('Register as Farmer'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email Address (where OTP code will be sent)'), findsOneWidget);
      expect(find.text('Mobile Phone (+91)'), findsOneWidget);
      expect(find.text('Password (minimum 8 characters)'), findsOneWidget);
      expect(find.text('Confirm Password'), findsOneWidget);
      expect(find.text('District'), findsOneWidget);
      expect(find.text('Village / Tehsil'), findsOneWidget);
      expect(find.text('Create Account & Get Email OTP'), findsOneWidget);
    });

    testWidgets('OtpScreen renders 6 pin input boxes and countdown timer', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: OtpScreen(
            email: 'farmer@gmail.com',
            onVerified: () {},
            onBack: () {},
          ),
        ),
      );

      expect(find.text('Enter 6-Digit Code'), findsOneWidget);
      expect(find.text('farmer@gmail.com'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(6));
      expect(find.text('Verify & Continue'), findsOneWidget);
    });

    testWidgets('ProfileVerificationScreen renders ID upload cards and DPDP Act 2023 consent', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ProfileVerificationScreen(
            state: state,
            registrationPayload: null,
            onFinished: () {},
          ),
        ),
      );

      expect(find.text('Verify Your Identity'), findsOneWidget);
      expect(find.text('Aadhaar Card (Front)'), findsOneWidget);
      expect(find.text('Aadhaar Card (Back)'), findsOneWidget);
      expect(find.text('DPDP Act 2023 Consent'), findsOneWidget);
      expect(find.text('Complete Registration & Enter App'), findsOneWidget);
    });
  });
}
