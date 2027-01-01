import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pashuarogya_mobile_app/Model/animals/animal.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/View/animals/animal_profile_screen.dart';
import 'package:pashuarogya_mobile_app/View/animals/animals_screen.dart';
import 'package:pashuarogya_mobile_app/View/dashboard/dashboard_screen.dart';
import 'package:pashuarogya_mobile_app/View/marketplace/pharmacy_marketplace_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'pashuarogya_animals': '''[
        {
          "id": "COW-RESP-01",
          "name": "Lakshmi Gau Mata with Very Long Name",
          "species": "Cow",
          "breed": "Gir Pure Indigenous Dairy Breed",
          "age": "4.5 yrs",
          "gender": "Female",
          "status": "Healthy & Milking",
          "isHealthy": true,
          "tagNumber": "MH-12-849209123847",
          "calvingCount": 3,
          "dailyMilk": 14.5,
          "lactationStage": "Milking",
          "photoUrl": "assets/images/dashboard_reference.png",
          "activities": [],
          "vetRecords": [
            {
              "id": "VR-01",
              "doctorName": "Dr. Priya Sharma (B.V.Sc & A.H.)",
              "doctorRegNo": "VCI-MH-4921",
              "clinicOrHospital": "Taluka Veterinary Dispensary, Pune",
              "date": "24 Oct 2026",
              "diagnosis": "Bovine Mastitis (Early Subclinical Stage)",
              "symptoms": "Mild udder swelling, elevated somatic cell count",
              "treatment": "Cefquinome intramammary infusion for 3 consecutive days",
              "followUpDate": "29 Oct 2026"
            }
          ]
        }
      ]'''
    });
  });

  final testViewports = [
    const Size(320, 568), // Ultra-compact screen (iPhone SE 1st gen / narrow devices)
    const Size(360, 640), // Standard Android screen
    const Size(412, 915), // Modern Android tall screen
  ];

  for (final viewport in testViewports) {
    testWidgets('Zero pixel overflow on viewport ${viewport.width}x${viewport.height} for DashboardScreen',
        (tester) async {
      tester.view.physicalSize = Size(viewport.width * 2.0, viewport.height * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState();
      state.district = 'Pune';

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

      expect(tester.takeException(), isNull);
      expect(find.text('Livestock Comfort Index (THI 68)'), findsOneWidget);
    });

    testWidgets('Zero pixel overflow on viewport ${viewport.width}x${viewport.height} for AnimalsScreen',
        (tester) async {
      tester.view.physicalSize = Size(viewport.width * 2.0, viewport.height * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AnimalsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Total Registered Animals'), findsOneWidget);
    });

    testWidgets('Zero pixel overflow on viewport ${viewport.width}x${viewport.height} for AnimalProfileScreen',
        (tester) async {
      tester.view.physicalSize = Size(viewport.width * 2.0, viewport.height * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testAnimal = Animal(
        id: 'COW-RESP-01',
        name: 'Lakshmi Gau Mata with Very Long Name',
        species: 'Cow',
        breed: 'Gir Indigenous Breed',
        age: '4 yrs',
        gender: 'Female',
        status: 'Healthy',
        tagNumber: 'MH-12-849209123847',
        calvingCount: 3,
        dailyMilk: 14.5,
        lactationStage: 'Milking',
        photoUrl: 'assets/images/dashboard_reference.png',
        activities: const [],
        vetRecords: const [
          VetHealthRecord(
            id: 'VR-01',
            doctorName: 'Dr. Priya Sharma',
            doctorRegNo: 'VCI-MH-4921',
            clinicOrHospital: 'Pune Dispensary',
            date: '24 Oct 2026',
            diagnosis: 'Subclinical Mastitis',
            symptoms: 'Mild udder warmth',
            treatment: 'Intramammary Infusion',
            followUpDate: '29 Oct 2026',
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnimalProfileScreen(animal: testAnimal),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(testAnimal.name), findsOneWidget);
    });

    testWidgets('Zero pixel overflow on viewport ${viewport.width}x${viewport.height} for PharmacyMarketplaceScreen',
        (tester) async {
      tester.view.physicalSize = Size(viewport.width * 2.0, viewport.height * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: PharmacyMarketplaceScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Essential Veterinary Medicines'), findsOneWidget);
    });
  }
}
