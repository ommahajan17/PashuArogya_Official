import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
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

  group('UserRole & UserRoleService Authorization Tests', () {
    test('UserRole enum contains all 4 roles including medicalStore', () {
      expect(UserRole.values, contains(UserRole.farmer));
      expect(UserRole.values, contains(UserRole.veterinarian));
      expect(UserRole.values, contains(UserRole.goshala));
      expect(UserRole.values, contains(UserRole.medicalStore));

      expect(UserRole.medicalStore.label, equals('Medical Store'));
      expect(UserRole.farmer.label, equals('Farmer'));
      expect(UserRole.veterinarian.label, equals('Veterinarian'));
      expect(UserRole.goshala.label, equals('Goshala'));
    });

    test('Pre-seeded farmer email resolves strictly to Farmer', () async {
      final roleService = UserRoleService();
      final role = await roleService.getRegisteredRole('jayeshdnanaware@gmail.com');
      expect(role, equals(UserRole.farmer));

      final rameshRole = await roleService.getRegisteredRole('ramesh.patil@kisan.in');
      expect(rameshRole, equals(UserRole.farmer));
    });

    test('Pre-seeded vet doctor email resolves strictly to Veterinarian', () async {
      final roleService = UserRoleService();
      final role = await roleService.getRegisteredRole('dr.priya.vet@pashuarogya.gov.in');
      expect(role, equals(UserRole.veterinarian));
    });

    test('Pre-seeded goshala email resolves strictly to Goshala', () async {
      final roleService = UserRoleService();
      final role = await roleService.getRegisteredRole('goshala@pashuarogya.in');
      expect(role, equals(UserRole.goshala));
    });

    test('Pre-seeded medical store email resolves strictly to Medical Store', () async {
      final roleService = UserRoleService();
      final role = await roleService.getRegisteredRole('pashucare.pharmacy@gmail.com');
      expect(role, equals(UserRole.medicalStore));
    });

    test('Farmer credentials entering Veterinarian portal are DENIED', () async {
      final roleService = UserRoleService();
      final result = await roleService.validateAuthorization(
        email: 'jayeshdnanaware@gmail.com',
        targetPortalRole: UserRole.veterinarian,
      );

      expect(result.isAuthorized, isFalse);
      expect(result.registeredRole, equals(UserRole.farmer));
      expect(result.targetRole, equals(UserRole.veterinarian));
      expect(result.errorMessage, contains('registered as a Farmer'));
      expect(result.errorMessage, contains('cannot sign in to the Veterinarian portal'));
    });

    test('Farmer credentials entering Goshala portal are DENIED', () async {
      final roleService = UserRoleService();
      final result = await roleService.validateAuthorization(
        email: 'jayeshdnanaware@gmail.com',
        targetPortalRole: UserRole.goshala,
      );

      expect(result.isAuthorized, isFalse);
      expect(result.registeredRole, equals(UserRole.farmer));
      expect(result.targetRole, equals(UserRole.goshala));
      expect(result.errorMessage, contains('registered as a Farmer'));
      expect(result.errorMessage, contains('cannot sign in to the Goshala portal'));
    });

    test('Farmer credentials entering Medical Store portal are DENIED', () async {
      final roleService = UserRoleService();
      final result = await roleService.validateAuthorization(
        email: 'jayeshdnanaware@gmail.com',
        targetPortalRole: UserRole.medicalStore,
      );

      expect(result.isAuthorized, isFalse);
      expect(result.registeredRole, equals(UserRole.farmer));
      expect(result.targetRole, equals(UserRole.medicalStore));
      expect(result.errorMessage, contains('registered as a Farmer'));
      expect(result.errorMessage, contains('cannot sign in to the Medical Store portal'));
    });

    test('Farmer credentials entering Farmer portal are ALLOWED', () async {
      final roleService = UserRoleService();
      final result = await roleService.validateAuthorization(
        email: 'jayeshdnanaware@gmail.com',
        targetPortalRole: UserRole.farmer,
      );

      expect(result.isAuthorized, isTrue);
      expect(result.registeredRole, equals(UserRole.farmer));
      expect(result.errorMessage, isNull);
    });

    test('Veterinarian credentials entering Farmer and Goshala portals are DENIED', () async {
      final roleService = UserRoleService();

      final farmerResult = await roleService.validateAuthorization(
        email: 'dr.priya.vet@pashuarogya.gov.in',
        targetPortalRole: UserRole.farmer,
      );
      expect(farmerResult.isAuthorized, isFalse);
      expect(farmerResult.registeredRole, equals(UserRole.veterinarian));
      expect(farmerResult.targetRole, equals(UserRole.farmer));
      expect(farmerResult.errorMessage, contains('registered as a Veterinarian'));

      final goshalaResult = await roleService.validateAuthorization(
        email: 'dr.priya.vet@pashuarogya.gov.in',
        targetPortalRole: UserRole.goshala,
      );
      expect(goshalaResult.isAuthorized, isFalse);
      expect(goshalaResult.registeredRole, equals(UserRole.veterinarian));
      expect(goshalaResult.targetRole, equals(UserRole.goshala));
      expect(goshalaResult.errorMessage, contains('registered as a Veterinarian'));
    });

    test('Goshala credentials entering Farmer and Veterinarian portals are DENIED', () async {
      final roleService = UserRoleService();

      final farmerResult = await roleService.validateAuthorization(
        email: 'goshala@pashuarogya.in',
        targetPortalRole: UserRole.farmer,
      );
      expect(farmerResult.isAuthorized, isFalse);
      expect(farmerResult.registeredRole, equals(UserRole.goshala));
      expect(farmerResult.targetRole, equals(UserRole.farmer));
      expect(farmerResult.errorMessage, contains('registered as a Goshala'));

      final vetResult = await roleService.validateAuthorization(
        email: 'goshala@pashuarogya.in',
        targetPortalRole: UserRole.veterinarian,
      );
      expect(vetResult.isAuthorized, isFalse);
      expect(vetResult.registeredRole, equals(UserRole.goshala));
      expect(vetResult.targetRole, equals(UserRole.veterinarian));
      expect(vetResult.errorMessage, contains('registered as a Goshala'));
    });

    test('Dynamic registration persists immutable role and blocks all cross-portal attempts & overwrites', () async {
      final roleService = UserRoleService();
      const newFarmerEmail = 'new.dairy.farmer@gmail.com';

      // Register as farmer
      expect(await roleService.registerRole(newFarmerEmail, UserRole.farmer), isTrue);

      // Attempting to overwrite role to Veterinarian or Goshala must be rejected!
      expect(await roleService.registerRole(newFarmerEmail, UserRole.veterinarian), isFalse);
      expect(await roleService.registerRole(newFarmerEmail, UserRole.goshala), isFalse);
      expect(await roleService.registerRole('  NEW.DAIRY.FARMER@GMAIL.COM  ', UserRole.goshala), isFalse);

      // Vault helpers must also refuse to pollute an email already bound to Farmer
      expect(
        await roleService.saveVeterinarianLogin(
          email: newFarmerEmail,
          password: 'Password123#',
          doctorDetails: {'doctor_name': 'Dr. Fake'},
        ),
        isFalse,
      );
      expect(
        await roleService.saveGoshalaLogin(
          email: newFarmerEmail,
          password: 'Password123#',
          goshalaDetails: {'goshala_name': 'Fake Shelter'},
        ),
        isFalse,
      );

      // Clear memory cache to verify SharedPreferences primary key still holds Farmer
      roleService.clearMemoryCachesForTesting();
      final role = await roleService.getRegisteredRole(newFarmerEmail);
      expect(role, equals(UserRole.farmer));

      // Attempt login to Vet portal -> BLOCKED
      final vetAttempt = await roleService.validateAuthorization(
        email: newFarmerEmail,
        targetPortalRole: UserRole.veterinarian,
      );
      expect(vetAttempt.isAuthorized, isFalse);

      // Attempt login to Goshala portal -> BLOCKED
      final goshalaAttempt = await roleService.validateAuthorization(
        email: newFarmerEmail,
        targetPortalRole: UserRole.goshala,
      );
      expect(goshalaAttempt.isAuthorized, isFalse);

      // Attempt login to Medical Store portal -> BLOCKED
      final medAttempt = await roleService.validateAuthorization(
        email: newFarmerEmail,
        targetPortalRole: UserRole.medicalStore,
      );
      expect(medAttempt.isAuthorized, isFalse);

      // Attempt login to Farmer portal -> GRANTED
      final farmerAttempt = await roleService.validateAuthorization(
        email: newFarmerEmail,
        targetPortalRole: UserRole.farmer,
      );
      expect(farmerAttempt.isAuthorized, isTrue);
    });

    test('Dynamic Vet & Goshala emails cannot be reused on any other role (case-insensitive)', () async {
      final roleService = UserRoleService();
      const vetEmail = 'clinic.owner@example.org';
      const goshalaEmail = 'seva.trust@example.org';

      expect(await roleService.registerRole(vetEmail, UserRole.veterinarian), isTrue);
      expect(await roleService.registerRole(goshalaEmail, UserRole.goshala), isTrue);

      // Vet blocked on Farmer & Goshala
      expect(
        (await roleService.validateAuthorization(
          email: 'CLINIC.OWNER@EXAMPLE.ORG',
          targetPortalRole: UserRole.farmer,
        )).isAuthorized,
        isFalse,
      );
      expect(
        (await roleService.validateAuthorization(
          email: vetEmail,
          targetPortalRole: UserRole.goshala,
        )).isAuthorized,
        isFalse,
      );
      expect(await roleService.registerRole(vetEmail, UserRole.farmer), isFalse);
      expect(await roleService.registerRole(vetEmail, UserRole.goshala), isFalse);

      // Goshala blocked on Farmer & Vet
      expect(
        (await roleService.validateAuthorization(
          email: '  Seva.Trust@Example.Org ',
          targetPortalRole: UserRole.farmer,
        )).isAuthorized,
        isFalse,
      );
      expect(
        (await roleService.validateAuthorization(
          email: goshalaEmail,
          targetPortalRole: UserRole.veterinarian,
        )).isAuthorized,
        isFalse,
      );
      expect(await roleService.registerRole(goshalaEmail, UserRole.farmer), isFalse);
      expect(await roleService.registerRole(goshalaEmail, UserRole.veterinarian), isFalse);
    });

    test('AppState.signOut binds active email to its role so user cannot re-login under another role', () async {
      final appState = AppState();
      await appState.setRole(UserRole.farmer);
      await appState.loginWithEmail('session.farmer@example.com');
      await appState.signOut();

      final roleService = UserRoleService();
      roleService.clearMemoryCachesForTesting();
      expect(await roleService.getRegisteredRole('session.farmer@example.com'), equals(UserRole.farmer));
      expect(
        (await roleService.validateAuthorization(
          email: 'session.farmer@example.com',
          targetPortalRole: UserRole.veterinarian,
        )).isAuthorized,
        isFalse,
      );
      expect(
        (await roleService.validateAuthorization(
          email: 'session.farmer@example.com',
          targetPortalRole: UserRole.goshala,
        )).isAuthorized,
        isFalse,
      );
    });

    test('AppState clearRole clears role and notifies listeners', () async {
      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);
      expect(appState.role, equals(UserRole.veterinarian));

      bool notified = false;
      appState.addListener(() => notified = true);

      await appState.clearRole();
      expect(appState.role, isNull);
      expect(notified, isTrue);
    });
  });

  group('Cross-Role UI Isolation Widget Tests (SignIn & Registration)', () {
    Future<void> expectSignInBlocked({
      required WidgetTester tester,
      required String email,
      required UserRole attemptedPortal,
      required UserRole expectedRegisteredRole,
    }) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final appState = AppState();
      await appState.setRole(attemptedPortal);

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

      await tester.enterText(
        find.widgetWithText(TextFormField, 'name@gmail.com'),
        email,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter your password'),
        'Password123#',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Access Restricted'), findsOneWidget);
      expect(find.text('Switch to ${expectedRegisteredRole.label}'), findsOneWidget);
      expect(appState.authenticated, isFalse);
    }

    testWidgets('Farmer email is blocked on Veterinarian Sign-In portal', (tester) async {
      await UserRoleService().registerRole('farmer.only@example.com', UserRole.farmer);
      await expectSignInBlocked(
        tester: tester,
        email: 'farmer.only@example.com',
        attemptedPortal: UserRole.veterinarian,
        expectedRegisteredRole: UserRole.farmer,
      );
    });

    testWidgets('Farmer email is blocked on Goshala Sign-In portal', (tester) async {
      await UserRoleService().registerRole('farmer.only@example.com', UserRole.farmer);
      await expectSignInBlocked(
        tester: tester,
        email: 'farmer.only@example.com',
        attemptedPortal: UserRole.goshala,
        expectedRegisteredRole: UserRole.farmer,
      );
    });

    testWidgets('Veterinarian email is blocked on Farmer Sign-In portal', (tester) async {
      await UserRoleService().registerRole('vet.only@example.com', UserRole.veterinarian);
      await expectSignInBlocked(
        tester: tester,
        email: 'vet.only@example.com',
        attemptedPortal: UserRole.farmer,
        expectedRegisteredRole: UserRole.veterinarian,
      );
    });

    testWidgets('Veterinarian email is blocked on Goshala Sign-In portal', (tester) async {
      await UserRoleService().registerRole('vet.only@example.com', UserRole.veterinarian);
      await expectSignInBlocked(
        tester: tester,
        email: 'vet.only@example.com',
        attemptedPortal: UserRole.goshala,
        expectedRegisteredRole: UserRole.veterinarian,
      );
    });

    testWidgets('Goshala email is blocked on Farmer Sign-In portal', (tester) async {
      await UserRoleService().registerRole('shelter.only@example.com', UserRole.goshala);
      await expectSignInBlocked(
        tester: tester,
        email: 'shelter.only@example.com',
        attemptedPortal: UserRole.farmer,
        expectedRegisteredRole: UserRole.goshala,
      );
    });

    testWidgets('Goshala email is blocked on Veterinarian Sign-In portal', (tester) async {
      await UserRoleService().registerRole('shelter.only@example.com', UserRole.goshala);
      await expectSignInBlocked(
        tester: tester,
        email: 'shelter.only@example.com',
        attemptedPortal: UserRole.veterinarian,
        expectedRegisteredRole: UserRole.goshala,
      );
    });

    testWidgets('Farmer email is blocked from registering as Goshala and keeps Farmer role', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await UserRoleService().registerRole('kisan.existing@example.com', UserRole.farmer);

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

      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Shree Kamdhenu Goshala Trust'),
        'Shree Ram Goshala',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Rajeshwar Deshmukh'),
        'Ramesh Patil',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. contact@kamdhenugoshala.org'),
        'kisan.existing@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '9876543210'),
        '9876543210',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter secure password'),
        'Pass@1234',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter your password'),
        'Pass@1234',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next: Trust Reg & Documents'));
      await tester.pumpAndSettle();

      expect(find.text('Access Restricted'), findsOneWidget);
      expect(find.text('Switch to Farmer'), findsOneWidget);
      // Must remain on Stage 1 (not Stage 2) and keep original Farmer role binding
      expect(find.text('Next: Shelter & Audit'), findsNothing);
      expect(
        await UserRoleService().getRegisteredRole('kisan.existing@example.com'),
        equals(UserRole.farmer),
      );
    });

    testWidgets('Farmer email is blocked from registering as Veterinarian and keeps Farmer role', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await UserRoleService().registerRole('kisan.existing2@example.com', UserRole.farmer);

      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);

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

      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Dr. Anil Kulkarni'),
        'Dr. Fake Vet',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. dr.anil@vetcare.in'),
        'kisan.existing2@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '9876543210'),
        '9876543210',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter secure password'),
        'Pass@1234',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter your password'),
        'Pass@1234',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next: Council Reg & Documents'));
      await tester.pumpAndSettle();

      expect(find.text('Access Restricted'), findsOneWidget);
      expect(find.text('Switch to Farmer'), findsOneWidget);
      expect(find.text('Next: Practice & Audit'), findsNothing);
      expect(
        await UserRoleService().getRegisteredRole('kisan.existing2@example.com'),
        equals(UserRole.farmer),
      );
    });

    testWidgets('Goshala email is blocked from registering as Farmer', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await UserRoleService().registerRole('seva.shelter@example.com', UserRole.goshala);

      final appState = AppState();
      await appState.setRole(UserRole.farmer);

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

      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Ramesh Patil'),
        'Ramesh Patil',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'farmer@gmail.com'),
        'seva.shelter@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '9876543210'),
        '9876543210',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter at least 8 characters'),
        'Pass@1234',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter your password'),
        'Pass@1234',
      );
      await tester.pumpAndSettle();

      final registerBtn = find.text('Create Account & Get Email OTP');
      await tester.ensureVisible(registerBtn);
      await tester.pumpAndSettle();
      await tester.tap(registerBtn);
      await tester.pumpAndSettle();

      expect(find.text('Access Restricted'), findsOneWidget);
      expect(find.text('Switch to Goshala'), findsOneWidget);
      expect(
        await UserRoleService().getRegisteredRole('seva.shelter@example.com'),
        equals(UserRole.goshala),
      );
    });

    testWidgets('Veterinarian email is blocked from registering as Farmer', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await UserRoleService().registerRole('dr.existing@example.com', UserRole.veterinarian);

      final appState = AppState();
      await appState.setRole(UserRole.farmer);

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

      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Ramesh Patil'),
        'Dr Existing',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'farmer@gmail.com'),
        'dr.existing@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '9876543210'),
        '9876543210',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter at least 8 characters'),
        'Pass@1234',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter your password'),
        'Pass@1234',
      );
      await tester.pumpAndSettle();

      final registerBtn = find.text('Create Account & Get Email OTP');
      await tester.ensureVisible(registerBtn);
      await tester.pumpAndSettle();
      await tester.tap(registerBtn);
      await tester.pumpAndSettle();

      expect(find.text('Access Restricted'), findsOneWidget);
      expect(find.text('Switch to Veterinarian'), findsOneWidget);
      expect(
        await UserRoleService().getRegisteredRole('dr.existing@example.com'),
        equals(UserRole.veterinarian),
      );
    });

    testWidgets('Farmer email is blocked from OTP Sign-In on Goshala portal before OTP dispatch', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await UserRoleService().registerRole('otp.farmer@example.com', UserRole.farmer);

      final appState = AppState();
      await appState.setRole(UserRole.goshala);
      bool otpRequested = false;

      await tester.pumpWidget(
        MaterialApp(
          home: SignInScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            onNavigateToRegister: () {},
            onOtpRequested: (_, _) => otpRequested = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign in with OTP instead'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'name@gmail.com'),
        'otp.farmer@example.com',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Send 6-Digit Email OTP'));
      await tester.pumpAndSettle();

      expect(find.text('Access Restricted'), findsOneWidget);
      expect(find.text('Switch to Farmer'), findsOneWidget);
      expect(otpRequested, isFalse);
      expect(appState.authenticated, isFalse);
    });
  });
}
