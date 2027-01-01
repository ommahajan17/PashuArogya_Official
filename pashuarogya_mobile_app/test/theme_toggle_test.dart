import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Controller/app/app_controller.dart';
import 'package:pashuarogya_mobile_app/Model/animals/animal.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Model/app/brand.dart';
import 'package:pashuarogya_mobile_app/Model/goshala/goshala_model.dart';
import 'package:pashuarogya_mobile_app/Services/firebase_auth_service.dart';
import 'package:pashuarogya_mobile_app/View/auth/otp_screen.dart';
import 'package:pashuarogya_mobile_app/View/auth/registration_screen.dart';
import 'package:pashuarogya_mobile_app/View/auth/sign_in_screen.dart';
import 'package:pashuarogya_mobile_app/View/dashboard/dashboard_screen.dart';
import 'package:pashuarogya_mobile_app/View/goshala/goshala_details_screen.dart';
import 'package:pashuarogya_mobile_app/View/goshala/shelter_request_screen.dart';
import 'package:pashuarogya_mobile_app/View/language/language_screen.dart';
import 'package:pashuarogya_mobile_app/View/onboarding/onboarding_screen.dart';
import 'package:pashuarogya_mobile_app/View/profile/app_settings_screen.dart';
import 'package:pashuarogya_mobile_app/View/profile/profile_screen.dart';
import 'package:pashuarogya_mobile_app/View/role/role_selection_screen.dart';
import 'package:pashuarogya_mobile_app/View/shell/app_root.dart';
import 'package:pashuarogya_mobile_app/View/shell/farmer_bottom_nav_bar.dart';
import 'package:pashuarogya_mobile_app/View/shell/main_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Global Light / Dark Theme Switching Tests', () {
    testWidgets('AppSettingsScreen displays Dark Theme toggle in Display & Theme section', (tester) async {
      final appState = AppState();
      await tester.pumpWidget(
        MaterialApp(
          home: AppSettingsScreen(state: appState),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Language & Display'), findsOneWidget);
      expect(find.text('Dark Theme'), findsOneWidget);
      expect(find.text('Switch between Light Mode and Dark Mode across all pages'), findsOneWidget);

      final switchFinder = find.widgetWithText(SwitchListTile, 'Dark Theme');
      expect(switchFinder, findsOneWidget);
      final switchWidget = tester.widget<SwitchListTile>(switchFinder);
      expect(switchWidget.value, isFalse);
    });

    testWidgets('Toggling Dark Theme switch updates AppState and persists to preferences', (tester) async {
      final appState = AppState();
      await tester.pumpWidget(
        MaterialApp(
          home: AppSettingsScreen(state: appState),
        ),
      );
      await tester.pumpAndSettle();

      expect(appState.isDarkMode, isFalse);

      // Toggle switch to ON
      final switchFinder = find.widgetWithText(SwitchListTile, 'Dark Theme');
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(appState.isDarkMode, isTrue);

      final p = await SharedPreferences.getInstance();
      expect(p.getBool('pashu_is_dark_mode'), isTrue);

      // Toggle switch to OFF
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(appState.isDarkMode, isFalse);
      expect(p.getBool('pashu_is_dark_mode'), isFalse);
    });

    testWidgets('PashuArogyaRoot switches MaterialApp themeMode when isDarkMode changes', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();
      appState.onboardingCompleted = true;
      appState.languageSelected = true;
      appState.role = UserRole.farmer;
      appState.authenticated = true;

      await tester.pumpWidget(
        PashuArogyaRoot(state: appState, authService: authService),
      );
      await tester.pumpAndSettle();

      final materialAppBefore = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialAppBefore.themeMode, ThemeMode.light);

      // Toggle theme to dark
      await appState.setDarkMode(true);
      await tester.pumpAndSettle();

      final materialAppAfter = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialAppAfter.themeMode, ThemeMode.dark);

      // Toggle theme back to light
      await appState.setDarkMode(false);
      await tester.pumpAndSettle();

      final materialAppFinal = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialAppFinal.themeMode, ThemeMode.light);
    });

    testWidgets('MainShell navigation bar and scaffold adapt to Dark Mode', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: ThemeMode.dark,
          home: MainShell(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      final navBarFinder = find.byType(FarmerBottomNavBar);
      expect(navBarFinder, findsOneWidget);

      final navContainer = tester.widget<Container>(
        find.byKey(const Key('farmer_oval_bottom_nav_bar')),
      );
      final decoration = navContainer.decoration as BoxDecoration;
      expect(decoration.color, const Color(0xFF1E293B));
      expect(decoration.borderRadius, BorderRadius.circular(32));
    });

    testWidgets('ProfileScreen and AppSettingsScreen render with zero overflow on compact 320x568 in dark mode', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();
      await appState.setDarkMode(true);

      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: ThemeMode.dark,
          home: ProfileScreen(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      // Navigate to AppSettingsScreen in dark mode
      await tester.drag(find.byType(ListView).first, const Offset(0, -200));
      await tester.pumpAndSettle();

      await tester.tap(find.text('App Settings'));
      await tester.pumpAndSettle();

      expect(find.byType(AppSettingsScreen), findsOneWidget);
      expect(find.text('Dark Theme'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ProfileScreen direct switch toggles dark mode in AppState', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: ProfileScreen(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      expect(appState.isDarkMode, isFalse);
      expect(find.text('Dark Theme'), findsOneWidget);

      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);

      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(appState.isDarkMode, isTrue);

      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(appState.isDarkMode, isFalse);
    });

    testWidgets('DashboardScreen has removed quick theme toggle button to keep header clean', (tester) async {
      final appState = AppState();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              state: appState,
              onNavigate: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(appState.isDarkMode, isFalse);
      expect(find.byTooltip('Switch to Dark Mode'), findsNothing);
      expect(find.byTooltip('Switch to Light Mode'), findsNothing);
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    });

    testWidgets('GoshalaDetailsScreen and ShelterRequestScreen adapt to Dark Mode', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      final appState = AppState();
      await appState.setDarkMode(true);

      final testGoshala = GoshalaData.getGoshalas().first;
      final testCow = Animal(
        id: 'PA-TEST-001',
        name: 'Gauri',
        species: 'Cow',
        breed: 'Gir Cow',
        age: '3 years',
        tagNumber: 'MH-12-84920',
        status: 'Healthy',
        dailyMilk: 10.0,
        lactationStage: 'Milking',
      );

      // Verify GoshalaDetailsScreen in Dark Mode
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: ThemeMode.dark,
          home: GoshalaDetailsScreen(goshala: testGoshala),
        ),
      );
      await tester.pumpAndSettle();

      final detailsScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(detailsScaffold.backgroundColor, Brand.darkBg);
      expect(find.text(testGoshala.name), findsOneWidget);
      expect(find.text('Request Support'), findsOneWidget);

      // Verify ShelterRequestScreen in Dark Mode (Step 1, Step 2, Step 3)
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: ThemeMode.dark,
          home: ShelterRequestScreen(goshala: testGoshala, initialAnimal: testCow),
        ),
      );
      await tester.pumpAndSettle();

      final requestScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(requestScaffold.backgroundColor, Brand.darkBg);
      expect(find.text('Request shelter for your animal'), findsOneWidget);

      // Go to Step 2
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Animal Health & Requirements'), findsOneWidget);
      expect(find.text('Shelter Duration'), findsOneWidget);

      // Go to Step 3
      final nextBtn2 = find.text('Next: Request Details');
      await tester.scrollUntilVisible(nextBtn2, 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(nextBtn2);
      await tester.pumpAndSettle();

      expect(find.text('Current Location'), findsOneWidget);
      expect(find.text('Additional Information'), findsOneWidget);
      expect(find.text('Submit Request'), findsOneWidget);
    });

    testWidgets('All pre-login pages stay strictly in Light Theme even when dark mode preference is saved or after sign out', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();
      final controller = AppController(appState);

      tester.view.physicalSize = const Size(540, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // User previously turned on dark mode, then is logged out
      appState.onboardingCompleted = true;
      appState.languageSelected = true;
      appState.role = UserRole.veterinarian;
      appState.authenticated = true;
      await appState.setDarkMode(true);

      await tester.pumpWidget(
        PashuArogyaRoot(state: appState, authService: authService),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );

      // Sign out -> MaterialApp must immediately switch to Light Theme
      await appState.signOut();
      await tester.pumpAndSettle();
      expect(appState.effectiveDarkMode, isFalse);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.light,
      );

      // Verify every pre-login screen renders Brand.cream (light) even when isDarkMode == true
      final preLoginScreens = <Widget>[
        OnboardingScreen(state: appState, controller: controller),
        LanguageScreen(controller: controller),
        RoleSelectionScreen(controller: controller),
        SignInScreen(
          state: appState,
          authService: authService,
          onNavigateToRegister: () {},
          onOtpRequested: (_, _) {},
        ),
        OtpScreen(
          email: 'doctor@pashuarogya.in',
          authService: authService,
          onVerified: () {},
          onBack: () {},
        ),
      ];

      for (final screen in preLoginScreens) {
        await tester.pumpWidget(MaterialApp(home: screen));
        await tester.pump();
        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
        expect(scaffold.backgroundColor, Brand.cream);
      }

      // Verify RegistrationScreen stays in Light Theme across all roles
      for (final role in [UserRole.farmer, UserRole.veterinarian, UserRole.goshala]) {
        appState.role = role;
        await tester.pumpWidget(
          MaterialApp(
            home: RegistrationScreen(
              state: appState,
              authService: authService,
              onNavigateToSignIn: () {},
              onOtpRequested: (_, _) {},
            ),
          ),
        );
        await tester.pump();
        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
        expect(scaffold.backgroundColor, Brand.cream);
      }
    });
  });
}
