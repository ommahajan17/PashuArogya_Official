import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Controller/animals/animals_controller.dart';
import 'package:pashuarogya_mobile_app/Model/animals/animal.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/View/dashboard/dashboard_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Language Switcher & Dynamic Herd Health Tests', () {
    late AppState state;
    late AnimalsController controller;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      state = AppState();
      state.language = 'English';
      controller = AnimalsController();
    });

    testWidgets('Dashboard header has no language or theme toggle buttons, only notifications', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              state: state,
              onNavigate: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Ensure language change button and theme toggle are removed from dashboard
      expect(find.byIcon(Icons.g_translate_rounded), findsNothing);
      expect(find.byIcon(Icons.dark_mode_outlined), findsNothing);
      expect(find.byIcon(Icons.light_mode_rounded), findsNothing);
      // Notification icon is present
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    });

    testWidgets('Herd Health dynamically adapts to live animal records', (tester) async {
      // Clear animals list to test empty herd state
      controller.animals.clear();
      await controller.setFarmCapacity(4, persist: false);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              state: state,
              onNavigate: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Empty state should display 0/4 registered
      expect(find.text('Herd Health: 0/4 Registered'), findsOneWidget);
      expect(find.text('+ Add Cattle'), findsOneWidget);

      // Add a healthy cow
      controller.animals.add(
        Animal(
          id: 'TEST-001',
          name: 'Kapila',
          species: 'Cow',
          breed: 'Gir',
          age: '4 years',
          gender: 'Female',
          status: 'Healthy',
          photoUrl: 'assets/images/dashboard_reference.png',
        ),
      );
      controller.notifyListeners();
      await tester.pumpAndSettle();

      // Should now show 1/1 Healthy (100% Fit)
      expect(find.text('Herd Health: 1/1 Healthy'), findsOneWidget);
      expect(find.text('100% Fit'), findsOneWidget);

      // Add another animal that needs attention
      controller.animals.add(
        Animal(
          id: 'TEST-002',
          name: 'Radha',
          species: 'Cow',
          breed: 'Sahiwal',
          age: '3 years',
          gender: 'Female',
          status: 'Under Treatment',
          photoUrl: 'assets/images/dashboard_reference.png',
        ),
      );
      controller.notifyListeners();
      await tester.pumpAndSettle();

      // Should now show 1/2 Healthy and 1 Attention badge
      expect(find.text('Herd Health: 1/2 Healthy'), findsOneWidget);
      expect(find.text('1 Attention'), findsOneWidget);
      expect(find.text('1 cattle requires veterinary attention'), findsOneWidget);
    });
  });
}
