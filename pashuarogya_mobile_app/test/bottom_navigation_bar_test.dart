import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Services/firebase_auth_service.dart';
import 'package:pashuarogya_mobile_app/View/dashboard/dashboard_screen.dart';
import 'package:pashuarogya_mobile_app/View/marketplace/pharmacy_marketplace_screen.dart';
import 'package:pashuarogya_mobile_app/View/shell/farmer_bottom_nav_bar.dart';
import 'package:pashuarogya_mobile_app/View/shell/main_shell.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Bottom Navigation Bar & Medical Store Tab Flow', () {
    testWidgets('MainShell displays common bottom navigation bar with Medical Store as 4th destination', (tester) async {
      final appState = AppState();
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

      // Verify floating oval/pill container shape matching vet bottom nav bar
      final ovalContainer = tester.widget<Container>(
        find.byKey(const Key('farmer_oval_bottom_nav_bar')),
      );
      final decoration = ovalContainer.decoration as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(32));

      // Verify sleek capsule height (Container includes 8px bottom margin; visual pill is ~65px)
      final barSize = tester.getSize(find.byKey(const Key('farmer_oval_bottom_nav_bar')));
      expect(barSize.height, lessThanOrEqualTo(76));

      // Verify all 5 navigation destinations are present
      expect(find.byType(FarmerBottomNavBar), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Animals'), findsOneWidget);
      expect(find.text('AI Check'), findsOneWidget);
      expect(find.text('Store'), findsWidgets); // Nav destination
      expect(find.text('Profile'), findsOneWidget);

      // Verify Medical Store icon is present in the navigation bar
      expect(find.byIcon(Icons.local_pharmacy_outlined), findsOneWidget);
    });

    testWidgets('Tapping Medical Store destination in bottom nav navigates to PharmacyMarketplaceScreen', (tester) async {
      final appState = AppState();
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

      // Tap on the Medical Store navigation destination
      await tester.tap(find.byIcon(Icons.local_pharmacy_outlined));
      await tester.pumpAndSettle();

      // PharmacyMarketplaceScreen should now be the active visible screen
      expect(find.byType(PharmacyMarketplaceScreen), findsOneWidget);
      expect(find.text('Medical Store'), findsOneWidget);

      // Verify the bottom navigation bar is still present and common
      expect(find.byType(FarmerBottomNavBar), findsOneWidget);

      // Tap back button in PharmacyMarketplaceScreen AppBar
      final backButton = find.byTooltip('Back');
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // Should return to Home (Dashboard)
      expect(find.text('Quick Services'), findsOneWidget);
    });

    testWidgets('Clicking Medical Stores in Quick Services on Dashboard opens Medical Store tab with same UI', (tester) async {
      final appState = AppState();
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

      // Find the Medical Stores action card in Quick Services
      final quickServicesMedicalStore = find.text('Medical Stores');
      expect(quickServicesMedicalStore, findsOneWidget);

      // Scroll down so Quick Services is fully in view
      await tester.drag(find.byType(ListView).first, const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.tap(quickServicesMedicalStore);
      await tester.pumpAndSettle();

      // Should have switched directly to the Medical Store tab
      expect(find.byType(PharmacyMarketplaceScreen), findsOneWidget);
      expect(find.text('Medical Store'), findsOneWidget);

      // Verify full marketplace functionality is available:
      // Search bar, category filters, segmented toggle with Medical Stores & Manure Market
      expect(find.byType(TextField), findsWidgets);
      expect(find.text('Manure Market'), findsOneWidget);

      // Verify bottom navigation bar remains visible with Medical Store selected
      expect(find.byType(FarmerBottomNavBar), findsOneWidget);
    });

    testWidgets('Dashboard quick service Medical Stores card triggers onNavigate(3)', (tester) async {
      final appState = AppState();
      int? navigatedIndex;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              state: appState,
              onNavigate: (index) {
                navigatedIndex = index;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Medical Stores'));
      await tester.pumpAndSettle();

      expect(navigatedIndex, equals(3));
    });

    testWidgets('Responsive check on small phone (320x568) with zero overflow', (tester) async {
      final appState = AppState();
      final authService = FirebaseAuthService();

      tester.view.physicalSize = const Size(320, 568);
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

      expect(tester.takeException(), isNull);

      // Switch to Medical Store
      await tester.tap(find.byIcon(Icons.local_pharmacy_outlined));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(PharmacyMarketplaceScreen), findsOneWidget);
    });

    testWidgets('Bottom navigation bar remains constant and functional when navigating to subpages', (tester) async {
      final appState = AppState();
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

      // 1. Initial Home state has NavigationBar
      expect(find.byType(FarmerBottomNavBar), findsOneWidget);

      // 2. Open Notifications subpage
      final notificationsBtn = find.byIcon(Icons.notifications_none_rounded);
      expect(notificationsBtn, findsOneWidget);
      await tester.tap(notificationsBtn);
      await tester.pumpAndSettle();

      // NotificationsScreen is visible, AND NavigationBar is STILL CONSTANT
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.byType(FarmerBottomNavBar), findsOneWidget);

      // 3. From Notifications subpage, tap on "Medical Store" bottom tab directly
      await tester.tap(find.byIcon(Icons.local_pharmacy_outlined));
      await tester.pumpAndSettle();

      // Successfully switched to Medical Store tab, NavigationBar is STILL CONSTANT
      expect(find.byType(PharmacyMarketplaceScreen), findsOneWidget);
      expect(find.byType(FarmerBottomNavBar), findsOneWidget);

      // 4. Tap on "Animals" bottom tab
      await tester.tap(find.byIcon(Icons.pets_outlined));
      await tester.pumpAndSettle();

      // Successfully switched to Animals tab, NavigationBar is STILL CONSTANT
      expect(find.text('My Animals'), findsOneWidget);
      expect(find.byType(FarmerBottomNavBar), findsOneWidget);

      // 5. Tap on "Home" bottom tab
      await tester.tap(find.byIcon(Icons.home_outlined));
      await tester.pumpAndSettle();

      // Home tab is visible, NavigationBar is STILL CONSTANT
      expect(find.byType(FarmerBottomNavBar), findsOneWidget);
    });
  });
}
