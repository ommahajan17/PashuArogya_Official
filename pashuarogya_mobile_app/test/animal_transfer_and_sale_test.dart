import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pashuarogya_mobile_app/Controller/animals/animals_controller.dart';
import 'package:pashuarogya_mobile_app/Model/animals/animal.dart';
import 'package:pashuarogya_mobile_app/View/animals/animal_profile_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'animal profile opens a backend transfer request without demo buyers',
    (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final cow = Animal(
        id: 'PA-UI-COW-99',
        name: 'Gauri Gau',
        species: 'Cow',
        breed: 'Gir Cow',
        age: '4 years',
      );
      AnimalsController().add(cow);

      await tester.pumpWidget(
        MaterialApp(home: AnimalProfileScreen(animal: cow)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Request Transfer'), findsOneWidget);
      expect(find.text('Request Animal Ownership Transfer'), findsOneWidget);

      await tester.tap(find.text('Request Transfer'));
      await tester.pumpAndSettle();

      expect(find.text('Request animal ownership transfer'), findsOneWidget);
      expect(find.text('Recipient farmer mobile number'), findsOneWidget);
      expect(find.text('Send transfer request'), findsOneWidget);
      expect(find.text('Ramesh Patil'), findsNothing);
      expect(find.text('Patil Organic Dairy & Breeding Farm'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
