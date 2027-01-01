import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pashuarogya_mobile_app/Model/vet/farmer_location_model.dart';
import 'package:pashuarogya_mobile_app/View/vet/farmer_location_map_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_cases_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_consult_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_schedule_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Veterinarian Farmer Location & Directions Map Tests', () {
    testWidgets('Cases section shows farmer location and navigates to map with directions', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: VetCasesScreen()),
      );
      await tester.pumpAndSettle();

      // Verify first case shows Suresh More's location and Directions action
      expect(find.textContaining('Suresh More'), findsWidgets);
      expect(find.text('Directions'), findsWidgets);

      // Tap Directions on the first case card (Suresh More - Chakan)
      await tester.tap(find.text('Directions').first);
      await tester.pumpAndSettle();

      // Verify FarmerLocationMapScreen opens with interactive FlutterMap & route directions
      expect(find.byType(FarmerLocationMapScreen), findsOneWidget);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Route to Suresh More'), findsOneWidget);
      expect(find.textContaining('Chakan'), findsWidgets);
      expect(find.text('Start Navigation'), findsOneWidget);
      expect(find.text('Call Farmer'), findsOneWidget);

      // Verify travel mode toggle and directions section
      expect(find.text('Vet Van / Car'), findsOneWidget);
      expect(find.text('Two-Wheeler'), findsOneWidget);
      await tester.tap(find.text('Two-Wheeler'));
      await tester.pumpAndSettle();

      final directionsHeader = find.text('Directions to Reach Farm');
      await tester.ensureVisible(directionsHeader);
      await tester.pumpAndSettle();
      expect(directionsHeader, findsOneWidget);

      // Return to Cases and verify Review Case opens Case Details with Owner map button
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Review Case').first);
      await tester.pumpAndSettle();
      expect(find.text('Case Details'), findsOneWidget);

      await tester.tap(find.byKey(const Key('case_detail_tab_3')));
      await tester.pumpAndSettle();
      expect(find.text('View Farm Location & Directions'), findsOneWidget);

      await tester.tap(find.text('View Farm Location & Directions'));
      await tester.pumpAndSettle();
      expect(find.byType(FarmerLocationMapScreen), findsOneWidget);
    });

    testWidgets('Consult section shows farmer directions in Live Queue and Farmer Chat', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: VetConsultScreen()),
      );
      await tester.pumpAndSettle();

      // 1. Live Queue tab: verify Directions button opens farmer's route map
      expect(find.text('Suresh More'), findsOneWidget);
      expect(find.text('Directions'), findsWidgets);

      await tester.tap(find.text('Directions').first);
      await tester.pumpAndSettle();

      expect(find.byType(FarmerLocationMapScreen), findsOneWidget);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Route to Suresh More'), findsOneWidget);

      // Go back to Consult screen
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // 2. Switch to Farmer Chat tab and open directions for a farmer
      await tester.tap(find.text('Farmer Chat (4)'));
      await tester.pumpAndSettle();

      final chatMapButtons = find.byTooltip('Farmer Location & Directions');
      expect(chatMapButtons, findsWidgets);

      await tester.tap(chatMapButtons.first);
      await tester.pumpAndSettle();

      expect(find.byType(FarmerLocationMapScreen), findsOneWidget);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Route to Suresh More'), findsOneWidget);
    });

    testWidgets('Schedule section opens scheduled case locations on map with directions & visit switcher', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: VetScheduleScreen()),
      );
      await tester.pumpAndSettle();

      // Verify both In-Clinic/Farm Visit and Video Consult slots expose Map & Directions
      expect(find.text('View Farm Map & Directions'), findsWidgets);
      expect(find.text('Map & Directions'), findsWidgets);
      expect(find.byTooltip('View Scheduled Locations on Map'), findsOneWidget);

      // Tap View Farm Map & Directions on Ramesh Patil (09:30 AM slot)
      await tester.tap(find.text('View Farm Map & Directions').first);
      await tester.pumpAndSettle();

      expect(find.byType(FarmerLocationMapScreen), findsOneWidget);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Route to Ramesh Patil'), findsOneWidget);

      // Verify scheduled visit switcher chips allow jumping to another scheduled farmer
      final sureshChip = find.text('11:15 AM • Suresh');
      await tester.ensureVisible(sureshChip);
      await tester.pumpAndSettle();
      expect(sureshChip, findsOneWidget);
      await tester.tap(sureshChip);
      await tester.pumpAndSettle();

      expect(find.text('Route to Suresh More'), findsOneWidget);
    });

    testWidgets('FarmerLocationMapScreen adapts cleanly to Dark Mode without overflow', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const FarmerLocationMapScreen(
            location: FarmerLocationDirectory.ganpatRao,
            enableLiveNetwork: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Route to Ganpat Rao'), findsOneWidget);
      expect(find.text('Start Navigation'), findsOneWidget);
      expect(find.text('Directions to Reach Farm'), findsOneWidget);
    });
  });
}
