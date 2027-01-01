import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/View/community/community_alerts_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/consultation_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_dashboard_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_notification_detail_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_notifications_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Veterinarian Notifications Screen & Navigation Tests', () {
    testWidgets(
      'Bell opens VetNotificationsScreen with All/Cases/Appointments/Alerts filters and working redirects',
      (tester) async {
        final appState = AppState();
        appState.setRole(UserRole.veterinarian);

        int navigatedTabIndex = -1;

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: VetDashboardScreen(
              onNavigate: (index) => navigatedTabIndex = index,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Tap Notifications bell icon on VetDashboardScreen
        final bellFinder = find.byTooltip('Notifications');
        expect(bellFinder, findsOneWidget);
        await tester.tap(bellFinder);
        await tester.pumpAndSettle();

        // 2. Verify VetNotificationsScreen & all 4 filter pills + 5 items matching design
        expect(find.byType(VetNotificationsScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.byKey(const Key('vet_notif_tab_all')), findsOneWidget);
        expect(find.byKey(const Key('vet_notif_tab_cases')), findsOneWidget);
        expect(find.byKey(const Key('vet_notif_tab_appointments')), findsOneWidget);
        expect(find.byKey(const Key('vet_notif_tab_alerts')), findsOneWidget);

        expect(find.text('New Case Assigned'), findsOneWidget);
        expect(find.text('Cow • Skin Infection'), findsOneWidget);
        expect(find.text('Follow-up Reminder'), findsOneWidget);
        expect(find.text('Rani • Buffalo'), findsOneWidget);
        expect(find.text('Emergency Case'), findsOneWidget);
        expect(find.text('Goat • High Fever'), findsOneWidget);
        expect(find.text('Consultation Scheduled'), findsOneWidget);
        expect(find.text('Laxmi • Cow'), findsOneWidget);
        expect(find.text('Community Alert'), findsOneWidget);
        expect(find.text('Possible outbreak in nearby area'), findsOneWidget);

        // 3. Test filter tabs
        await tester.tap(find.byKey(const Key('vet_notif_tab_cases')));
        await tester.pumpAndSettle();
        expect(find.text('New Case Assigned'), findsOneWidget);
        expect(find.text('Emergency Case'), findsOneWidget);
        expect(find.text('Community Alert'), findsNothing);

        await tester.tap(find.byKey(const Key('vet_notif_tab_appointments')));
        await tester.pumpAndSettle();
        expect(find.text('Consultation Scheduled'), findsOneWidget);
        expect(find.text('Follow-up Reminder'), findsOneWidget);
        expect(find.text('Emergency Case'), findsNothing);

        final alertsTab = find.byKey(const Key('vet_notif_tab_alerts'));
        await tester.ensureVisible(alertsTab);
        await tester.pumpAndSettle();
        await tester.tap(alertsTab);
        await tester.pumpAndSettle();
        expect(find.text('Emergency Case'), findsOneWidget);
        expect(find.text('Community Alert'), findsOneWidget);
        expect(find.text('Consultation Scheduled'), findsNothing);

        // Return to All tab
        final allTab = find.byKey(const Key('vet_notif_tab_all'));
        await tester.ensureVisible(allTab);
        await tester.pumpAndSettle();
        await tester.tap(allTab);
        await tester.pumpAndSettle();

        // 4. Tap Emergency Case -> VetNotificationDetailScreen -> View in Emergency Cases
        await tester.tap(find.text('Emergency Case'));
        await tester.pumpAndSettle();

        expect(find.byType(VetNotificationDetailScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(find.text('Emergency Case: Goat High Fever'), findsOneWidget);
        expect(find.text('Sunita Shinde'), findsOneWidget);

        final viewEmergencyCasesFinder = find.text('View in Emergency Cases');
        await tester.ensureVisible(viewEmergencyCasesFinder);
        await tester.pumpAndSettle();
        await tester.tap(viewEmergencyCasesFinder);
        await tester.pumpAndSettle();
        expect(navigatedTabIndex, 1);

        // 5. Re-open Notifications -> Tap Consultation Scheduled -> Join Video Consultation Now
        await tester.tap(bellFinder);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Consultation Scheduled'));
        await tester.pumpAndSettle();
        expect(find.byType(VetNotificationDetailScreen), findsOneWidget);
        expect(find.text('Balasaheb Thite'), findsOneWidget);

        final joinConsultFinder = find.text('Join Video Consultation Now');
        await tester.ensureVisible(joinConsultFinder);
        await tester.pumpAndSettle();
        await tester.tap(joinConsultFinder);
        await tester.pumpAndSettle();
        expect(find.byType(ConsultationScreen), findsOneWidget);

        // Navigate back to Notifications and test Community Alert redirect
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Community Alert'));
        await tester.pumpAndSettle();
        expect(find.byType(CommunityAlertsScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('VetNotificationsScreen renders cleanly in Dark Mode without overflow', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const VetNotificationsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('New Case Assigned'), findsOneWidget);
      expect(find.text('Community Alert'), findsOneWidget);

      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(find.text('Mark all read'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
