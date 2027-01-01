import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/View/animals/animals_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Pencil edit button is positioned directly next to animal name and opens edit modal', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: AnimalsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify animal list is rendered
    expect(find.text('My Animals'), findsOneWidget);
    expect(find.text('Gauri'), findsOneWidget);

    // Find the edit icon beside Gauri (first animal card edit button)
    // Note: Farm Count in top banner also has an edit icon, so at least 2 edit icons exist
    final editIcons = find.byIcon(Icons.edit_outlined);
    expect(editIcons, findsWidgets);

    // Get position of "Gauri" text and first animal card edit icon
    final gauriCenter = tester.getCenter(find.text('Gauri'));
    // The edit icon for Gauri is the second edit icon on screen (after Farm Count banner)
    final gauriEditIcon = editIcons.at(1);
    final iconCenter = tester.getCenter(gauriEditIcon);

    // Verify proximity: The icon is directly to the right of "Gauri" (within 90px horizontally, not 250px away!)
    expect(iconCenter.dx - gauriCenter.dx, greaterThan(0));
    expect(iconCenter.dx - gauriCenter.dx, lessThan(90));

    // Tap the edit icon next to Gauri
    await tester.tap(gauriEditIcon);
    await tester.pumpAndSettle();

    // Verify the Update Animal Details modal opens directly
    expect(find.text('Update Animal Details'), findsWidgets);
    expect(find.text('Update biometric, calving, and milk production records'), findsOneWidget);
  });
}
