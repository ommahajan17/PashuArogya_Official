import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Model/animals/animal.dart';
import 'package:pashuarogya_mobile_app/View/preventive/automated_reminders_screen.dart';
import 'package:pashuarogya_mobile_app/View/preventive/deworming_tracker_screen.dart';
import 'package:pashuarogya_mobile_app/View/preventive/nutrition_guidance_screen.dart';
import 'package:pashuarogya_mobile_app/View/preventive/preventive_screen.dart';
import 'package:pashuarogya_mobile_app/View/preventive/seasonal_health_tips_screen.dart';
import 'package:pashuarogya_mobile_app/View/preventive/vaccination_schedule_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Animal testCow;
  late Animal testBuffalo;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    testCow = Animal(
      id: 'PA-TEST-001',
      name: 'Gauri',
      species: 'Cow',
      breed: 'Gir Cow',
      age: '3 years',
      tagNumber: 'MH-12-84920',
      status: 'Healthy',
      dailyMilk: 10.0,
      lactationStage: 'Milking',
      lastVaccine: 'FMD • Administered',
      lastDeworming: 'Albendazole • Up to date',
    );

    testBuffalo = Animal(
      id: 'PA-TEST-002',
      name: 'Shyam',
      species: 'Buffalo',
      breed: 'Murrah Buffalo',
      age: '5 years',
      tagNumber: 'MH-12-11029',
      status: 'Needs Attention',
      dailyMilk: 0.0,
      lactationStage: 'N/A',
      lastVaccine: 'HS & BQ • Administered',
      lastDeworming: 'Fenbendazole • Scheduled',
    );
  });

  group('Preventive Care - Animal Selection & Switching Tests', () {
    testWidgets('Opens animal selection list first when no animal is preselected', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: PreventiveCareScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Check header and banner
      expect(find.text('Select Animal'), findsOneWidget);
      expect(find.text('Preventive Care'), findsOneWidget);
      expect(find.textContaining('Select an animal first'), findsOneWidget);
      expect(find.text('Your Registered Animals'), findsOneWidget);

      // Verify default animals in AnimalsController are shown
      expect(find.text('Gauri'), findsOneWidget);
      expect(find.text('Shyam'), findsOneWidget);
      expect(find.text('Laxmi'), findsOneWidget);
    });

    testWidgets('Search field filters the animal list', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: PreventiveCareScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);

      // Search for 'Murrah'
      await tester.enterText(searchField, 'Murrah');
      await tester.pumpAndSettle();

      expect(find.text('Shyam'), findsOneWidget);
      expect(find.text('Gauri'), findsNothing);
      expect(find.text('Laxmi'), findsNothing);
    });

    testWidgets('Tapping an animal opens personalized Preventive Care dashboard', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: PreventiveCareScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on Gauri's card
      await tester.tap(find.text('Gauri'));
      await tester.pumpAndSettle();

      // Verify dashboard shows Gauri's personalized view
      expect(find.text('Keep Gauri healthy'), findsOneWidget);
      // Verify Change Animal button and recycle icon are removed
      expect(find.text('Change Animal'), findsNothing);
      expect(find.byIcon(Icons.sync_rounded), findsNothing);

      // Verify Keep Gauri healthy banner is rendered before Gauri's tag details in the widget tree
      final bannerTop = tester.getTopLeft(find.text('Keep Gauri healthy')).dy;
      final animalTagTop = tester.getTopLeft(find.textContaining('Tag: MH-12-84920')).dy;
      expect(bannerTop, lessThan(animalTagTop));

      // Verify 5 care modules are present
      expect(find.text('Vaccination Schedule'), findsOneWidget);
      expect(find.text('Deworming Tracker'), findsOneWidget);
      expect(find.text('Seasonal Health Tips'), findsOneWidget);
      expect(find.text('Nutrition Guidance'), findsOneWidget);
      expect(find.text('Automated Reminders'), findsOneWidget);
    });

    testWidgets('Tapping back button returns to selection list, and tapping animal card allows switching', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: PreventiveCareScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Select Gauri
      await tester.tap(find.text('Gauri'));
      await tester.pumpAndSettle();
      expect(find.text('Keep Gauri healthy'), findsOneWidget);

      // Tap back button in AppBar to return to animal selection
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Should return to animal list with Select Animal banner
      expect(find.text('Select Animal'), findsOneWidget);
      expect(find.text('Shyam'), findsOneWidget);

      // Select Shyam
      await tester.tap(find.text('Shyam'));
      await tester.pumpAndSettle();

      // Verify dashboard updated to Shyam
      expect(find.text('Keep Shyam healthy'), findsOneWidget);

      // Tap on Shyam's animal card to open picker sheet and switch to Gauri
      await tester.tap(find.textContaining('Tag: MH-12-11029'));
      await tester.pumpAndSettle();

      expect(find.text('Select Animal for Preventive Care'), findsOneWidget);
      await tester.tap(find.text('Gauri').last);
      await tester.pumpAndSettle();

      expect(find.text('Keep Gauri healthy'), findsOneWidget);
    });

    testWidgets('Responsive test - renders without overflow on compact 320x568 screen', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: PreventiveCareScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Selection screen on compact display
      expect(find.text('Preventive Care'), findsOneWidget);
      expect(find.text('Select Animal'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Tap on Gauri
      await tester.tap(find.text('Gauri'));
      await tester.pumpAndSettle();

      // Dashboard on compact display
      expect(find.text('Keep Gauri healthy'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Dedicated Preventive Care Detail Pages Tests', () {
    testWidgets('VaccinationScheduleScreen renders national schedule & records vaccine', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: VaccinationScheduleScreen(animal: testCow),
        ),
      );
      await tester.pumpAndSettle();

      // National programme titles
      expect(find.text('Vaccination Schedule'), findsOneWidget);
      expect(find.text('National Livestock Mission (NADCP)'), findsOneWidget);
      expect(find.text('FMD (Foot & Mouth Disease)'), findsOneWidget);
      expect(find.text('HS (Hemorrhagic Septicemia)'), findsOneWidget);

      // Tap Record Vaccination button to open modal sheet
      await tester.tap(find.text('Record Vaccination'));
      await tester.pumpAndSettle();

      expect(find.text('Record Vaccination for Gauri'), findsOneWidget);
      final saveBtn = find.text('Save Record');
      expect(saveBtn, findsOneWidget);

      // Save vaccination
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining('successfully recorded for Gauri'), findsOneWidget);
    });

    testWidgets('DewormingTrackerScreen calculates dose and records deworming', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: DewormingTrackerScreen(animal: testCow),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Deworming Tracker'), findsOneWidget);
      expect(find.text('Weight-Based Dosage Calculator'), findsOneWidget);
      expect(find.textContaining('Calculated Recommended Dose:'), findsOneWidget);
      expect(find.text('Pregnancy Safe ✓'), findsOneWidget);

      // Open Record Deworming modal
      await tester.tap(find.text('Record Deworming'));
      await tester.pumpAndSettle();

      expect(find.text('Record Deworming for Gauri'), findsOneWidget);
      final saveBtn = find.text('Save Record');
      expect(saveBtn, findsOneWidget);

      // Save record
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining('recorded for Gauri!'), findsOneWidget);
    });

    testWidgets('SeasonalHealthTipsScreen allows switching seasonal tabs and checking items', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: SeasonalHealthTipsScreen(animal: testCow),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Seasonal Health Tips'), findsOneWidget);
      expect(find.textContaining('Summer Season'), findsOneWidget);

      // Switch to Monsoon tab
      await tester.tap(find.text('Monsoon'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Monsoon Season'), findsOneWidget);
      expect(find.text('Slaked Lime Floor Dusting'), findsOneWidget);

      // Switch to Winter tab
      await tester.tap(find.text('Winter'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Winter Season'), findsOneWidget);
      expect(find.text('Windbreak Curtains at Night'), findsOneWidget);
    });

    testWidgets('NutritionGuidanceScreen displays ration formulation and slider', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: NutritionGuidanceScreen(animal: testCow),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nutrition Guidance'), findsOneWidget);
      expect(find.text('Adjust Daily Milk Yield'), findsOneWidget);
      expect(find.text('Green Fodder'), findsOneWidget);
      expect(find.text('Dry Roughage'), findsOneWidget);
      expect(find.text('Concentrate Feed'), findsOneWidget);
    });

    testWidgets('AutomatedRemindersScreen toggles channels and triggers test alert', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AutomatedRemindersScreen(animal: testCow),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Automated Reminders'), findsOneWidget);
      expect(find.text('Delivery Channels'), findsOneWidget);
      expect(find.text('Push Notifications (FCM)'), findsOneWidget);
      expect(find.text('WhatsApp Alerts'), findsOneWidget);
      expect(find.text('SMS Alerts'), findsOneWidget);

      // Scroll to Send Test Reminder and tap
      final sendBtn = find.text('Send Test Reminder');
      await tester.scrollUntilVisible(sendBtn, 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(sendBtn);
      await tester.pumpAndSettle();

      expect(find.text('PashuArogya Alert: Gauri'), findsOneWidget);
    });
  });

  group('Compact Screen Responsiveness (Zero Overflow Tests)', () {
    testWidgets('PreventiveCareScreen has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: PreventiveCareScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('VaccinationScheduleScreen has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: VaccinationScheduleScreen(animal: testCow),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('DewormingTrackerScreen has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: DewormingTrackerScreen(animal: testBuffalo),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('SeasonalHealthTipsScreen has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: SeasonalHealthTipsScreen(animal: testCow),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('NutritionGuidanceScreen has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: NutritionGuidanceScreen(animal: testCow),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('AutomatedRemindersScreen has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AutomatedRemindersScreen(animal: testCow),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
