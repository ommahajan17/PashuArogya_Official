import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Model/marketplace/marketplace_models.dart';
import 'package:pashuarogya_mobile_app/View/marketplace/pharmacy_marketplace_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestWidget({Key? key}) {
    return MaterialApp(
      key: key,
      home: const PharmacyMarketplaceScreen(),
    );
  }

  group('MarketplaceService & Ranking Algorithm Tests', () {
    test('Prescription smart-match prioritizes 100% stock, then nearest distance & lowest price', () {
      final service = MarketplaceService.instance;
      // Request medicines present in some stores: MED-01 (CalUp Gold) and MED-02 (Mastilep)
      // PHARM-01 has both (dist 2.1km, price 680+195 = 875)
      // PHARM-02 has both (dist 3.8km, price 675+195 = 870)
      // PHARM-03 only has MED-01 (partial match)
      final results = service.matchPrescription(['MED-01', 'MED-02']);

      expect(results.isNotEmpty, isTrue);
      // Stores with 100% stock must be at the top
      final topResult = results.first;
      expect(topResult.isFullMatch, isTrue);
      expect(topResult.availableCount, 2);

      // Verify sorting: every 100% match should appear before any partial match
      bool seenPartial = false;
      for (final r in results) {
        if (!r.isFullMatch) {
          seenPartial = true;
        } else if (seenPartial) {
          fail('Store with 100% stock appeared after a store with partial stock');
        }
      }

      // Among 100% full matches, PHARM-01 (2.1km) should be first before PHARM-02 (3.8km)
      expect(results[0].store.id, 'PHARM-01');
      expect(results[1].store.id, 'PHARM-02');
      // PHARM-03 is partial match and must be last
      expect(results.last.isFullMatch, isFalse);
    });

    test('Medicine purchase records and Manure buy/sell records are maintained separately', () {
      final service = MarketplaceService.instance;
      final initialMedPurchases = service.medicinePurchases.length;
      final initialManurePurchases = service.manurePurchases.length;
      final initialManureSales = service.manureSales.length;

      // Add a medicine purchase
      service.addMedicinePurchase(
        MedicinePurchaseRecord(
          id: 'TEST-ORD-01',
          storeId: 'PHARM-01',
          storeName: 'Pashu Care Medical Store',
          storePhone: '+91 98220 12345',
          date: DateTime.now(),
          items: const [
            MedicineOrderItem(
              medicineId: 'MED-01',
              medicineName: 'CalUp Gold Calcium Tonic (5L)',
              quantity: 2,
              unitPrice: 680,
            ),
          ],
          totalAmount: 1360,
          deliveryMode: 'Farm Delivery',
          farmerName: 'Kisan Shinde',
          farmerPhone: '+91 98224 55123',
          deliveryAddress: 'Farm Gate No. 12',
          status: 'Confirmed',
        ),
      );

      expect(service.medicinePurchases.length, initialMedPurchases + 1);
      // Manure records should remain untouched
      expect(service.manurePurchases.length, initialManurePurchases);
      expect(service.manureSales.length, initialManureSales);

      // Add a manure purchase (buy record)
      service.addManurePurchase(
        ManureRecord(
          id: 'MNR-TEST-BUY-01',
          type: 'buy',
          itemTitle: 'Desi Cow Dung',
          counterpartyName: 'Suresh Patil',
          counterpartyPhone: '+91 98224 00000',
          quantity: '2 Trolleys',
          pricePerUnit: '₹2,400 / Trolley',
          totalAmount: 4800,
          date: DateTime.now(),
          status: 'Delivered',
          location: 'Khed, Pune',
        ),
      );

      // Add a manure sale (sell record)
      service.addManureSale(
        ManureRecord(
          id: 'MNR-TEST-SEL-01',
          type: 'sell',
          itemTitle: 'Organic Vermicompost',
          counterpartyName: 'Local Farmers Group',
          counterpartyPhone: '+91 98228 11111',
          quantity: '50 Bags',
          pricePerUnit: '₹350 / Bag',
          totalAmount: 17500,
          date: DateTime.now(),
          status: 'Active Listing',
          location: 'Manchar, Pune',
        ),
      );

      expect(service.manurePurchases.length, initialManurePurchases + 1);
      expect(service.manureSales.length, initialManureSales + 1);
      expect(service.manurePurchases.first.type, 'buy');
      expect(service.manureSales.first.type, 'sell');
    });
  });

  group('Pharmacy Marketplace UI Tests', () {
    testWidgets('Essential medicines display named medical stores holding stock', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Verify Essential Veterinary Medicines title
      expect(find.text('Essential Veterinary Medicines'), findsOneWidget);

      // Verify store name badges on essential medicine cards
      expect(find.textContaining('Pashu Care Medical Store • In Stock'), findsWidgets);

      // Drag horizontal list to inspect additional stores
      await tester.drag(find.byType(ListView).last, const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.textContaining('• In Stock'), findsWidgets);
    });

    testWidgets('Medical store cards on front page contain Call Store and View Profile buttons', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Scroll down to medical stores section
      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();

      // Verify Call Store and View Profile buttons are present on front page
      final callStoreButtons = find.text('Call Store');
      final viewProfileButtons = find.text('View Profile');

      expect(callStoreButtons, findsWidgets);
      expect(viewProfileButtons, findsWidgets);

      // Tap View Profile on first store
      await tester.tap(viewProfileButtons.first);
      await tester.pumpAndSettle();

      // Verify Store Profile modal displays store and owner details
      expect(find.text('STORE OWNER & REGISTERED PHARMACIST'), findsOneWidget);
      expect(find.text('Sunil K. Jagtap'), findsOneWidget);
      expect(find.textContaining('License: DL-MH-PUN-2024-8831'), findsOneWidget);
      expect(find.text('Services & Facilities Provided:'), findsOneWidget);

      // Close modal
      Navigator.of(tester.element(find.text('Sunil K. Jagtap'))).pop();
      await tester.pumpAndSettle();
    });

    testWidgets('Tapping medical store opens available medicine stock, and medicine click shows details & order procedure', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Scroll to store card
      await tester.drag(find.byType(ListView).first, const Offset(0, -450));
      await tester.pumpAndSettle();

      // Tap Browse In-Stock Medicines button
      final browseButtons = find.text('Browse In-Stock Medicines & Order');
      expect(browseButtons, findsWidgets);
      await tester.tap(browseButtons.first);
      await tester.pumpAndSettle();

      // Verify Available Medicines in Stock modal
      expect(find.textContaining('Medicines in Stock'), findsOneWidget);
      expect(find.textContaining('Pashu Care Medical Store'), findsWidgets);

      // Tap a medicine item in stock list
      final medItem = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('CalUp Gold Calcium Tonic (5L)'),
      );
      expect(medItem, findsWidgets);
      await tester.tap(medItem.first);
      await tester.pumpAndSettle();

      // Verify Medicine Detail & Ordering Procedure Modal
      expect(find.text('Order Procedure:'), findsOneWidget);
      expect(find.textContaining('Choose pack quantity'), findsOneWidget);
      expect(find.textContaining('Pharmacist verifies batch'), findsOneWidget);

      // Place order button opens Flipkart-style Order Checkout Screen
      final placeOrderButton = find.text('Place Medicine Order');
      await tester.ensureVisible(placeOrderButton);
      await tester.tap(placeOrderButton);
      await tester.pumpAndSettle();

      // Verify Flipkart-style Order Checkout Screen opens
      expect(find.text('Order Checkout'), findsOneWidget);
      expect(find.text('Deliver To:'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Payment Options'), 100);
      await tester.pumpAndSettle();
      expect(find.text('Payment Options'), findsOneWidget);
      expect(find.text('PRICE DETAILS'), findsOneWidget);

      // Confirm order on checkout screen
      final confirmBtn = find.byKey(const Key('place_order_confirm_button'));
      expect(confirmBtn, findsOneWidget);
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      // Verify Flipkart-style Order Success screen
      expect(find.text('Order Placed Successfully!'), findsOneWidget);
      expect(find.textContaining('MED-ORD-'), findsWidgets);
      expect(find.text('Delivery Tracking Timeline'), findsOneWidget);
    });

    testWidgets('Prescription upload smart match ranks stores with all medicines first by nearest & lowest price', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap Quick Order / Upload Prescription banner
      final uploadBtn = find.text('Quick Order / Upload Prescription');
      expect(uploadBtn, findsOneWidget);
      await tester.tap(uploadBtn);
      await tester.pumpAndSettle();

      // Verify Prescription Matching Modal opens
      expect(find.text('Smart Prescription Matching'), findsOneWidget);
      expect(find.text('Stores having all medicines ranked by distance & lowest price'), findsOneWidget);

      // Best match banner must be rendered
      expect(find.textContaining('BEST MATCH • 100% IN STOCK • LOWEST PRICE'), findsOneWidget);

      // Verify top ranked store is Pashu Care Medical Store (2.1 km away)
      expect(find.text('Pashu Care Medical Store'), findsWidgets);
    });

    testWidgets('My Records modal maintains and displays medicine purchases and manure records separately', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap My Records action in AppBar
      final recordsAction = find.text('My Records');
      expect(recordsAction, findsOneWidget);
      await tester.tap(recordsAction);
      await tester.pumpAndSettle();

      // Verify My Records Modal opens with separate tabs
      expect(find.text('My Purchases & Sales Records'), findsOneWidget);
      expect(find.textContaining('Medicine Orders'), findsOneWidget);
      expect(find.textContaining('Manure Records'), findsOneWidget);

      // Medicine orders list is initially selected
      expect(find.textContaining('MED-ORD-'), findsWidgets);

      // Switch to Manure Records tab
      await tester.tap(find.textContaining('Manure Records'));
      await tester.pumpAndSettle();

      // Verify Manure filter chips (All, Purchases, Sales)
      expect(find.textContaining('All ('), findsOneWidget);
      expect(find.textContaining('Purchases / Buy'), findsOneWidget);
      expect(find.textContaining('Sales / Listings'), findsOneWidget);

      // Verify manure record entry
      expect(find.textContaining('Ganpatrao Deshmukh'), findsWidgets);
    });
  });
}
