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
    UserRoleService().clearMemoryCachesForTesting();
  });

  group('Goshala 3-Stage Document Registration & Admin Approval Gate Tests', () {
    testWidgets('Stage 1 renders 3-stage stepper, Goshala fields, and gates progression on Email OTP', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(UserRole.goshala);

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            onNavigateToSignIn: () {},
            onOtpRequested: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 3-Stage Stepper Header
      expect(find.text('Register as Goshala'), findsOneWidget);
      expect(find.text('1. Goshala Info'), findsOneWidget);
      expect(find.text('2. Trust & Docs'), findsOneWidget);
      expect(find.text('3. Shelter & Audit'), findsOneWidget);

      // Required Stage 1 fields
      expect(find.text('Goshala / Shelter Name *'), findsOneWidget);
      expect(find.text('Authorized Trustee / Caretaker Full Name *'), findsOneWidget);
      expect(find.text('Official Email Address (trust communication) *'), findsOneWidget);
      expect(find.text('Verify Email'), findsOneWidget);
      expect(find.text('Goshala Registration Authority / Board *'), findsOneWidget);
      expect(find.text('Maharashtra Gau Seva Ayog (MGSA)'), findsOneWidget);

      // Fill Stage 1 without verifying email
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Shree Kamdhenu Goshala Trust'),
        'Shree Kamdhenu Goshala Trust',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Rajeshwar Deshmukh'),
        'Rajeshwar Deshmukh',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. contact@kamdhenugoshala.org'),
        'trust@kamdhenu.org',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '9876543210'),
        '9822334455',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter secure password'),
        'GoshalaPass2026#',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter your password'),
        'GoshalaPass2026#',
      );
      await tester.pumpAndSettle();

      // Tapping Next without verifying email opens OTP modal and blocks Stage 2
      await tester.tap(find.text('Next: Trust Reg & Documents'));
      await tester.pumpAndSettle();

      expect(find.text('Verify Email Address'), findsOneWidget);
      expect(find.text('Goshala / Trust Registration No. *'), findsNothing);

      // Complete 6-digit OTP verification
      final prefs = await SharedPreferences.getInstance();
      final sentOtp = prefs.getString('otp_trust@kamdhenu.org') ?? '123456';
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

      // Now automatically advanced to Stage 2!
      expect(find.text('Goshala / Trust Registration No. *'), findsOneWidget);
    });

    testWidgets('Stage 2 requires all 3 mandatory Goshala documents with NO Skip bypass before advancing to Stage 3', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(UserRole.goshala);

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            initialEmailVerified: true,
            onNavigateToSignIn: () {},
            onOtpRequested: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Complete Stage 1
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Shree Kamdhenu Goshala Trust'),
        'Shree Nandini Goshala',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Rajeshwar Deshmukh'),
        'Prakash Joshi',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. contact@kamdhenugoshala.org'),
        'nandini@shelter.org',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '9876543210'),
        '9811223344',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter secure password'),
        'NandiniPass2026#',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter your password'),
        'NandiniPass2026#',
      );
      await tester.tap(find.text('Next: Trust Reg & Documents'));
      await tester.pumpAndSettle();

      // Verify Stage 2 required docs and NO skip bypass
      expect(find.text('Required Goshala Verification Documents *'), findsOneWidget);
      expect(find.text('Goshala / Trust Registration Certificate'), findsOneWidget);
      expect(find.text('AWBI / Municipal NOC & Land Proof'), findsOneWidget);
      expect(find.text('Authorized Trustee Government ID Proof (Aadhaar / PAN)'), findsOneWidget);
      expect(find.textContaining('Skip for now'), findsNothing);

      // Enter Reg No, attempt Next without uploading docs -> BLOCKED
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. MGSA-2021-0482 / AWBI-MH-1042'),
        'MGSA-2022-4510',
      );
      await tester.tap(find.text('Next: Shelter & Audit'));
      await tester.pumpAndSettle();

      expect(
        find.text('Please upload your Goshala / Trust Registration Certificate'),
        findsOneWidget,
      );
      expect(find.text('Total Shelter Capacity *'), findsNothing);

      // Upload all 3 documents via gallery option
      final uploadButtons = find.widgetWithText(OutlinedButton, 'Upload');
      expect(uploadButtons, findsNWidgets(3));
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.widgetWithText(OutlinedButton, 'Upload').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Choose Document from Gallery'));
        await tester.pumpAndSettle();
      }

      // Now Next succeeds into Stage 3
      await tester.tap(find.text('Next: Shelter & Audit'));
      await tester.pumpAndSettle();

      expect(find.text('Total Shelter Capacity *'), findsOneWidget);
      expect(find.text('Complete Physical Goshala Address & Pin Code *'), findsOneWidget);
      expect(find.text('Statutory Goshala & Animal Welfare Declaration'), findsOneWidget);
      expect(find.text('Submit for Admin Verification'), findsOneWidget);
      expect(find.textContaining('Skip for now'), findsNothing);
    });

    testWidgets('Full 3-stage Goshala submission blocks login until Admin approves documents, then allows Sign In with real Goshala name', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(UserRole.goshala);

      final sampleTrustCert = XFile.fromData(Uint8List(0), name: 'MGSA_Trust_Cert.jpg');
      final sampleLandNoc = XFile.fromData(Uint8List(0), name: 'AWBI_NOC_Land.pdf');
      final sampleTrusteeId = XFile.fromData(Uint8List(0), name: 'Trustee_Aadhaar.jpg');
      bool navigatedToSignIn = false;

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            initialEmailVerified: true,
            initialGoshalaTrustCert: sampleTrustCert,
            initialGoshalaLandNoc: sampleLandNoc,
            initialGoshalaTrusteeId: sampleTrusteeId,
            onNavigateToSignIn: () => navigatedToSignIn = true,
            onOtpRequested: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Stage 1
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Shree Kamdhenu Goshala Trust'),
        'Shree Kamdhenu Goshala Trust',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Rajeshwar Deshmukh'),
        'Rajeshwar Deshmukh',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. contact@kamdhenugoshala.org'),
        'admin.check@kamdhenu.org',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '9876543210'),
        '9876543210',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter secure password'),
        'ShelterPass2026#',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter your password'),
        'ShelterPass2026#',
      );
      await tester.tap(find.text('Next: Trust Reg & Documents'));
      await tester.pumpAndSettle();

      // Stage 2
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. MGSA-2021-0482 / AWBI-MH-1042'),
        'MGSA-2024-8821',
      );
      await tester.tap(find.text('Next: Shelter & Audit'));
      await tester.pumpAndSettle();

      // Stage 3
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. 150'),
        '180',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Survey No. 42, Alandi Road, Khed, Pune - 410501'),
        'Survey No. 42, Alandi Road, Khed, Pune - 410501',
      );
      await tester.ensureVisible(find.text('Submit for Admin Verification'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Submit for Admin Verification'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      await tester.pump();

      // Post-submission Verification Under Review screen appears
      expect(find.text('Verification Under Review'), findsOneWidget);
      expect(find.text('View Submitted Documents'), findsOneWidget);
      expect(find.text('Return to Sign In'), findsOneWidget);
      expect(appState.authenticated, isFalse);

      // Verify credentials saved in Goshala vault & NOT yet approved
      final roleService = UserRoleService();
      expect(
        await roleService.verifyGoshalaPassword('admin.check@kamdhenu.org', 'ShelterPass2026#'),
        isTrue,
      );
      expect(
        await roleService.isGoshalaApproved('admin.check@kamdhenu.org'),
        isFalse,
      );

      // Inspect Submitted Goshala Documents modal
      await tester.tap(find.text('View Submitted Documents'));
      await tester.pumpAndSettle();
      expect(find.text('Submitted Goshala Documents'), findsOneWidget);
      expect(find.text('Shree Kamdhenu Goshala Trust'), findsOneWidget);
      expect(find.textContaining('MGSA-2024-8821'), findsOneWidget);
      expect(find.text('Goshala / Trust Registration Certificate'), findsOneWidget);
      expect(find.text('AWBI / Municipal NOC & Land Proof'), findsOneWidget);
      expect(find.text('Authorized Trustee Government ID Proof (Aadhaar / PAN)'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Return to Sign In
      await tester.tap(find.text('Return to Sign In'));
      await tester.pumpAndSettle();
      expect(navigatedToSignIn, isTrue);

      // Mount SignInScreen for Goshala — verify fields start blank (no autofill)
      await tester.pumpWidget(
        MaterialApp(
          home: SignInScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            onNavigateToRegister: () {},
            onOtpRequested: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextFormField, 'admin.check@kamdhenu.org'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'ShelterPass2026#'), findsNothing);

      // User enters credentials manually
      await tester.enterText(
        find.widgetWithText(TextFormField, 'name@gmail.com'),
        'admin.check@kamdhenu.org',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter your password'),
        'ShelterPass2026#',
      );
      await tester.pumpAndSettle();

      // Attempt Sign In BEFORE admin approval -> BLOCKED by admin verification gate!
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Goshala Pending Admin Verification'), findsOneWidget);
      expect(appState.authenticated, isFalse);

      // Close pending dialog and simulate admin approval
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await roleService.setGoshalaApproval('admin.check@kamdhenu.org', true);

      // Now Sign In SUCCEEDS and enters app as Goshala with real Goshala name!
      await tester.tap(find.text('Sign In'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(appState.authenticated, isTrue);
      expect(appState.role, UserRole.goshala);
      expect(appState.displayName, 'Shree Kamdhenu Goshala Trust');
    });

    testWidgets('Goshala 3-stage layout has zero overflow on compact 320px width', (tester) async {
      tester.view.physicalSize = const Size(320, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(UserRole.goshala);

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            initialEmailVerified: true,
            onNavigateToSignIn: () {},
            onOtpRequested: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Shree Kamdhenu Goshala Trust'),
        'Kamdhenu Trust',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Rajeshwar Deshmukh'),
        'Rajeshwar',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. contact@kamdhenugoshala.org'),
        'compact@kamdhenu.org',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '9876543210'),
        '9876543210',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter secure password'),
        'CompactPass123#',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter your password'),
        'CompactPass123#',
      );
      await tester.tap(find.text('Next: Trust Reg & Documents'));
      await tester.pumpAndSettle();

      expect(find.text('Required Goshala Verification Documents *'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Next buttons scroll cleanly back to top of Stage 2 & Stage 3 and Stage 3 toggles render crisp white thumbs on green track', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final appState = AppState();
      await appState.setRole(UserRole.goshala);

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            initialEmailVerified: true,
            initialGoshalaTrustCert: XFile.fromData(Uint8List(0), name: 'trust.jpg'),
            initialGoshalaLandNoc: XFile.fromData(Uint8List(0), name: 'noc.pdf'),
            initialGoshalaTrusteeId: XFile.fromData(Uint8List(0), name: 'id.jpg'),
            onNavigateToSignIn: () {},
            onOtpRequested: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Fill Stage 1 and scroll down to tap Next
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Shree Kamdhenu Goshala Trust'),
        'Shree Ram Goshala',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Rajeshwar Deshmukh'),
        'Jayesh Nanaware',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. contact@kamdhenugoshala.org'),
        'scroll.test@goshala.org',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '9876543210'),
        '9921096646',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter secure password'),
        'Pass@1234',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter your password'),
        'Pass@1234',
      );

      final stage1Next = find.text('Next: Trust Reg & Documents');
      await tester.ensureVisible(stage1Next);
      await tester.pumpAndSettle();

      final scrollViewBeforeStage2 = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView).first,
      );
      expect(scrollViewBeforeStage2.controller!.offset, greaterThan(0));

      // Tap Next -> Stage 2 must scroll back to top (offset == 0)
      await tester.tap(stage1Next);
      await tester.pumpAndSettle();
      expect(scrollViewBeforeStage2.controller!.offset, equals(0.0));

      // Fill Stage 2 Reg No and scroll down to tap Next to Stage 3
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. MGSA-2021-0482 / AWBI-MH-1042'),
        'MGSA-2026-1001',
      );
      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      final stage2Next = find.text('Next: Shelter & Audit');
      await tester.ensureVisible(stage2Next);
      await tester.pumpAndSettle();
      expect(scrollViewBeforeStage2.controller!.offset, greaterThan(0));

      // Tap Next -> Stage 3 must scroll back to top (offset == 0)
      await tester.tap(stage2Next);
      await tester.pumpAndSettle();
      expect(scrollViewBeforeStage2.controller!.offset, equals(0.0));

      // Verify all 3 Stage 3 Switch widgets render crisp white thumbs over green tracks
      final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
      expect(switches.length, 3);
      for (final sw in switches) {
        expect(sw.thumbColor?.resolve({WidgetState.selected}), Colors.white);
        expect(sw.thumbColor?.resolve({}), Colors.white);
        expect(sw.trackColor?.resolve({WidgetState.selected}), isNot(Colors.white));
      }
    });
  });
}
