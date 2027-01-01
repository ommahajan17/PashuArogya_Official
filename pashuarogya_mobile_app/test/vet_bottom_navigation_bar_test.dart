import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Services/firebase_auth_service.dart';
import 'package:pashuarogya_mobile_app/View/shell/main_shell.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_bottom_nav_bar.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_cases_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_clinical_video_player.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_consult_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_dashboard_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_more_popup_menu.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_more_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_resource_detail_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_schedule_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Veterinarian Persistent Bottom Navigation Bar & More Popup Menu Tests', () {
    testWidgets('MainShell displays custom VetBottomNavBar with 5 tabs for UserRole.veterinarian', (tester) async {
      final appState = AppState();
      appState.setRole(UserRole.veterinarian);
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

      // Verify custom VetBottomNavBar is displayed
      expect(find.byType(VetBottomNavBar), findsOneWidget);

      // Verify all 5 tab labels are visible in the bar
      expect(find.text('Home'), findsWidgets);
      expect(find.text('Cases'), findsWidgets);
      expect(find.text('Consult'), findsWidgets);
      expect(find.text('Schedule'), findsWidgets);
      expect(find.text('More'), findsWidgets);

      // Verify StethoscopeIcon is rendered for Consult
      expect(find.byType(StethoscopeIcon), findsOneWidget);

      // Verify Home (VetDashboardScreen) is active initially
      expect(find.byType(VetDashboardScreen), findsOneWidget);

      // Verify Today at Glance card shows live zero counts without fake seeded cases
      expect(find.text('Today at Glance'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(3));
      expect(find.text('New Cases'), findsOneWidget);
      expect(find.text('Follow-ups'), findsOneWidget);
      expect(find.text('Emergency'), findsOneWidget);

      // Verify 6 Service Action buttons
      expect(find.text('Consultations'), findsOneWidget);
      expect(find.text('Calendar'), findsOneWidget);
      expect(find.text('Treatment Plans'), findsOneWidget);
      expect(find.text('Reports'), findsOneWidget);
      expect(find.text('Resources'), findsOneWidget);

      // Verify Today's Schedule section shows honest empty state
      expect(find.text("Today's Schedule"), findsOneWidget);
      expect(find.text('No appointments scheduled for today.'), findsOneWidget);
    });

    testWidgets('Tapping Cases tab switches to VetCasesScreen with persistent bottom nav', (tester) async {
      final appState = AppState();
      appState.setRole(UserRole.veterinarian);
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

      // Tap 'Cases' tab in VetBottomNavBar
      await tester.tap(find.descendant(of: find.byType(VetBottomNavBar), matching: find.text('Cases')));
      await tester.pumpAndSettle();

      // VetCasesScreen is visible
      expect(find.byType(VetCasesScreen), findsOneWidget);
      expect(find.text('Clinical Cases'), findsOneWidget);

      // Bottom nav bar remains visible and constant
      expect(find.byType(VetBottomNavBar), findsOneWidget);
    });

    testWidgets('Tapping Consult tab switches to VetConsultScreen with persistent bottom nav', (tester) async {
      final appState = AppState();
      appState.setRole(UserRole.veterinarian);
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

      // Tap 'Consult' tab
      await tester.tap(find.descendant(of: find.byType(VetBottomNavBar), matching: find.text('Consult')));
      await tester.pumpAndSettle();

      // VetConsultScreen is visible
      expect(find.byType(VetConsultScreen), findsOneWidget);
      expect(find.text('Clinical Consultations'), findsOneWidget);
      expect(find.text('Live Queue (0)'), findsOneWidget);

      // Bottom nav bar remains visible
      expect(find.byType(VetBottomNavBar), findsOneWidget);
    });

    testWidgets('Tapping Schedule tab switches to VetScheduleScreen with persistent bottom nav', (tester) async {
      final appState = AppState();
      appState.setRole(UserRole.veterinarian);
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

      // Tap 'Schedule' tab
      await tester.tap(find.descendant(of: find.byType(VetBottomNavBar), matching: find.text('Schedule')));
      await tester.pumpAndSettle();

      // VetScheduleScreen is visible
      expect(find.byType(VetScheduleScreen), findsOneWidget);
      expect(find.text('Clinical Schedule'), findsOneWidget);
      expect(find.text('Online for Livestock Emergencies'), findsOneWidget);

      // Bottom nav bar remains visible
      expect(find.byType(VetBottomNavBar), findsOneWidget);
    });

    testWidgets('Tapping More button opens animated 2x2 VetMorePopupMenu matching video UI specification', (tester) async {
      final appState = AppState();
      appState.setRole(UserRole.veterinarian);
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

      // Tap 'More' tab on bottom nav bar
      await tester.tap(find.descendant(of: find.byType(VetBottomNavBar), matching: find.text('More')));
      await tester.pumpAndSettle();

      // Floating 2x2 VetMorePopupMenu is now displayed!
      expect(find.byType(VetMorePopupMenu), findsOneWidget);

      // All 4 options from video specification exist
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Reports'), findsWidgets);
      expect(find.text('Resources'), findsWidgets);
      expect(find.text('Settings'), findsOneWidget);

      // Bottom nav bar is still persistent and visible beneath
      expect(find.byType(VetBottomNavBar), findsOneWidget);

      // Tap on 'Reports' in the 2x2 grid
      await tester.tap(find.descendant(of: find.byType(VetMorePopupMenu), matching: find.text('Reports')));
      await tester.pumpAndSettle();

      // VetReportsDetailView is opened
      expect(find.byType(VetReportsDetailView), findsOneWidget);
      expect(find.text('Clinical Reports & Analytics'), findsOneWidget);

      // Persistent bottom navigation bar STILL visible!
      expect(find.byType(VetBottomNavBar), findsOneWidget);

      // Tap top-left back button
      final backBtn = find.byType(BackButton);
      expect(backBtn, findsOneWidget);
      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      // Back at home dashboard with persistent bottom nav bar
      expect(find.byType(VetDashboardScreen), findsOneWidget);
      expect(find.byType(VetBottomNavBar), findsOneWidget);
    });

    testWidgets('VetMorePopupMenu dismisses cleanly when tapping outside barrier', (tester) async {
      final appState = AppState();
      appState.setRole(UserRole.veterinarian);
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

      // Tap 'More' tab on bottom nav bar
      await tester.tap(find.descendant(of: find.byType(VetBottomNavBar), matching: find.text('More')));
      await tester.pumpAndSettle();

      expect(find.byType(VetMorePopupMenu), findsOneWidget);

      // Tap top-left corner of the screen (on the transparent barrier outside the card)
      await tester.tapAt(const Offset(40, 100));
      await tester.pumpAndSettle();

      // Popup menu dismissed!
      expect(find.byType(VetMorePopupMenu), findsNothing);
      expect(find.byType(VetDashboardScreen), findsOneWidget);
      expect(find.byType(VetBottomNavBar), findsOneWidget);
    });

    testWidgets('Knowledge Base displays search bar, category pills (Diseases, Treatment, Prevention) and navigates to detail with playable video and audio', (tester) async {
      final appState = AppState();
      appState.setRole(UserRole.veterinarian);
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

      // 1. Open More popup menu
      await tester.tap(find.descendant(of: find.byType(VetBottomNavBar), matching: find.text('More')));
      await tester.pumpAndSettle();

      // 2. Tap 'Resources'
      await tester.tap(find.descendant(of: find.byType(VetMorePopupMenu), matching: find.text('Resources')));
      await tester.pumpAndSettle();

      // 3. Verify Knowledge Base Screen is open
      expect(find.byType(VetResourcesDetailView), findsOneWidget);
      expect(find.text('Knowledge Base'), findsOneWidget);

      // 4. Verify Search Bar with placeholder
      expect(find.text('Search diseases, treatment, guidelines...'), findsOneWidget);

      // 5. Verify the 3 category filter pills matching image
      expect(find.text('Diseases'), findsOneWidget);
      expect(find.text('Treatment'), findsOneWidget);
      expect(find.text('Prevention'), findsOneWidget);

      // 6. Verify default Diseases are visible
      expect(find.text('Lumpy Skin Disease (LSD)'), findsOneWidget);
      expect(find.text('Symptoms, diagnosis, treatment'), findsOneWidget);
      expect(find.text('Foot and Mouth Disease'), findsOneWidget);
      expect(find.text('Clinical signs & control'), findsOneWidget);

      // 7. Test category filter pill 'Treatment'
      await tester.tap(find.text('Treatment'));
      await tester.pumpAndSettle();
      expect(find.text('Mastitis in Cattle'), findsOneWidget);
      expect(find.text('Causes, management, prevention'), findsOneWidget);

      // 8. Test category filter pill 'Prevention'
      await tester.tap(find.text('Prevention'));
      await tester.pumpAndSettle();
      expect(find.text('Vaccination Schedule'), findsOneWidget);
      expect(find.text('Recommended for cattle & buffalo'), findsOneWidget);

      // 9. Test Search Bar functionality
      await tester.enterText(find.byType(TextField).first, 'Lumpy');
      await tester.pumpAndSettle();
      expect(find.text('Lumpy Skin Disease (LSD)'), findsOneWidget);

      // 10. Tap on 'Lumpy Skin Disease (LSD)' to open full Detail Screen with Video
      await tester.tap(find.text('Lumpy Skin Disease (LSD)'));
      await tester.pumpAndSettle();

      // 11. Verify VetResourceDetailScreen is displayed
      expect(find.byType(VetResourceDetailScreen), findsOneWidget);

      // 12. Verify Clinical Video Player is displayed with Audio badge
      expect(find.byType(VetClinicalVideoPlayer), findsOneWidget);
      expect(find.text('CLINICAL AUDIO (HD)'), findsOneWidget);

      // 13. Verify comprehensive disease information
      expect(find.text('Clinical Symptoms & Triage Signs'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Veterinary Treatment Protocol (Rx)'),
        200,
        scrollable: find.descendant(of: find.byType(VetResourceDetailScreen), matching: find.byType(Scrollable)).first,
      );
      expect(find.text('Veterinary Treatment Protocol (Rx)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Prevention, Vaccination & Biosafety'),
        200,
        scrollable: find.descendant(of: find.byType(VetResourceDetailScreen), matching: find.byType(Scrollable)).first,
      );
      expect(find.text('Prevention, Vaccination & Biosafety'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Prescribe This Protocol to Patient'),
        200,
        scrollable: find.descendant(of: find.byType(VetResourceDetailScreen), matching: find.byType(Scrollable)).first,
      );
      expect(find.text('Prescribe This Protocol to Patient'), findsOneWidget);

      // 14. Persistent bottom navigation bar STILL visible!
      expect(find.byType(VetBottomNavBar), findsOneWidget);

      // 15. Tap top-left Back button
      final backBtn = find.byType(BackButton);
      expect(backBtn, findsWidgets);
      await tester.tap(backBtn.first);
      await tester.pumpAndSettle();

      // Returns to Knowledge Base with bottom navigation bar still persistent
      expect(find.byType(VetResourcesDetailView), findsOneWidget);
      expect(find.byType(VetBottomNavBar), findsOneWidget);
    });

    testWidgets('VetBottomNavBar and VetMorePopupMenu adapt seamlessly between Light and Dark themes', (tester) async {
      final appState = AppState();
      appState.setRole(UserRole.veterinarian);
      final authService = FirebaseAuthService();

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // 1. Render in Light Mode
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: MainShell(state: appState, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      // Open More Menu in Light Mode
      await tester.tap(find.descendant(of: find.byType(VetBottomNavBar), matching: find.text('More')));
      await tester.pumpAndSettle();

      expect(find.byType(VetMorePopupMenu), findsOneWidget);
      // More options should be visible inside the popup
      expect(find.descendant(of: find.byType(VetMorePopupMenu), matching: find.text('Profile')), findsOneWidget);
      expect(find.descendant(of: find.byType(VetMorePopupMenu), matching: find.text('Reports')), findsOneWidget);
      expect(find.descendant(of: find.byType(VetMorePopupMenu), matching: find.text('Resources')), findsOneWidget);
      expect(find.descendant(of: find.byType(VetMorePopupMenu), matching: find.text('Settings')), findsOneWidget);

      // Open Settings
      await tester.tap(find.descendant(of: find.byType(VetMorePopupMenu), matching: find.text('Settings')));
      await tester.pumpAndSettle();

      expect(find.byType(VetSettingsDetailView), findsOneWidget);
      expect(find.text('Dark Mode Appearance'), findsOneWidget);
      expect(find.text('SMS Dispatch Alerts'), findsOneWidget);
      expect(find.text('Emergency Duty Hours'), findsNothing);
      expect(find.text('Teleconsultation Fee Settings'), findsNothing);

      final darkSwitchFinder = find.widgetWithText(SwitchListTile, 'Dark Mode Appearance');
      expect(darkSwitchFinder, findsOneWidget);

      // 2. Toggle Dark Mode ON
      await tester.tap(darkSwitchFinder);
      await tester.pumpAndSettle();

      // Ensure state is updated to dark mode
      expect(appState.isDarkMode, isTrue);

      // Verify settings screen remains visible with no framework exception
      expect(find.text('Dark Mode Appearance'), findsOneWidget);
      expect(find.text('SMS Dispatch Alerts'), findsOneWidget);
      expect(find.byType(VetBottomNavBar), findsOneWidget);

      // 3. Toggle back to Light Mode OFF
      await tester.tap(darkSwitchFinder);
      await tester.pumpAndSettle();
      expect(appState.isDarkMode, isFalse);
    });

    testWidgets('Opening Settings from other pages closes cleanly when switching tabs', (tester) async {
      final appState = AppState();
      appState.setRole(UserRole.veterinarian);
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

      // 1. Navigate to Consult tab first (reproducing exact user scenario)
      await tester.tap(find.descendant(of: find.byType(VetBottomNavBar), matching: find.text('Consult')));
      await tester.pumpAndSettle();

      expect(find.byType(VetConsultScreen), findsOneWidget);

      // 2. Open More -> Settings while on Consult page
      await tester.tap(find.descendant(of: find.byType(VetBottomNavBar), matching: find.text('More')));
      await tester.pumpAndSettle();

      expect(find.byType(VetMorePopupMenu), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(VetMorePopupMenu), matching: find.text('Settings')));
      await tester.pumpAndSettle();

      // Settings screen is now open
      expect(find.byType(VetSettingsDetailView), findsOneWidget);
      expect(find.text('Settings & Preferences'), findsOneWidget);

      // 3. Now change the page by tapping 'Home' on the bottom navigation bar
      await tester.tap(find.descendant(of: find.byType(VetBottomNavBar), matching: find.text('Home')));
      await tester.pumpAndSettle();

      // Verify Settings is closed and Home dashboard is displayed
      expect(find.byType(VetSettingsDetailView), findsNothing);
      expect(find.byType(VetDashboardScreen), findsOneWidget);

      // 4. Navigate back to Consult tab
      await tester.tap(find.descendant(of: find.byType(VetBottomNavBar), matching: find.text('Consult')));
      await tester.pumpAndSettle();

      // Verify Consult page is clean at root and Settings is NOT remaining on Consult!
      expect(find.byType(VetConsultScreen), findsOneWidget);
      expect(find.byType(VetSettingsDetailView), findsNothing);
    });
  });
}
