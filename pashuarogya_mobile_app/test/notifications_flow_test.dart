import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/View/community/community_alerts_screen.dart';
import 'package:pashuarogya_mobile_app/View/goshala/shelter_request_screen.dart';
import 'package:pashuarogya_mobile_app/View/health/ai_report_screen.dart';
import 'package:pashuarogya_mobile_app/View/notifications/notifications_screen.dart';
import 'package:pashuarogya_mobile_app/View/preventive/vaccination_schedule_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/consultation_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Notifications Screen UI & Routing Tests', () {
    testWidgets(
      'Displays all 5 notification cards with details matching the screenshot',
      (tester) async {
        final appState = AppState();

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(home: NotificationsScreen(appState: appState)),
        );
        await tester.pumpAndSettle();

        // Top title and filter chips
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('All'), findsOneWidget);
        expect(find.text('Health'), findsOneWidget);
        expect(find.text('Appointments'), findsOneWidget);
        expect(find.text('Alerts'), findsOneWidget);

        // Card 1: New Shelter Request
        expect(find.text('New Shelter Request'), findsOneWidget);
        expect(find.text('Cow - Injured (Pune)'), findsOneWidget);
        expect(find.text('2 minutes ago'), findsOneWidget);

        // Card 2: Emergency Case
        expect(find.text('Emergency Case'), findsOneWidget);
        expect(find.text('Buffalo - High Fever'), findsOneWidget);
        expect(find.text('10 minutes ago'), findsOneWidget);

        // Card 3: Consultation Reminder
        expect(find.text('Consultation Reminder'), findsOneWidget);
        expect(find.text('Gauri - Today 10:00 AM'), findsOneWidget);
        expect(find.text('1 hour ago'), findsOneWidget);

        // Card 4: Vaccination Due
        expect(find.text('Vaccination Due'), findsOneWidget);
        expect(find.text('Rani - Due in 3 days'), findsOneWidget);
        expect(find.text('Yesterday'), findsOneWidget);

        // Card 5: Community Alert
        expect(find.text('Community Alert'), findsOneWidget);
        expect(find.text('Possible outbreak in nearby area'), findsOneWidget);
        expect(find.text('2 days ago'), findsOneWidget);

        // Chevron icons
        expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(5));
      },
    );

    testWidgets('Category chips filter notifications correctly', (
      tester,
    ) async {
      final appState = AppState();

      await tester.pumpWidget(
        MaterialApp(home: NotificationsScreen(appState: appState)),
      );
      await tester.pumpAndSettle();

      // Tap 'Appointments'
      await tester.tap(find.text('Appointments'));
      await tester.pumpAndSettle();

      expect(find.text('Consultation Reminder'), findsOneWidget);
      expect(find.text('New Shelter Request'), findsNothing);
      expect(find.text('Vaccination Due'), findsNothing);

      // Tap 'Health'
      await tester.tap(find.text('Health'));
      await tester.pumpAndSettle();

      expect(find.text('Emergency Case'), findsOneWidget);
      expect(find.text('Vaccination Due'), findsOneWidget);
      expect(find.text('Consultation Reminder'), findsNothing);

      // Tap 'Alerts'
      await tester.tap(find.text('Alerts'));
      await tester.pumpAndSettle();

      expect(find.text('New Shelter Request'), findsOneWidget);
      expect(find.text('Emergency Case'), findsOneWidget);
      expect(find.text('Community Alert'), findsOneWidget);
      expect(find.text('Vaccination Due'), findsNothing);

      // Tap 'All'
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();

      expect(find.text('New Shelter Request'), findsOneWidget);
      expect(find.text('Emergency Case'), findsOneWidget);
      expect(find.text('Consultation Reminder'), findsOneWidget);
      expect(find.text('Vaccination Due'), findsOneWidget);
      expect(find.text('Community Alert'), findsOneWidget);
    });

    testWidgets(
      'Clicking New Shelter Request navigates to ShelterRequestScreen',
      (tester) async {
        await tester.pumpWidget(MaterialApp(home: const NotificationsScreen()));
        await tester.pumpAndSettle();

        await tester.tap(find.text('New Shelter Request'));
        await tester.pumpAndSettle();

        expect(find.byType(ShelterRequestScreen), findsOneWidget);
      },
    );

    testWidgets('Clicking Emergency Case navigates to AiReportScreen', (
      tester,
    ) async {
      await tester.pumpWidget(MaterialApp(home: const NotificationsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Emergency Case'));
      await tester.pumpAndSettle();

      expect(find.byType(AiReportScreen), findsOneWidget);
      expect(find.text('AI Health Report'), findsOneWidget);
      expect(find.text('AI report unavailable'), findsOneWidget);
      expect(find.text('HIGH RISK'), findsNothing);
    });

    testWidgets(
      'Clicking Consultation Reminder navigates to ConsultationScreen',
      (tester) async {
        await tester.pumpWidget(MaterialApp(home: const NotificationsScreen()));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Consultation Reminder'));
        await tester.pumpAndSettle();

        expect(find.byType(ConsultationScreen), findsOneWidget);
        expect(find.text('Dr. Priya Sharma'), findsWidgets);
      },
    );

    testWidgets(
      'Clicking Vaccination Due navigates to VaccinationScheduleScreen',
      (tester) async {
        await tester.pumpWidget(MaterialApp(home: const NotificationsScreen()));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Vaccination Due'));
        await tester.pumpAndSettle();

        expect(find.byType(VaccinationScheduleScreen), findsOneWidget);
        expect(find.textContaining('Vaccination Schedule'), findsOneWidget);
      },
    );

    testWidgets('Clicking Community Alert navigates to CommunityAlertsScreen', (
      tester,
    ) async {
      final appState = AppState();
      await tester.pumpWidget(
        MaterialApp(home: NotificationsScreen(appState: appState)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Community Alert'));
      await tester.pumpAndSettle();

      expect(find.byType(CommunityAlertsScreen), findsOneWidget);
      expect(find.text('Community Health Alerts'), findsOneWidget);
    });

    testWidgets('Zero overflow on compact 320x568 screen', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: NotificationsScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('New Shelter Request'), findsOneWidget);
    });
  });
}
