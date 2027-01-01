import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pashuarogya_mobile_app/Controller/animals/animals_controller.dart';
import 'package:pashuarogya_mobile_app/Model/animals/animal.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/View/animals/animal_profile_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AnimalsController()
      ..clearSession()
      ..add(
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
  });

  group('Animal Profile - Doctor Permissions & Medical CRUD', () {
    test('AnimalsController allows doctor to update and delete veterinary checkup records', () {
      final controller = AnimalsController();
      final initialAnimal = controller.animals.first;

      // Add a checkup record
      controller.recordVeterinaryCheckup(
        initialAnimal.id,
        doctorName: 'Dr. Test Vet',
        diagnosis: 'Acute Mastitis',
        treatment: 'Inj. Ceftriaxone',
        symptoms: 'Swollen quarter',
        date: '09/11/2026',
        animalStatus: 'Under Treatment',
      );

      final updatedAnimal = controller.findById(initialAnimal.id)!;
      expect(updatedAnimal.vetRecords.isNotEmpty, isTrue);
      final checkup = updatedAnimal.vetRecords.first;
      expect(checkup.diagnosis, 'Acute Mastitis');
      expect(updatedAnimal.status, 'Under Treatment');

      // Update the checkup record
      final modifiedCheckup = checkup.copyWith(
        diagnosis: 'Resolved Mastitis',
        treatment: 'Teat dip & rest',
      );
      controller.updateVeterinaryCheckup(initialAnimal.id, modifiedCheckup, animalStatus: 'Healthy');

      final afterUpdate = controller.findById(initialAnimal.id)!;
      expect(afterUpdate.vetRecords.first.diagnosis, 'Resolved Mastitis');
      expect(afterUpdate.status, 'Healthy');

      // Delete the checkup record
      controller.deleteVeterinaryCheckup(initialAnimal.id, modifiedCheckup.id);
      final afterDelete = controller.findById(initialAnimal.id)!;
      expect(afterDelete.vetRecords.any((v) => v.id == modifiedCheckup.id), isFalse);
    });

    test('AnimalsController allows doctor to update and delete vaccination and deworming records', () {
      final controller = AnimalsController();
      final animal = controller.animals.first;

      // Record a vaccination
      controller.recordVaccination(
        animal.id,
        vaccineName: 'FMD',
        date: '01/10/2026',
      );
      var current = controller.findById(animal.id)!;
      final vaccineActIndex = current.activities.indexWhere((a) => a.type == ActivityType.vaccine);
      expect(vaccineActIndex, isNot(-1));

      // Doctor updates vaccination
      controller.updateVaccination(
        animal.id,
        activityIndex: vaccineActIndex,
        vaccineName: 'Lumpy Skin Disease',
        date: '05/10/2026',
      );
      current = controller.findById(animal.id)!;
      expect(current.activities[vaccineActIndex].title, contains('Lumpy Skin Disease'));
      expect(current.lastVaccine, contains('Lumpy Skin Disease'));

      // Doctor deletes vaccination activity
      controller.deleteActivity(animal.id, vaccineActIndex);
      current = controller.findById(animal.id)!;
      expect(current.activities.any((a) => a.title.contains('Lumpy Skin Disease')), isFalse);
    });

    testWidgets('Doctor cannot edit animal personal information on AnimalProfileScreen', (tester) async {
      final appState = AppState();
      appState.setRole(UserRole.veterinarian);

      final controller = AnimalsController();
      final testAnimal = controller.animals.first;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: AnimalProfileScreen(
            animal: testAnimal,
            isDoctorView: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify "View Animal Details (Read-Only)" button is shown instead of "Update Details"
      expect(find.text('View Animal Details (Read-Only)'), findsOneWidget);
      expect(find.text('Update Details'), findsNothing);

      // Verify Sell & Transfer button is hidden for doctor
      expect(find.text('Sell & Transfer'), findsNothing);

      // Tap on View Animal Details (Read-Only) button
      await tester.tap(find.text('View Animal Details (Read-Only)'));
      await tester.pumpAndSettle();

      // Verify read-only notice is displayed
      expect(find.text('Owner Managed Details • Read-Only for Veterinary Doctor'), findsOneWidget);

      // Verify "Edit Details" button is NOT present in the dialog
      expect(find.text('Edit Details'), findsNothing);
      expect(find.text('Close'), findsOneWidget);

      // Close dialog
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Verify section subtitle indicates doctor clinical capabilities
      expect(find.text('Medical: Add, edit & delete'), findsOneWidget);
    });
  });
}

