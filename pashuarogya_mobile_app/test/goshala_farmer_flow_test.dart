import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Model/animals/animal.dart';
import 'package:pashuarogya_mobile_app/Model/goshala/goshala_model.dart';
import 'package:pashuarogya_mobile_app/Services/goshala_notification_service.dart';
import 'package:pashuarogya_mobile_app/View/goshala/goshala_details_screen.dart';
import 'package:pashuarogya_mobile_app/View/goshala/goshala_screen.dart';
import 'package:pashuarogya_mobile_app/View/goshala/shelter_request_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Goshala testGoshala;
  late Animal testCow;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GoshalaNotificationService.instance.resetForTesting();
    testGoshala = GoshalaData.getGoshalas().first;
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
    );
  });

  group('Find Goshala (Discovery List Screen) Tests', () {
    testWidgets('Renders search, filters and 4 screenshot goshalas', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: GoshalaScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Top bar & Search
      expect(find.text('Find Goshala'), findsOneWidget);
      expect(find.text('Search by location, name or services'), findsOneWidget);

      // Filter chips
      expect(find.text('Near You'), findsOneWidget);
      expect(find.text('Nearer'), findsOneWidget);
      expect(find.text('With Shelter'), findsOneWidget);
      expect(find.text('Available'), findsWidgets);

      // Screenshot Goshalas
      expect(find.text('Shree Gau Seva Goshala'), findsOneWidget);
      expect(find.text('Krishna Goshala'), findsOneWidget);
      expect(find.text('Sanatan Goshala'), findsOneWidget);
      expect(find.text('Jeev Dayaa Goshala'), findsOneWidget);

      // Status badges
      expect(find.text('Shelter Available'), findsOneWidget);
      expect(find.text('Limited Capacity'), findsOneWidget);
      expect(find.text('Available'), findsWidgets);
    });

    testWidgets('Search query filters the goshala list', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: GoshalaScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Search for 'Krishna'
      await tester.enterText(find.byType(TextField), 'Krishna');
      await tester.pumpAndSettle();

      expect(find.text('Krishna Goshala'), findsOneWidget);
      expect(find.text('Shree Gau Seva Goshala'), findsNothing);
    });

    testWidgets('Tapping favorite heart icon toggles favorite state', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: GoshalaScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final firstHeart = find.byIcon(Icons.favorite_border_rounded).first;
      await tester.tap(firstHeart);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite_rounded), findsAtLeastNWidgets(1));
    });

    testWidgets('Tapping Goshala card navigates to GoshalaDetailsScreen', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: GoshalaScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Shree Gau Seva Goshala'));
      await tester.pumpAndSettle();

      expect(find.text('Goshala Details'), findsOneWidget);
      expect(find.text('Shelter Support'), findsOneWidget);
      expect(find.text('Request Support'), findsOneWidget);
    });
  });

  group('Goshala Details Screen Tests', () {
    testWidgets('Renders hero banner, tags, facilities and tabs', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: GoshalaDetailsScreen(goshala: testGoshala),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Goshala Details'), findsOneWidget);
      expect(find.text('Shree Gau Seva Goshala'), findsOneWidget);
      expect(find.text('4.8'), findsOneWidget);
      expect(find.text('(120 reviews)'), findsOneWidget);

      // Service tags
      expect(find.text('Shelter Support'), findsOneWidget);
      expect(find.text('Veterinary Care'), findsWidgets);
      expect(find.text('Food & Nutrition'), findsWidgets);
      expect(find.text('Adoption Programs'), findsOneWidget);

      // Tab bar
      expect(find.text('About'), findsOneWidget);
      expect(find.text('Photos'), findsOneWidget);
      expect(find.text('Facilities'), findsWidgets);
      expect(find.text('Reviews'), findsOneWidget);

      // Facilities values in About tab
      expect(find.text('150 animals'), findsOneWidget);
      expect(find.text('Available'), findsWidgets);

      // Bottom buttons
      expect(find.text('Call'), findsOneWidget);
      expect(find.text('Request Support'), findsOneWidget);
    });

    testWidgets('Tab switching changes content to Photos, Facilities, Reviews', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: GoshalaDetailsScreen(goshala: testGoshala),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Photos
      await tester.tap(find.text('Photos'));
      await tester.pumpAndSettle();
      expect(find.text('Sanctuary & Cattle Enclosures'), findsOneWidget);

      // Switch to Facilities tab
      await tester.tap(find.text('Facilities').first);
      await tester.pumpAndSettle();
      expect(find.text('Detailed On-Site Amenities'), findsOneWidget);

      // Switch to Reviews tab
      await tester.tap(find.text('Reviews'));
      await tester.pumpAndSettle();
      expect(find.text('Farmer Feedback'), findsOneWidget);
    });

    testWidgets('Tapping Call opens Call confirmation dialog', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: GoshalaDetailsScreen(goshala: testGoshala),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Call'));
      await tester.pumpAndSettle();

      expect(find.text('Call Shree Gau Seva Goshala'), findsOneWidget);
      expect(find.text('Call Now'), findsOneWidget);
    });

    testWidgets('Tapping Request Support opens ShelterRequestScreen', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: GoshalaDetailsScreen(goshala: testGoshala),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Request Support'));
      await tester.pumpAndSettle();

      expect(find.text('Shelter Request'), findsOneWidget);
      expect(find.text('Request shelter for your animal'), findsOneWidget);
    });
  });

  group('Shelter Request Flow Tests (3-Step Goshala Intake Flow)', () {
    testWidgets('Step 1, Step 2, and Step 3 navigation flow', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: ShelterRequestScreen(
            goshala: testGoshala,
            initialAnimal: testCow,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1 title & Animal
      expect(find.text('Shelter Request'), findsOneWidget);
      expect(find.text('Request shelter for your animal'), findsOneWidget);
      expect(find.text('Gauri'), findsOneWidget);

      // 4 Reasons
      expect(find.text('Owner unable to care'), findsOneWidget);
      expect(find.text('Medical recovery'), findsOneWidget);
      expect(find.text('Rescue / stray animal'), findsOneWidget);
      expect(find.text('Temporary shelter'), findsOneWidget);

      // Select 'Medical recovery'
      await tester.tap(find.text('Medical recovery'));
      await tester.pumpAndSettle();

      // Tap Next to navigate to Step 2
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Step 2 screen: Animal Health & Requirements
      expect(find.text('Animal Health & Care'), findsOneWidget);
      expect(find.text('Current Physical Condition'), findsOneWidget);
      expect(find.text('Shelter Duration'), findsOneWidget);
      expect(find.text('Transport Assistance'), findsOneWidget);

      final nextBtn2 = find.text('Next: Request Details');
      await tester.scrollUntilVisible(nextBtn2, 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      expect(find.text('Vaccination Status'), findsOneWidget);

      // Tap Next to navigate to Step 3
      await tester.tap(nextBtn2);
      await tester.pumpAndSettle();

      // Step 3 screen: Request Details
      expect(find.text('Request Details'), findsOneWidget);
      expect(find.text('Current Location'), findsOneWidget);
      expect(find.text('Additional Information'), findsOneWidget);
      expect(find.text('Add Photos (Optional)'), findsOneWidget);
      expect(find.text('Submit Request'), findsOneWidget);
    });

    testWidgets('Step 2 health info, Step 3 location, notes, photo and submit dialog', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    ctx,
                    MaterialPageRoute(
                      builder: (_) => ShelterRequestScreen(
                        goshala: testGoshala,
                        initialAnimal: testCow,
                      ),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open screen
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Navigate to Step 2
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Current Physical Condition'), findsOneWidget);

      // Select 'Injured / Accident'
      await tester.tap(find.textContaining('Injured / Accident'));
      await tester.pumpAndSettle();

      // Navigate to Step 3
      final nextBtn2 = find.text('Next: Request Details');
      await tester.scrollUntilVisible(nextBtn2, 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(nextBtn2);
      await tester.pumpAndSettle();

      expect(find.text('Request Details'), findsOneWidget);

      // Test Use Current location
      await tester.tap(find.text('Use Current'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Shivaji Nagar'), findsWidgets);

      // Enter notes
      await tester.enterText(find.byType(TextField), 'Heifer injured right leg; needs rehabilitation.');
      await tester.pumpAndSettle();

      // Test Add photo
      await tester.tap(find.text('Add Photo'));
      await tester.pumpAndSettle();

      // Confirm checkbox
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      // Submit
      await tester.tap(find.text('Submit Request'));
      await tester.pumpAndSettle();

      expect(find.text('Shelter Request Submitted!'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.text('Open'), findsOneWidget);
    });
  });

  group('Compact Screen Responsiveness (Zero Overflow Tests 320x568)', () {
    testWidgets('GoshalaScreen has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: GoshalaScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('GoshalaDetailsScreen has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: GoshalaDetailsScreen(goshala: testGoshala),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('ShelterRequestScreen Step 1 has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: ShelterRequestScreen(
            goshala: testGoshala,
            initialAnimal: testCow,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('ShelterRequestScreen Step 2 has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: ShelterRequestScreen(
            goshala: testGoshala,
            initialAnimal: testCow,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Go to Step 2
      final nextBtn = find.text('Next');
      await tester.scrollUntilVisible(nextBtn, 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();

      expect(find.text('Animal Health & Care'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ShelterRequestScreen Step 3 has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: ShelterRequestScreen(
            goshala: testGoshala,
            initialAnimal: testCow,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Go to Step 2
      final nextBtn1 = find.text('Next');
      await tester.scrollUntilVisible(nextBtn1, 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(nextBtn1);
      await tester.pumpAndSettle();

      // Go to Step 3
      final nextBtn2 = find.text('Next: Request Details');
      await tester.scrollUntilVisible(nextBtn2, 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(nextBtn2);
      await tester.pumpAndSettle();

      expect(find.text('Request Details'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
