import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Controller/animals/animals_controller.dart';
import 'package:pashuarogya_mobile_app/Model/animals/animal.dart';
import 'package:pashuarogya_mobile_app/View/milk/milk_nutrition_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Ensure clean state with at least 2 sample animals for testing
    final ctrl = AnimalsController();
    ctrl.animals.clear();
    ctrl.animals.addAll([
      Animal(
        id: 'PA-COW-001',
        name: 'Ganga',
        species: 'Cow',
        breed: 'Gir Cow',
        age: '4 years',
        dailyMilk: 12.0,
        status: 'Healthy',
      ),
      Animal(
        id: 'PA-BUF-002',
        name: 'Lakshmi',
        species: 'Buffalo',
        breed: 'Murrah Buffalo',
        age: '5 years',
        dailyMilk: 14.5,
        status: 'Healthy',
      ),
    ]);
  });

  Widget buildTestWidget({bool isDoctorMode = false, String? initialAnimalId}) {
    return MaterialApp(
      home: MilkNutritionScreen(
        isDoctorMode: isDoctorMode,
        initialAnimalId: initialAnimalId,
      ),
    );
  }

  group('Milk & Nutrition with Animal Boxes and Vet Diet Customization', () {
    testWidgets('Displays all animal boxes in 2-column grid and shows milk & diet only on tap', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Verify Screen Header
      expect(find.text('Milk & Nutrition'), findsOneWidget);

      // Verify Animal Selector Header
      expect(find.text('Select Animal:'), findsOneWidget);

      // Verify Animal Cards are rendered in 2-column grid
      expect(find.text('Ganga'), findsOneWidget);
      expect(find.text('Lakshmi'), findsOneWidget);

      // Initially, Milk Record and Nutrition tabs are NOT shown
      expect(find.text('Milk Record'), findsNothing);
      expect(find.text('Nutrition & Diet'), findsNothing);

      // Tap on second animal card (Lakshmi)
      await tester.tap(find.text('Lakshmi'));
      await tester.pumpAndSettle();

      // Now Lakshmi's Milk Record and Nutrition & Diet sections are displayed
      expect(find.text('Milk Record'), findsOneWidget);
      expect(find.text('Nutrition & Diet'), findsOneWidget);
      expect(find.textContaining('Lakshmi'), findsWidgets);

      // Tap Change Animal to return to the 2-column grid
      await tester.tap(find.textContaining('Change Animal'));
      await tester.pumpAndSettle();
      expect(find.text('Ganga'), findsOneWidget);
      expect(find.text('Lakshmi'), findsOneWidget);
    });

    testWidgets('Milk Record tab calculates total yield and saves record', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Click on Ganga to display milk record
      await tester.tap(find.text('Ganga'));
      await tester.pumpAndSettle();

      // Enter Morning and Evening milk yield
      final morningField = find.widgetWithText(TextField, 'Morning (Liters)');
      final eveningField = find.widgetWithText(TextField, 'Evening (Liters)');

      await tester.enterText(morningField, '6.5');
      await tester.enterText(eveningField, '5.5');
      await tester.pumpAndSettle();

      // Verify Total Daily Yield is calculated (6.5 + 5.5 = 12.0)
      expect(find.text('12.0 Liters'), findsWidgets);

      // Tap Save Record
      final saveButton = find.text('Save Record');
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Verify confirmation snackbar
      expect(find.textContaining('saved for Ganga'), findsOneWidget);
    });

    testWidgets('Farmer view shows read-only verified diet plan with no customize buttons', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Launch in Farmer mode
      await tester.pumpWidget(buildTestWidget(isDoctorMode: false));
      await tester.pumpAndSettle();

      // Click on Ganga to display detail view
      await tester.tap(find.text('Ganga'));
      await tester.pumpAndSettle();

      // Switch to Nutrition & Diet tab
      await tester.tap(find.text('Nutrition & Diet'));
      await tester.pumpAndSettle();

      // Verify diet items are displayed
      expect(find.text('Green Fodder'), findsOneWidget);
      expect(find.textContaining('Dry Roughage'), findsOneWidget);
      expect(find.textContaining('Compound Cattle Feed'), findsOneWidget);
      expect(find.textContaining('Chelated Mineral Mixture'), findsOneWidget);

      // Verify doctor verification is displayed
      expect(find.textContaining('Dr. Anil Kulkarni'), findsOneWidget);

      // In Farmer mode, no buttons are shown to change or request diet plan
      expect(find.text('Customize Diet Plan'), findsNothing);
      expect(find.textContaining('Request Diet Customization'), findsNothing);
    });

    testWidgets('Veterinarian doctor can customize and prescribe the diet plan', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Launch in Doctor mode
      await tester.pumpWidget(buildTestWidget(isDoctorMode: true));
      await tester.pumpAndSettle();

      // Click on Ganga to display detail view
      await tester.tap(find.text('Ganga'));
      await tester.pumpAndSettle();

      // Switch to Nutrition & Diet tab
      await tester.tap(find.text('Nutrition & Diet'));
      await tester.pumpAndSettle();

      // In Doctor mode, the doctor sees the primary Customize button
      final customizeButton = find.text('Customize Diet Plan');
      expect(customizeButton, findsOneWidget);

      // Scroll to and tap Customize button
      await tester.scrollUntilVisible(
        customizeButton,
        300.0,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(customizeButton);
      await tester.pumpAndSettle();

      // Verify Modal opens
      expect(find.textContaining('Customize Diet: Ganga'), findsOneWidget);
      final savePrescription = find.text('Save & Prescribe Diet Plan');
      expect(savePrescription, findsOneWidget);

      // Doctor updates green fodder quantity to 28 kg
      final greenField = find.widgetWithText(TextField, 'Green Fodder (kg/day)');
      await tester.enterText(greenField, '28');

      // Scroll to Save Prescription button inside bottom sheet modal
      await tester.scrollUntilVisible(
        savePrescription,
        300.0,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(savePrescription);
      await tester.pumpAndSettle();

      // Verify diet plan updated to 28 kg/day
      expect(find.text('28 kg/day'), findsOneWidget);
      expect(find.textContaining('Prescription updated'), findsOneWidget);
    });

    testWidgets('No overflow errors across compact mobile screen sizes', (tester) async {
      final viewports = [
        const Size(320, 640), // Compact mobile
        const Size(360, 640), // Standard Android
        const Size(390, 844), // iPhone
        const Size(412, 915), // Pixel
      ];

      for (int i = 0; i < viewports.length; i++) {
        final vp = viewports[i];
        tester.view.physicalSize = Size(vp.width * 2.0, vp.height * 2.0);
        tester.view.devicePixelRatio = 2.0;

        await tester.pumpWidget(buildTestWidget(isDoctorMode: i % 2 == 1));
        await tester.pumpAndSettle();

        // Check 2-column animal grid layout for overflow
        expect(tester.takeException(), isNull);

        // Tap animal to open detail view
        await tester.tap(find.text('Ganga'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Check Nutrition & Diet tab layout
        await tester.tap(find.text('Nutrition & Diet'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      tester.view.resetPhysicalSize();
    });
  });
}
