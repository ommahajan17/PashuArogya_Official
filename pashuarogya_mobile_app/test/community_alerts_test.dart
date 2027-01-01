import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/View/community/community_alerts_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestWidget({Key? key, String? farmerName, String? farmerVillage}) {
    return MaterialApp(
      key: key,
      home: CommunityAlertsScreen(
        farmerName: farmerName ?? 'Ramesh Patil',
        farmerVillage: farmerVillage ?? 'Khed, Pune',
      ),
    );
  }

  group('Community Health Alerts - Govt, Village & Chat Forum Tests', () {
    testWidgets('Renders Govt Advisories tab with official alerts and 1962 helpline', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Verify Screen Title
      expect(find.text('Community Health Alerts'), findsOneWidget);

      // Verify Segmented Tab items
      expect(find.text('Govt Alerts'), findsOneWidget);
      expect(find.text('Village Alerts'), findsOneWidget);
      expect(find.text('Village Chat'), findsOneWidget);

      // Verify Official Government banner
      expect(find.text('Official Animal Husbandry Feed'), findsOneWidget);
      expect(find.text('Dept. of Animal Husbandry, Govt. of Maharashtra'), findsOneWidget);

      // Verify 1962 Emergency Helpline card
      expect(find.textContaining('1962'), findsWidgets);
      expect(find.text('Call 1962'), findsOneWidget);

      // Verify Govt alerts are listed
      expect(find.textContaining('Lumpy Skin Disease (LSD)'), findsWidgets);
      await tester.scrollUntilVisible(find.textContaining('Foot and Mouth Disease (FMD)'), 300);
      expect(find.textContaining('Foot and Mouth Disease (FMD)'), findsWidgets);

      // Acknowledge precaution on first alert
      final acknowledgeButton = find.text('Acknowledge').first;
      await tester.tap(acknowledgeButton);
      await tester.pumpAndSettle();

      expect(find.text('Acknowledged'), findsWidgets);
    });

    testWidgets('Switches to Village Alerts tab and displays PostGIS cluster & outbreaks', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap Village Alerts tab
      await tester.tap(find.text('Village Alerts'));
      await tester.pumpAndSettle();

      // Verify PostGIS map banner
      expect(find.textContaining('PostGIS Geospatial Cluster'), findsOneWidget);
      expect(find.text('3 Hotspots Active'), findsOneWidget);

      // Verify local village outbreak entries
      expect(find.textContaining('Khed Taluka'), findsWidgets);
      expect(find.text('3 Cases'), findsOneWidget);
      await tester.scrollUntilVisible(find.textContaining('Theileriosis'), 300);
      expect(find.textContaining('Theileriosis'), findsWidgets);

      // Acknowledge village precautions
      final villageAcknowledge = find.text('Acknowledge Precautions').first;
      await tester.ensureVisible(villageAcknowledge);
      await tester.tap(villageAcknowledge);
      await tester.pumpAndSettle();

      expect(find.text('✓ Precautions Acknowledged'), findsWidgets);
    });

    testWidgets('Switches to Village Chat tab, views posts and sends a quick reply', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap Village Chat tab
      await tester.tap(find.text('Village Chat'));
      await tester.pumpAndSettle();

      // Verify forum header
      expect(find.text('Village Livestock Forum'), findsOneWidget);

      // Verify existing community posts
      expect(find.text('Balasaheb Patil'), findsOneWidget);
      expect(find.text('Dr. Anil Kulkarni'), findsOneWidget);

      // Quick chat bar is visible at bottom
      final chatField = find.byType(TextField);
      expect(chatField, findsOneWidget);

      // Type and send quick message
      await tester.enterText(chatField, 'कोणी खेडमधील पशुवैद्यकीय दवाखान्यात आज जात आहे का?');
      final sendButton = find.byIcon(Icons.send_rounded);
      await tester.tap(sendButton);
      await tester.pumpAndSettle();

      // Verify message is posted
      expect(find.text('Ramesh Patil (You)'), findsOneWidget);
      expect(find.text('कोणी खेडमधील पशुवैद्यकीय दवाखान्यात आज जात आहे का?'), findsOneWidget);
    });

    testWidgets('Farmer can report animal health issue via modal with symptoms and urgency', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap action button in app bar to report issue
      final reportIcon = find.byIcon(Icons.add_alert_rounded);
      expect(reportIcon, findsOneWidget);
      await tester.tap(reportIcon);
      await tester.pumpAndSettle();

      // Verify modal
      expect(find.text('Report Animal Issue'), findsOneWidget);
      expect(find.text('Broadcast Alert to Village'), findsOneWidget);

      // Fill issue description
      final descField = find.widgetWithText(TextField, 'Describe Symptom / Issue');
      await tester.enterText(descField, 'गाईला जास्त ताप आला असून पाय लंगडत आहे.');
      await tester.pumpAndSettle();

      // Submit issue
      final submitButton = find.text('Broadcast Alert to Village');
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Should automatically switch to Village Chat tab and display the newly posted issue
      expect(find.text('You'), findsOneWidget);
      expect(find.text('गाईला जास्त ताप आला असून पाय लंगडत आहे.'), findsOneWidget);
      expect(find.textContaining('Your health alert was posted'), findsOneWidget);
    });

    testWidgets('Uses logged in farmer name and village dynamically in modal and posts', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget(
        farmerName: 'Dnyaneshwar Shinde',
        farmerVillage: 'Sangamner, Ahmednagar',
      ));
      await tester.pumpAndSettle();

      // Open issue modal
      final reportIcon = find.byIcon(Icons.add_alert_rounded);
      await tester.tap(reportIcon);
      await tester.pumpAndSettle();

      // Name and Village should pre-populate with the logged in farmer's profile
      expect(find.text('Dnyaneshwar Shinde'), findsOneWidget);
      expect(find.text('Sangamner, Ahmednagar'), findsOneWidget);
    });

    testWidgets('No overflow errors on compact mobile screen sizes', (tester) async {
      final viewports = [
        const Size(320, 640), // Small mobile
        const Size(360, 640), // Standard Android
        const Size(390, 844), // iPhone
        const Size(412, 915), // Pixel
      ];

      for (int i = 0; i < viewports.length; i++) {
        final vp = viewports[i];
        tester.view.physicalSize = Size(vp.width * 2.0, vp.height * 2.0);
        tester.view.devicePixelRatio = 2.0;

        await tester.pumpWidget(buildTestWidget(key: ValueKey('alert_screen_$i')));
        await tester.pumpAndSettle();

        // Check Govt tab
        expect(tester.takeException(), isNull);

        // Check Village Alerts tab
        await tester.tap(find.text('Village Alerts'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Check Village Chat tab
        await tester.tap(find.text('Village Chat'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      tester.view.resetPhysicalSize();
    });
  });
}
