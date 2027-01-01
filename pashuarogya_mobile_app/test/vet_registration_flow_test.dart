import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Services/firebase_auth_service.dart';
import 'package:pashuarogya_mobile_app/Services/user_role_service.dart';
import 'package:pashuarogya_mobile_app/View/auth/registration_screen.dart';
import 'package:pashuarogya_mobile_app/View/auth/sign_in_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Veterinarian 3-Stage Registration & Admin Verification Gate Tests', () {
    testWidgets('Stage 1 renders personal details, password, and council dropdown', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            onNavigateToSignIn: () {},
            onOtpRequested: (payload, signUpId) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Stepper Header
      expect(find.text('1. Personal'), findsOneWidget);
      expect(find.text('2. Council & Docs'), findsOneWidget);
      expect(find.text('3. Practice & Audit'), findsOneWidget);

      // Title
      expect(find.text('Register as Veterinarian'), findsOneWidget);

      // Stage 1 Fields
      expect(find.text('Full Name (with Dr. prefix) *'), findsOneWidget);
      expect(find.text('Email Address (official council communication) *'), findsOneWidget);
      expect(find.text('Verify Email'), findsOneWidget);
      expect(find.text('Mobile Phone (+91) *'), findsOneWidget);
      expect(find.text('Password (minimum 8 characters) *'), findsOneWidget);
      expect(find.text('Confirm Password *'), findsOneWidget);
      expect(find.text('State Veterinary Council *'), findsOneWidget);
      expect(find.text('Maharashtra State Veterinary Council (MSVC)'), findsOneWidget);
      expect(find.text('Next: Council Reg & Documents'), findsOneWidget);
    });

    testWidgets('Stage 1 Email OTP Verification flow: prompts OTP modal and verifies successfully', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            onNavigateToSignIn: () {},
            onOtpRequested: (payload, signUpId) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Fill Name and Email
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. Dr. Anil Kulkarni'), 'Dr. Anil Kulkarni');
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. dr.anil@vetcare.in'), 'dr.kulkarni@vetcare.in');
      await tester.pumpAndSettle();

      // Click "Verify Email" button on the Email field
      await tester.tap(find.text('Verify Email'));
      await tester.pumpAndSettle();

      // Modal bottom sheet appears
      expect(find.text('Verify Email Address'), findsOneWidget);
      expect(find.textContaining('dr.kulkarni@vetcare.in'), findsOneWidget);
      expect(find.text('Verify OTP & Continue'), findsOneWidget);

      // Retrieve sent OTP from local storage and enter into the 6 boxes
      final prefs = await SharedPreferences.getInstance();
      final sentOtp = prefs.getString('otp_dr.kulkarni@vetcare.in') ?? '123456';
      final digitFields = find.byType(TextFormField);
      final count = digitFields.evaluate().length;
      for (int i = 0; i < 6; i++) {
        await tester.enterText(digitFields.at(count - 6 + i), sentOtp[i]);
      }
      await tester.pumpAndSettle();

      if (find.text('Verify OTP & Continue').evaluate().isNotEmpty) {
        await tester.tap(find.text('Verify OTP & Continue'));
        await tester.pumpAndSettle();
      }

      // Verified badge appears on the Email field
      expect(find.text('Verified'), findsOneWidget);
    });

    testWidgets('Unverified email blocks progression from Stage 1 to Stage 2 until 6-digit OTP is verified', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            initialEmailVerified: false,
            onNavigateToSignIn: () {},
            onOtpRequested: (payload, signUpId) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Fill Stage 1 details
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. Dr. Anil Kulkarni'), 'Dr. Sneha Patil');
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. dr.anil@vetcare.in'), 'dr.sneha@vetcare.in');
      await tester.enterText(find.widgetWithText(TextFormField, '9876543210'), '9876543210');
      await tester.enterText(find.widgetWithText(TextFormField, 'Enter secure password'), 'DoctorPass123#');
      await tester.enterText(find.widgetWithText(TextFormField, 'Re-enter your password'), 'DoctorPass123#');
      await tester.pumpAndSettle();

      // Tap Next without verifying email -> Blocked from Stage 2!
      await tester.tap(find.text('Next: Council Reg & Documents'));
      await tester.pumpAndSettle();

      expect(find.text('Please verify your email address with OTP to continue'), findsOneWidget);
      expect(find.text('Veterinary Council Registration No. *'), findsNothing);
      expect(find.text('Verify Email Address'), findsOneWidget);

      // Enter 6-digit OTP to verify
      final digitFields = find.byType(TextFormField);
      final count = digitFields.evaluate().length;
      for (int i = 0; i < 6; i++) {
        await tester.enterText(digitFields.at(count - 6 + i), '1');
      }
      await tester.pumpAndSettle();

      if (find.text('Verify OTP & Continue').evaluate().isNotEmpty) {
        await tester.tap(find.text('Verify OTP & Continue'));
        await tester.pumpAndSettle();
      }

      // Now email is verified and advances to Stage 2!
      expect(find.text('Veterinary Council Registration No. *'), findsOneWidget);
    });

    testWidgets('Stage 1 validates and advances to Stage 2 with Council Reg & Required Docs', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            initialEmailVerified: true,
            onNavigateToSignIn: () {},
            onOtpRequested: (payload, signUpId) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Attempt Next without filling -> shows error
      await tester.tap(find.text('Next: Council Reg & Documents'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your full name'), findsOneWidget);

      // Fill Stage 1
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. Dr. Anil Kulkarni'), 'Dr. Rohan Deshmukh');
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. dr.anil@vetcare.in'), 'dr.rohan@vetcare.in');
      await tester.enterText(find.widgetWithText(TextFormField, '9876543210'), '9822455123');
      await tester.enterText(find.widgetWithText(TextFormField, 'Enter secure password'), 'VetPass2026#');
      await tester.enterText(find.widgetWithText(TextFormField, 'Re-enter your password'), 'VetPass2026#');
      await tester.pumpAndSettle();

      // Click Next: Advances directly to Stage 2 since initialEmailVerified is true
      await tester.tap(find.text('Next: Council Reg & Documents'));
      await tester.pumpAndSettle();

      // Stage 2 must now be visible
      expect(find.text('Veterinary Council Registration No. *'), findsOneWidget);
      expect(find.text('Primary Veterinary Qualification *'), findsOneWidget);
      expect(find.text('B.V.Sc & A.H.'), findsOneWidget);
      expect(find.textContaining('Required Veterinary Verification Documents'), findsOneWidget);
      expect(find.textContaining('Veterinary Council Certificate / License'), findsOneWidget);
      expect(find.textContaining('B.V.Sc & A.H. Degree Certificate / Transcript'), findsOneWidget);
      expect(find.textContaining('Government Identity Proof (Aadhaar / PAN)'), findsOneWidget);
      expect(find.text('Next: Practice & Audit'), findsOneWidget);
    });

    testWidgets('Stage 2 advances to Stage 3 with Practice Type, Clinic, Emergency toggles and VCI declaration', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            initialEmailVerified: true,
            onNavigateToSignIn: () {},
            onOtpRequested: (payload, signUpId) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Fill Stage 1
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. Dr. Anil Kulkarni'), 'Dr. Rohan Deshmukh');
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. dr.anil@vetcare.in'), 'dr.rohan@vetcare.in');
      await tester.enterText(find.widgetWithText(TextFormField, '9876543210'), '9822455123');
      await tester.enterText(find.widgetWithText(TextFormField, 'Enter secure password'), 'VetPass2026#');
      await tester.enterText(find.widgetWithText(TextFormField, 'Re-enter your password'), 'VetPass2026#');
      await tester.tap(find.text('Next: Council Reg & Documents'));
      await tester.pumpAndSettle();

      // Fill Stage 2 Council Reg No
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. MSVC-2019-0842 / VCI-012948'), 'MSVC-2021-9984');
      await tester.pumpAndSettle();

      // Attempt Next to Stage 3 without uploading documents -> BLOCKED
      await tester.tap(find.text('Next: Practice & Audit'));
      await tester.pumpAndSettle();
      expect(find.text('Please upload your Veterinary Council Certificate / License'), findsOneWidget);
      expect(find.text('Practice Category / Appointment *'), findsNothing);

      // Upload Council Certificate via gallery selector
      final uploadButtons = find.widgetWithText(OutlinedButton, 'Upload');
      expect(uploadButtons, findsNWidgets(3));

      await tester.tap(uploadButtons.first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose Document from Gallery'));
      await tester.pumpAndSettle();

      // Council cert is now attached, try Next -> still prompts for Degree cert!
      await tester.tap(find.text('Next: Practice & Audit'));
      await tester.pumpAndSettle();
      expect(find.text('Please upload your B.V.Sc & A.H. Degree Certificate / Transcript'), findsOneWidget);

      // Attach remaining documents (Degree and Government ID)
      for (var i = 0; i < 2; i++) {
        final remainingUploads = find.widgetWithText(OutlinedButton, 'Upload');
        await tester.tap(remainingUploads.first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Choose Document from Gallery'));
        await tester.pumpAndSettle();
      }

      // Now all 3 documents are attached, click Next -> succeeds into Stage 3!
      await tester.tap(find.text('Next: Practice & Audit'));
      await tester.pumpAndSettle();

      // Stage 3 Verification Fields
      expect(find.text('Practice Category / Appointment *'), findsOneWidget);
      expect(find.text('Government Livestock Development Officer (LDO)'), findsOneWidget);
      expect(find.text('Clinic / Hospital / Dispensary Name *'), findsOneWidget);
      expect(find.text('Complete Physical Practice Address & Pin Code *'), findsOneWidget);
      expect(find.text('24x7 Livestock Emergency Farm Visits'), findsOneWidget);
      expect(find.text('Teleconsultation & Video Prescriptions'), findsOneWidget);
      expect(find.text('Statutory VCI & Council Declaration'), findsOneWidget);
      expect(find.text('Submit for Admin Verification'), findsOneWidget);
    });

    testWidgets('Stage 3 Submission shows Image 3 (Verification Under Review) and transitions to Image 4 (Verified) on demo approval with Continue to Sign In', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);

      final sampleCert = XFile.fromData(Uint8List(0), name: 'MSVC_Council_Certificate.jpg');
      final sampleDegree = XFile.fromData(Uint8List(0), name: 'BVSc_Degree_Certificate.pdf');
      final sampleId = XFile.fromData(Uint8List(0), name: 'Aadhaar_Card.jpg');

      bool navigatedToSignIn = false;

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            initialCouncilCert: sampleCert,
            initialDegreeCert: sampleDegree,
            initialIdProof: sampleId,
            initialEmailVerified: true,
            onNavigateToSignIn: () {
              navigatedToSignIn = true;
            },
            onOtpRequested: (payload, signUpId) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Fill Stage 1
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. Dr. Anil Kulkarni'), 'Dr. Anil Kulkarni');
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. dr.anil@vetcare.in'), 'dr.kulkarni@vetcare.in');
      await tester.enterText(find.widgetWithText(TextFormField, '9876543210'), '9876543210');
      await tester.enterText(find.widgetWithText(TextFormField, 'Enter secure password'), 'DoctorPass123#');
      await tester.enterText(find.widgetWithText(TextFormField, 'Re-enter your password'), 'DoctorPass123#');
      await tester.tap(find.text('Next: Council Reg & Documents'));
      await tester.pumpAndSettle();

      // Fill Stage 2
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. MSVC-2019-0842 / VCI-012948'), 'MSVC-2018-8421');
      await tester.tap(find.text('Next: Practice & Audit'));
      await tester.pumpAndSettle();

      // Fill Stage 3 & Submit
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. Pashu Seva Veterinary Dispensary'), 'Khed Taluka Veterinary Dispensary');
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. Near Taluka Market Yard, Khed, Pune - 410501'), 'Khed Main Road, Pune 410501');
      await tester.ensureVisible(find.text('Submit for Admin Verification'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Submit for Admin Verification'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();

      // Image 3: Verification Under Review screen appears
      expect(find.text('Verification Under Review'), findsOneWidget);
      expect(find.textContaining('Your application has been'), findsOneWidget);
      expect(find.textContaining('submitted successfully.'), findsOneWidget);
      expect(find.text('View Submitted Documents'), findsOneWidget);
      expect(find.text('Usually takes 24-48 hours'), findsOneWidget);
      expect(find.text('Return to Sign In'), findsOneWidget);

      // Verify that doctor login credentials were saved in dedicated vault
      final roleService = UserRoleService();
      final isPasswordValid = await roleService.verifyVeterinarianPassword('dr.kulkarni@vetcare.in', 'DoctorPass123#');
      expect(isPasswordValid, isTrue);

      // Test "View Submitted Documents" modal
      await tester.tap(find.text('View Submitted Documents'));
      await tester.pumpAndSettle();
      expect(find.text('Submitted Application Documents'), findsOneWidget);
      expect(find.textContaining('MSVC-2018-8421'), findsOneWidget);
      expect(find.text('Veterinary Council Certificate / License'), findsOneWidget);
      expect(find.text('B.V.Sc & A.H. Degree Certificate / Transcript'), findsOneWidget);
      expect(find.text('Government Identity Proof (Aadhaar / PAN)'), findsOneWidget);

      // Close modal
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Tap "Return to Sign In"
      await tester.tap(find.text('Return to Sign In'));
      await tester.pumpAndSettle();
      expect(navigatedToSignIn, isTrue);

      // Simulate administrative review approval
      await roleService.setVeterinarianApproval('dr.kulkarni@vetcare.in', true);

      // Verify SignInScreen starts blank (no autofill) and signs in after manual entry
      await tester.pumpWidget(
        MaterialApp(
          home: SignInScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            onNavigateToRegister: () {},
            onOtpRequested: (payload, signUpId) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextFormField, 'dr.kulkarni@vetcare.in'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'DoctorPass123#'), findsNothing);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'name@gmail.com'),
        'dr.kulkarni@vetcare.in',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter your password'),
        'DoctorPass123#',
      );
      await tester.pumpAndSettle();

      // Tap Sign In
      await tester.tap(find.text('Sign In'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Successfully signed in as Veterinarian!
      expect(appState.authenticated, isTrue);
      expect(appState.role, UserRole.veterinarian);
    });

    testWidgets('Stage 2 Skip for now button immediately completes registration, approves vet, and logs in', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            initialEmailVerified: true,
            onNavigateToSignIn: () {},
            onOtpRequested: (payload, signUpId) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Stage 1: fill details
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. Dr. Anil Kulkarni'), 'Dr. Rahul Sharma');
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. dr.anil@vetcare.in'), 'dr.rahul@vetcare.in');
      await tester.enterText(find.widgetWithText(TextFormField, '9876543210'), '9876543210');
      await tester.enterText(find.widgetWithText(TextFormField, 'Enter secure password'), 'RahulPass123#');
      await tester.enterText(find.widgetWithText(TextFormField, 'Re-enter your password'), 'RahulPass123#');
      await tester.pumpAndSettle();

      // Next to Stage 2
      await tester.tap(find.text('Next: Council Reg & Documents'));
      await tester.pumpAndSettle();

      // Now on Stage 2: Verify "Skip for now" button exists and tap it
      expect(find.text('Skip for now (Complete registration & enter app)'), findsOneWidget);
      await tester.tap(find.text('Skip for now (Complete registration & enter app)'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // AppState should now be authenticated as veterinarian!
      expect(appState.authenticated, isTrue);
      expect(appState.role, UserRole.veterinarian);

      // Verify approval was automatically set so they can also log in without blockade
      final isApproved = await UserRoleService().isVeterinarianApproved('dr.rahul@vetcare.in');
      expect(isApproved, isTrue);
    });

    testWidgets('Stage 2 header has zero overflow on small width (320px)', (tester) async {
      tester.view.physicalSize = const Size(320, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            initialEmailVerified: true,
            onNavigateToSignIn: () {},
            onOtpRequested: (payload, signUpId) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Fill Stage 1
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. Dr. Anil Kulkarni'), 'Dr. Anil');
      await tester.enterText(find.widgetWithText(TextFormField, 'e.g. dr.anil@vetcare.in'), 'dr.anil@vetcare.in');
      await tester.enterText(find.widgetWithText(TextFormField, '9876543210'), '9876543210');
      await tester.enterText(find.widgetWithText(TextFormField, 'Enter secure password'), 'DoctorPass123#');
      await tester.enterText(find.widgetWithText(TextFormField, 'Re-enter your password'), 'DoctorPass123#');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next: Council Reg & Documents'));
      await tester.pumpAndSettle();

      // On Stage 2: Verify the header renders without any RenderFlex overflow exceptions!
      expect(find.text('Required Veterinary Verification Documents *'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
