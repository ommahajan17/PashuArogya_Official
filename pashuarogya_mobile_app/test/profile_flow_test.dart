import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Services/firebase_auth_service.dart';
import 'package:pashuarogya_mobile_app/View/legal/legal_data_rights_screen.dart';
import 'package:pashuarogya_mobile_app/View/profile/about_pashuarogya_screen.dart';
import 'package:pashuarogya_mobile_app/View/profile/app_settings_screen.dart';
import 'package:pashuarogya_mobile_app/View/profile/edit_profile_screen.dart';
import 'package:pashuarogya_mobile_app/View/profile/help_support_screen.dart';
import 'package:pashuarogya_mobile_app/View/profile/my_health_plans_screen.dart';
import 'package:pashuarogya_mobile_app/View/profile/profile_screen.dart';
import 'package:pashuarogya_mobile_app/View/shell/main_shell.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_bottom_nav_bar.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_more_popup_menu.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_more_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Profile Screen UI & Subpage Flow Tests', () {
    testWidgets('Displays logged-in user name on My Profile with no static fallback name', (tester) async {
      final appState = AppState();
      appState.displayName = 'Jayesh Patil';
      appState.email = 'jayesh.patil@kisan.in';
      appState.role = UserRole.farmer;
      final authService = FirebaseAuthService();

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      // Top title
      expect(find.text('My Profile'), findsOneWidget);

      // Top identity card displays real logged-in user name, never static Ramesh Patil
      expect(find.text('Jayesh Patil'), findsOneWidget);
      expect(find.text('Ramesh Patil'), findsNothing);
      expect(find.text('Farmer'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);

      // Menu items
      expect(find.text('My Animals'), findsOneWidget);
      expect(find.text('My Health Plans'), findsOneWidget);
      expect(find.text('App Settings'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Privacy & Security'), findsOneWidget);
      expect(find.text('Help & Support'), findsOneWidget);
      expect(find.text('About PashuArogya'), findsOneWidget);

      // Logout button
      expect(find.text('Logout'), findsOneWidget);
    });

    testWidgets('Edit Profile opens, allows editing name/village/phone, but locks email', (tester) async {
      final appState = AppState();
      appState.displayName = 'Jayesh Patil';
      appState.email = 'jayesh.patil@kisan.in';
      final authService = FirebaseAuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Edit
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      expect(find.byType(EditProfileScreen), findsOneWidget);
      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.text('Non-editable'), findsOneWidget);

      // Verify email text field is disabled/read-only with real user email
      final emailFinder = find.widgetWithText(TextFormField, 'jayesh.patil@kisan.in');
      expect(emailFinder, findsOneWidget);
      final emailWidget = tester.widget<TextFormField>(emailFinder);
      expect(emailWidget.enabled, isFalse);

      // Edit name
      final nameFinder = find.widgetWithText(TextFormField, 'Jayesh Patil');
      await tester.enterText(nameFinder, 'Suresh Patil');

      // Scroll down and tap Save Profile Changes
      await tester.drag(find.byType(ListView).first, const Offset(0, -350));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Profile Changes'));
      await tester.pumpAndSettle();

      // Back on ProfileScreen, name updated
      expect(find.byType(EditProfileScreen), findsNothing);
      expect(find.text('Suresh Patil'), findsOneWidget);
    });

    testWidgets('Veterinarian Dashboard and Doctor Profile & Credentials display logged-in doctor name without static Dr. Priya Sharma', (tester) async {
      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);
      appState.authenticated = true;
      appState.displayName = 'Dr.Jayesh N';
      appState.email = 'jayesh.n@pashuarogya.in';
      final authService = FirebaseAuthService();

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: MainShell(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      // Dashboard shows normalized logged-in doctor name
      expect(find.text('Dr. Jayesh N'), findsOneWidget);
      expect(find.text('Dr. Priya Sharma'), findsNothing);

      // Open More -> Profile
      await tester.tap(
        find.descendant(
          of: find.byType(VetBottomNavBar),
          matching: find.text('More'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(VetMorePopupMenu),
          matching: find.text('Profile'),
        ),
      );
      await tester.pumpAndSettle();

      // Doctor Profile & Credentials shows logged-in doctor name, never Dr. Priya Sharma
      expect(find.byType(VetProfileDetailView), findsOneWidget);
      expect(find.text('Dr. Jayesh N'), findsOneWidget);
      expect(find.text('Dr. Priya Sharma'), findsNothing);

      // Fallback when no displayName or email is set shows neutral role label, never static person name
      final emptyVetState = AppState()..role = UserRole.veterinarian;
      expect(emptyVetState.resolvedDoctorName, 'Veterinarian');
      final emptyFarmerState = AppState()..role = UserRole.farmer;
      expect(emptyFarmerState.resolvedUserName, 'Farmer');
      final emailOnlyVet = AppState()
        ..role = UserRole.veterinarian
        ..email = 'ananya.deshmukh@vetcare.in';
      expect(emailOnlyVet.resolvedDoctorName, 'Dr. Ananya Deshmukh');
    });

    testWidgets('My Health Plans opens and displays disease prevention protocols', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('My Health Plans'));
      await tester.pumpAndSettle();

      expect(find.byType(MyHealthPlansScreen), findsOneWidget);
      expect(find.text('My Health Plans'), findsOneWidget);
      expect(find.text('FMD Ring Vaccination Protocol'), findsOneWidget);
      expect(find.text('Lumpy Skin Disease (LSD) Defense'), findsOneWidget);
      expect(find.text('Quarterly Deworming Rotation'), findsOneWidget);
    });

    testWidgets('App Settings opens with toggles and cache cleaner', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('App Settings'));
      await tester.pumpAndSettle();

      expect(find.byType(AppSettingsScreen), findsOneWidget);
      expect(find.text('App Settings'), findsOneWidget);
      expect(find.text('Dark Theme'), findsOneWidget);
      expect(find.text('Vaccine & Booster Reminders'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Clean Cache'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Clean Cache'), findsOneWidget);
    });

    testWidgets('Language opens language selection bottom sheet', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();

      expect(find.text('Select Language'), findsOneWidget);
      expect(find.text('मराठी'), findsOneWidget);
      expect(find.text('हिन्दी'), findsOneWidget);

      await tester.tap(find.text('मराठी'));
      await tester.pumpAndSettle();

      expect(appState.language, equals('मराठी'));
    });

    testWidgets('Privacy & Security opens LegalDataRightsScreen', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Privacy & Security'));
      await tester.pumpAndSettle();

      expect(find.byType(LegalDataRightsScreen), findsOneWidget);
    });

    testWidgets('Help & Support opens with 24/7 helplines and FAQs', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Help & Support'));
      await tester.pumpAndSettle();

      expect(find.byType(HelpSupportScreen), findsOneWidget);
      expect(find.text('1962 (National Animal Ambulance)'), findsOneWidget);
      expect(find.text('1800-180-1551 (Kisan Call Centre)'), findsOneWidget);
    });

    testWidgets('About PashuArogya opens with regulatory and version info', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(find.text('About PashuArogya'));
      await tester.pumpAndSettle();

      expect(find.byType(AboutPashuArogyaScreen), findsOneWidget);
      expect(find.text('Version 2.4.0 (Build 2026.10)'), findsOneWidget);
      expect(find.text('DPDP Act 2023 Certified'), findsOneWidget);
    });

    testWidgets('Logout opens confirmation dialog', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll down so Logout is in view
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Logout?'), findsOneWidget);
      expect(find.text('Confirm Logout'), findsOneWidget);
    });

    testWidgets('Compact 320x568 screen has zero overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final appState = AppState();
      final authService = FirebaseAuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
    });

    testWidgets('Camera icon on Edit Profile displays Take Photo and Upload Photo options', (tester) async {
      final appState = AppState();

      await tester.pumpWidget(
        MaterialApp(
          home: EditProfileScreen(state: appState),
        ),
      );
      await tester.pumpAndSettle();

      // Find camera badge button on avatar
      final cameraBadgeFinder = find.byKey(const Key('camera_badge_button'));
      expect(cameraBadgeFinder, findsOneWidget);

      // Tap camera badge
      await tester.tap(cameraBadgeFinder);
      await tester.pumpAndSettle();

      // Modal options must display: Take Photo and Upload Photo
      expect(find.text('Profile Photo'), findsOneWidget);
      expect(find.text('Take Photo'), findsOneWidget);
      expect(find.text('Upload Photo'), findsOneWidget);
      expect(find.byIcon(Icons.camera_alt_rounded), findsWidgets);
      expect(find.byIcon(Icons.folder_open_rounded), findsOneWidget);

      // Tap Upload Photo option
      await tester.tap(find.byKey(const Key('upload_photo_tile')));
      await tester.pumpAndSettle();

      // Bottom sheet should close
      expect(find.text('Profile Photo'), findsNothing);
    });

    testWidgets('Avatar tap on Edit Profile also opens Take Photo and Upload Photo modal', (tester) async {
      final appState = AppState();

      await tester.pumpWidget(
        MaterialApp(
          home: EditProfileScreen(state: appState),
        ),
      );
      await tester.pumpAndSettle();

      // Tap main avatar circle
      await tester.tap(find.byKey(const Key('profile_avatar_tap')));
      await tester.pumpAndSettle();

      expect(find.text('Take Photo'), findsOneWidget);
      expect(find.text('Upload Photo'), findsOneWidget);

      // Tap Take Photo option
      await tester.tap(find.byKey(const Key('take_photo_tile')));
      await tester.pumpAndSettle();

      // Bottom sheet should close
      expect(find.text('Profile Photo'), findsNothing);
    });
  });
}
