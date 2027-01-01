import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Controller/animals/animals_controller.dart';
import 'package:pashuarogya_mobile_app/Model/animals/animal.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Services/offline_sync_service.dart';
import 'package:pashuarogya_mobile_app/View/animals/animal_profile_screen.dart';
import 'package:pashuarogya_mobile_app/View/animals/animals_screen.dart';
import 'package:pashuarogya_mobile_app/View/health/health_timeline_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OfflineSyncService().clearForTesting();
  });

  group('OfflineSyncService & AnimalsController Production Tests', () {
    test('AnimalsController starts empty without fake animals and finds added animal by name', () {
      final controller = AnimalsController()..clearSession();
      expect(controller.animals, isEmpty);

      controller.add(
        Animal(
          id: 'PA-COW-000124',
          name: 'Gauri',
          species: 'Cow',
          breed: 'Gir Cow',
          age: '3 years',
          gender: 'Female',
          status: 'Healthy',
        ),
      );
      expect(controller.animals.isNotEmpty, isTrue);

      final gauri = controller.findByName('Gauri');
      expect(gauri, isNotNull);
      expect(gauri!.species, 'Cow');
      expect(gauri.breed, 'Gir Cow');

      final defaultA = controller.defaultAnimal;
      expect(defaultA, isNotNull);
      expect(defaultA!.name, 'Gauri');
    });

    test('AnimalsController adds new animal to top of list with calving and children records', () {
      final controller = AnimalsController();
      final newAnimal = Animal(
        id: 'PA-TEST-001',
        name: 'Nandi',
        species: 'Cow',
        breed: 'Gir Cow',
        age: '4 years',
        gender: 'Female',
        tagNumber: 'MH-12-77777',
        status: 'Healthy',
        dailyMilk: 11.5,
        calvingCount: 2,
        calvesRecords: '1 female calf (1 yr), 1 male calf (3 mo)',
        lactationStage: 'Milking',
      );

      controller.add(newAnimal);
      expect(controller.animals.first.id, 'PA-TEST-001');
      expect(controller.animals.first.name, 'Nandi');
      expect(controller.animals.first.tagNumber, 'MH-12-77777');
      expect(controller.animals.first.calvingCount, 2);
      expect(controller.animals.first.calvesRecords, contains('1 female calf'));
      expect(controller.animals.first.dailyMilk, 11.5);
    });

    test('AnimalsController updates animal details properly', () {
      final controller = AnimalsController();
      final target = controller.animals.first;
      final updated = target.copyWith(
        name: 'Updated Name',
        age: '5 years',
        dailyMilk: 14.0,
        calvingCount: 3,
        calvesRecords: 'Calf 1, Calf 2, Calf 3',
        status: 'Needs Attention',
      );

      controller.update(updated);
      final found = controller.findById(target.id);
      expect(found, isNotNull);
      expect(found!.name, 'Updated Name');
      expect(found.age, '5 years');
      expect(found.dailyMilk, 14.0);
      expect(found.calvingCount, 3);
      expect(found.status, 'Needs Attention');
    });

    test('AnimalsController adds clinical records and updates animal activity', () {
      final controller = AnimalsController();
      final target = controller.animals.first;

      // 1. Log vaccination
      controller.recordVaccination(
        target.id,
        vaccineName: 'FMD Booster',
        date: '27/10/2026',
      );
      final afterVaccine = controller.findById(target.id)!;
      expect(afterVaccine.lastVaccine, contains('FMD Booster'));
      expect(afterVaccine.activities.first.title, contains('FMD Booster'));

      // 2. Log deworming
      controller.recordDeworming(
        target.id,
        medicine: 'Ivermectin',
        date: '27/10/2026',
      );
      final afterDeworming = controller.findById(target.id)!;
      expect(afterDeworming.lastDeworming, contains('Ivermectin'));

      // 3. Log milk yield
      controller.recordMilk(
        target.id,
        morningYield: 6.0,
        eveningYield: 5.0,
        date: '27/10/2026',
      );
      final afterMilk = controller.findById(target.id)!;
      expect(afterMilk.dailyMilk, 11.0);

      // 4. Log calving birth
      final initialCalvings = afterMilk.calvingCount;
      controller.recordCalving(
        target.id,
        calfGender: 'Female',
        calfName: 'Ganga 2',
        date: '27/10/2026',
      );
      final afterCalving = controller.findById(target.id)!;
      expect(afterCalving.calvingCount, initialCalvings + 1);
      expect(afterCalving.calvesRecords, contains('Ganga 2'));
    });

    test('Newly registered animal has zero static activities and zero static vet records', () {
      final freshCow = Animal(
        id: 'PA-TEST-ZERO',
        name: 'Rani',
        species: 'Cow',
        breed: 'Gir Cow',
        age: '3 years',
      );
      expect(freshCow.activities.isEmpty, isTrue);
      expect(freshCow.vetRecords.isEmpty, isTrue);
      expect(freshCow.lastVaccine, 'None recorded');
      expect(freshCow.lastDeworming, 'None recorded');
    });

    test('Veterinary Doctor records clinical examination, prescription, and updates animal health', () {
      final controller = AnimalsController();
      final target = controller.animals.first;

      controller.recordVeterinaryCheckup(
        target.id,
        doctorName: 'Dr. Suresh Patil (MVSc Surgery)',
        doctorRegNo: 'VCI-MH-2024-8891',
        clinicOrHospital: 'Government Veterinary Dispensary, Pune',
        date: '27/10/2026',
        diagnosis: 'Sub-acute Mastitis (Left quarter)',
        symptoms: 'Mild swelling, temperature 102.5 F, reduced milk flow',
        treatment: 'Intramammary Infusion (Cloxacillin) + Meloxicam 15ml IM',
        followUpDate: '30/10/2026',
        notes: 'Strict udder hygiene advised. Discard milk for 72 hours withdrawal period.',
        animalStatus: 'Under Treatment',
      );

      final updated = controller.findById(target.id)!;
      expect(updated.status, 'Under Treatment');
      expect(updated.vetRecords.length, 1);
      final record = updated.vetRecords.first;
      expect(record.doctorName, 'Dr. Suresh Patil (MVSc Surgery)');
      expect(record.doctorRegNo, 'VCI-MH-2024-8891');
      expect(record.diagnosis, 'Sub-acute Mastitis (Left quarter)');
      expect(record.treatment, contains('Intramammary Infusion'));
      expect(record.followUpDate, '30/10/2026');
      expect(record.isVerifiedByVet, isTrue);

      // Check activity was dynamically recorded
      expect(updated.activities.any((a) => a.title.contains('Sub-acute Mastitis')), isTrue);
      expect(updated.activities.any((a) => a.title.contains('Dr. Suresh Patil')), isTrue);
    });

    test('Farm capacity synchronizes from farmer registration string', () {
      final controller = AnimalsController();
      controller.syncFarmCapacity('8 Cows, 4 Buffaloes');
      expect(controller.farmCapacity, 12);

      controller.setFarmCapacity(15);
      expect(controller.farmCapacity, 15);
    });

    test('OfflineSyncService never reports queued work as synced without an adapter', () async {
      final syncService = OfflineSyncService();
      expect(syncService.pendingCount, 0);

      final action = await syncService.enqueue(
        entityType: 'ANIMAL_CREATION',
        payload: {
          'animal_code': 'PA-TEST-999',
          'name': 'Kapila',
        },
      );

      expect(action.clientRequestId.isNotEmpty, isTrue);
      expect(action.status, SyncStatus.pending);
      expect(syncService.pendingCount, 1);

      await syncService.triggerSync();
      expect(syncService.pendingCount, 1);
      expect(syncService.queue.first.status, SyncStatus.blocked);
      expect(syncService.queue.first.failureReason, isNotNull);
    });
  });

  group('Email & Google Authentication Production Tests', () {
    test('AppState manages real email and Google sign in states', () async {
      final state = AppState();
      await state.load();
      expect(state.email, isNull);
      expect(state.authenticated, isFalse);

      await state.loginWithEmail('farmer@gmail.com');
      expect(state.email, 'farmer@gmail.com');
      expect(state.authenticated, isTrue);

      await state.updateProfile(
        name: 'Suresh More',
        villageName: 'Baramati',
        districtName: 'Pune',
      );
      expect(state.displayName, 'Suresh More');
      expect(state.village, 'Baramati');
      expect(state.district, 'Pune');

      await state.signOut();
      expect(state.authenticated, isFalse);
      expect(state.email, isNull);
      expect(state.displayName, isNull);
    });

    test('AppState stores Google profile authentication information', () async {
      final state = AppState();
      await state.loginWithGoogle(
        userEmail: 'dr.priya@gmail.com',
        name: 'Dr. Priya Sharma',
        photo: 'https://lh3.googleusercontent.com/avatar123',
      );
      expect(state.authenticated, isTrue);
      expect(state.email, 'dr.priya@gmail.com');
      expect(state.displayName, 'Dr. Priya Sharma');
      expect(state.photoUrl, 'https://lh3.googleusercontent.com/avatar123');
    });

    testWidgets('AnimalsScreen pumps and renders cleanly with action button', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AnimalsScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('My Animals'), findsOneWidget);
      expect(find.text('Add Animal'), findsOneWidget);

      // Verify second layout pass behaves with no render box exceptions
      await tester.pumpWidget(
        const MaterialApp(
          home: AnimalsScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('My Animals'), findsOneWidget);
    });

    testWidgets('AnimalsScreen AppBar Add Animal button renders cleanly with theme constraints', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ),
          home: const AnimalsScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('My Animals'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(find.text('Add Animal'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AnimalsScreen back button triggers onBack callback', (tester) async {
      bool backTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: AnimalsScreen(
            onBack: () => backTapped = true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(backTapped, isTrue);
    });

    testWidgets('AnimalsScreen shows honest empty state when backend has no session', (tester) async {
      final controller = AnimalsController()..clearSession();
      await tester.pumpWidget(
        const MaterialApp(
          home: AnimalsScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('My Animals'), findsOneWidget);
      expect(find.text('Animal records are unavailable'), findsOneWidget);
      expect(find.text('Add Animal'), findsOneWidget);
      controller.clearSession();
    });

    testWidgets('HealthTimelineScreen requires a backend-linked animal passport', (tester) async {
      final freshAnimal = Animal(
        id: 'PA-CLEAN-001',
        name: 'Ganga',
        species: 'Cow',
        age: '2.5 years',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: HealthTimelineScreen(animal: freshAnimal),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('This animal is not linked to a backend health passport.'),
        findsOneWidget,
      );
    });

    testWidgets('AnimalProfileScreen restricts doctor records to read-only for farmers', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final animal = Animal(
        id: 'PA-TEST-FARMER',
        name: 'Gauri',
        species: 'Cow',
        breed: 'Gir Cow',
        age: '4 years',
      );

      // Farmer View (isDoctorView: false)
      await tester.pumpWidget(
        MaterialApp(
          home: AnimalProfileScreen(animal: animal, isDoctorView: false),
        ),
      );
      await tester.pumpAndSettle();

      // Card says Doctor Records with View Only
      expect(find.text('Doctor Records'), findsOneWidget);
      expect(find.text('Doctor Verified Only'), findsOneWidget);

      // + Add Checkup and Add Doctor Checkup Record buttons are NOT displayed for farmers
      expect(find.text('+ Add Checkup'), findsNothing);
      expect(find.text('Add Doctor Checkup Record'), findsNothing);

      // Instead, farmer can request consultation
      expect(find.text('Request Vet Consultation / Visit'), findsOneWidget);
    });

    testWidgets('AnimalProfileScreen allows adding checkups in doctor mode', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final animal = Animal(
        id: 'PA-TEST-DOC',
        name: 'Gauri',
        species: 'Cow',
        breed: 'Gir Cow',
        age: '4 years',
      );

      // Doctor View (isDoctorView: true)
      await tester.pumpWidget(
        MaterialApp(
          home: AnimalProfileScreen(animal: animal, isDoctorView: true),
        ),
      );
      await tester.pumpAndSettle();

      // Card says Vet Health Check with Add (+)
      expect(find.text('Vet Health Check'), findsOneWidget);
      expect(find.text('+ Add Checkup'), findsOneWidget);
      expect(find.text('Add Doctor Checkup Record'), findsOneWidget);
    });
  });
}
