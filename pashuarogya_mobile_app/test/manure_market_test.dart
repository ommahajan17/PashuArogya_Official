import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/View/marketplace/pharmacy_marketplace_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestWidget({Key? key}) {
    return MaterialApp(
      key: key,
      home: const PharmacyMarketplaceScreen(),
    );
  }

  group('Manure Market (खत बाजार) UI & Flow Tests', () {
    testWidgets('Switches to Manure Market tab and displays Mandi Rates benchmark', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap Manure Market tab
      final manureTab = find.text('Manure Market');
      expect(manureTab, findsOneWidget);
      await tester.tap(manureTab);
      await tester.pumpAndSettle();

      // Verify Mandi rates banner
      expect(find.text('Local Manure Mandi Rates'), findsOneWidget);
      expect(find.text('Pune-Junnar-Khed Agricultural Market Rates'), findsOneWidget);
      expect(find.text('Sell Manure'), findsOneWidget);

      // Verify category chips
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Cow Dung / FYM'), findsWidgets);
      expect(find.text('Vermicompost'), findsWidgets);
      expect(find.text('Biogas Slurry'), findsWidgets);
      expect(find.text('Goat / Poultry'), findsWidgets);

      // Verify listings rendered
      expect(find.textContaining('Decomposed Desi Cow Dung'), findsOneWidget);
      expect(find.textContaining('Premium Earthworm Vermicompost'), findsOneWidget);
    });

    testWidgets('Category filtering updates listings', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Manure Market'));
      await tester.pumpAndSettle();

      // Tap Vermicompost category
      await tester.tap(find.text('Vermicompost').first);
      await tester.pumpAndSettle();

      // Should find vermicompost item
      expect(find.textContaining('Premium Earthworm Vermicompost'), findsOneWidget);
      // Cow dung should be filtered out
      expect(find.textContaining('Decomposed Desi Cow Dung'), findsNothing);

      // Reset filters
      await tester.tap(find.text('Reset Filters'));
      await tester.pumpAndSettle();

      // Cow dung should appear again
      expect(find.textContaining('Decomposed Desi Cow Dung'), findsOneWidget);
    });

    testWidgets('Call Farmer dialog opens with farmer details and contact buttons', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Manure Market'));
      await tester.pumpAndSettle();

      // Scroll slightly down to ensure first card buttons are well inside viewport
      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pumpAndSettle();

      // Tap first Call Farmer button
      final callButtons = find.text('Call Farmer');
      expect(callButtons, findsWidgets);
      await tester.tap(callButtons.first);
      await tester.pumpAndSettle();

      // Modal appears
      expect(find.text('WhatsApp'), findsOneWidget);
      expect(find.text('Call Now'), findsOneWidget);
      expect(find.text('+91 98224 55123'), findsOneWidget);

      // Tap Call Now
      await tester.tap(find.text('Call Now'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Calling Balu Shinde'), findsOneWidget);
    });

    testWidgets('Book Manure modal opens, calculates quantity & total price, and books successfully', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Manure Market'));
      await tester.pumpAndSettle();

      // Scroll slightly down to ensure first card buttons are well inside viewport
      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pumpAndSettle();

      // Tap Book / Inquire button
      final bookButtons = find.text('Book / Inquire');
      expect(bookButtons, findsWidgets);
      await tester.tap(bookButtons.first);
      await tester.pumpAndSettle();

      // Verify booking bottom sheet
      expect(find.text('Book Manure'), findsOneWidget);
      expect(find.text('1 Trolleys'), findsOneWidget);
      expect(find.text('₹2400'), findsOneWidget);

      // Increment quantity
      final addQtyIcon = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byIcon(Icons.add),
      );
      expect(addQtyIcon, findsOneWidget);
      await tester.tap(addQtyIcon);
      await tester.pumpAndSettle();

      // Now 2 Trolleys -> ₹4800
      expect(find.text('2 Trolleys'), findsOneWidget);
      expect(find.text('₹4800'), findsOneWidget);

      // Submit booking
      final submitButton = find.text('Confirm Booking Request');
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // SnackBar shows confirmation
      expect(find.textContaining('Booking request sent to Balu Shinde'), findsOneWidget);
    });

    testWidgets('Sell Manure modal allows publishing a new farmer listing', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Manure Market'));
      await tester.pumpAndSettle();

      // Tap Sell Manure button
      await tester.tap(find.text('Sell Manure'));
      await tester.pumpAndSettle();

      // Verify Sell Manure modal
      expect(find.text('Sell Manure'), findsWidgets);
      expect(find.text('Publish Manure Listing'), findsOneWidget);

      // Submit new ad
      final publishButton = find.text('Publish Manure Listing');
      await tester.ensureVisible(publishButton);
      await tester.tap(publishButton);
      await tester.pumpAndSettle();

      // Confirm listing was added with 'Your Listing' badge and exact title
      expect(find.text('Your Listing'), findsOneWidget);
      expect(find.text('Well-Aged Cow Dung FYM'), findsOneWidget);
      expect(find.textContaining('posted successfully'), findsOneWidget);
    });

    testWidgets('Tractor Transport Helpline card renders cleanly and triggers contact', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Manure Market'));
      await tester.pumpAndSettle();

      // Scroll to bottom until transport button is visible
      final transportButton = find.text('Call Transport Coordinator (+91 94220 18899)');
      await tester.scrollUntilVisible(
        transportButton,
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Tractor Trolley Transport Helpline'), findsOneWidget);
      expect(find.text('Tractor Hauling & Loading Support'), findsOneWidget);

      await tester.tap(transportButton);
      await tester.pumpAndSettle();

      expect(find.textContaining('Connecting to Local Tractor Transport Coordinator'), findsOneWidget);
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

        await tester.pumpWidget(buildTestWidget(key: ValueKey('screen_$i')));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Manure Market'));
        await tester.pumpAndSettle();

        // Expect zero flutter errors
        expect(tester.takeException(), isNull);

        // Scroll down
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      tester.view.resetPhysicalSize();
    });
  });
}
