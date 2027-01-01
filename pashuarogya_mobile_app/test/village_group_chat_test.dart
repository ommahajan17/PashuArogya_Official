import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/View/community/community_alerts_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestWidget({
    String farmerName = 'Ramesh Patil',
    String farmerVillage = 'Khed, Pune',
  }) {
    return MaterialApp(
      home: CommunityAlertsScreen(
        farmerName: farmerName,
        farmerVillage: farmerVillage,
      ),
    );
  }

  group('Village Group Chat - WhatsApp-style Farmer Community Tests', () {
    testWidgets('Header renders group info and opens details modal with members roster', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Switch to Village Chat tab
      await tester.tap(find.text('Village Chat'));
      await tester.pumpAndSettle();

      // Check Group header
      expect(find.textContaining('Khed, Pune Cattle Group'), findsWidgets);
      expect(find.text('Group Info'), findsOneWidget);
      expect(find.text('+ Add Farmer'), findsOneWidget);

      // Tap Group Info button
      await tester.tap(find.text('Group Info'));
      await tester.pumpAndSettle();

      // Verify Group Info modal
      expect(find.text('Village Group Details'), findsOneWidget);
      expect(find.textContaining('Khed, Pune Livestock Community'), findsOneWidget);
      expect(find.textContaining('Group • 7 farmers & veterinarians'), findsOneWidget);
      expect(find.text('Group Media, Links & Docs'), findsOneWidget);
      expect(find.text('Mute Group Notifications'), findsOneWidget);

      // Verify Member list in group details
      expect(find.text('Group Members (7)'), findsOneWidget);
      expect(find.text('Dr. Anil Kulkarni'), findsWidgets);
      expect(find.text('Balasaheb Patil'), findsWidgets);
      expect(find.text('Suresh Jadhav'), findsWidgets);

      // Scroll inside modal to verify current user member tile
      await tester.scrollUntilVisible(
        find.text('Ramesh Patil (You)'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Ramesh Patil (You)'), findsWidgets);

      // Toggle Mute switch
      final muteSwitch = find.byType(Switch);
      expect(muteSwitch, findsOneWidget);
      await tester.tap(muteSwitch);
      await tester.pumpAndSettle();

      // Close modal
      await tester.tap(find.byIcon(Icons.close_rounded).first);
      await tester.pumpAndSettle();
    });

    testWidgets('Add farmer modal adds member and posts system announcement', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Village Chat'));
      await tester.pumpAndSettle();

      // Tap + Add Farmer button from chat header
      await tester.tap(find.text('+ Add Farmer'));
      await tester.pumpAndSettle();

      // Verify Add Farmer modal
      expect(find.text('Add Farmer to Village Group'), findsOneWidget);

      // Fill in farmer details
      final nameField = find.widgetWithText(TextField, 'Farmer Full Name *');
      final phoneField = find.widgetWithText(TextField, 'Mobile Number *');
      final cattleField = find.widgetWithText(TextField, 'Cattle Owned / Remarks');

      await tester.enterText(nameField, 'Sopankaka Thube');
      await tester.enterText(phoneField, '9822012345');
      await tester.enterText(cattleField, '8 Murrah Buffaloes');
      await tester.pumpAndSettle();

      // Submit
      final addSubmit = find.text('Add to Village Group');
      await tester.ensureVisible(addSubmit);
      await tester.tap(addSubmit);
      await tester.pumpAndSettle();

      // Check system announcement in chat feed
      expect(find.textContaining('Sopankaka Thube was added to the village group by Ramesh Patil'), findsOneWidget);
    });

    testWidgets('Removing member via popup menu posts system deletion announcement', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Village Chat'));
      await tester.pumpAndSettle();

      // Open Group Info
      await tester.tap(find.text('Group Info'));
      await tester.pumpAndSettle();

      // Tap more options on a member (e.g. first PopupMenuButton)
      final popupMenu = find.byType(PopupMenuButton<String>).first;
      await tester.tap(popupMenu);
      await tester.pumpAndSettle();

      // Tap 'Remove from Group'
      await tester.tap(find.text('Remove from Group'));
      await tester.pumpAndSettle();

      // Verify confirmation dialog
      expect(find.textContaining('Are you sure you want to remove'), findsOneWidget);
      await tester.tap(find.text('Remove Member'));
      await tester.pumpAndSettle();

      // Close group details modal
      await tester.tap(find.byIcon(Icons.close_rounded).first);
      await tester.pumpAndSettle();

      // Check system announcement in chat
      expect(find.textContaining('was removed from the village group'), findsOneWidget);
    });

    testWidgets('Farmer attachment sheet shares photo, health card and voice note', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Village Chat'));
      await tester.pumpAndSettle();

      // Tap attachment (+) button beside chat input
      final attachButton = find.byIcon(Icons.add_circle_outline_rounded).last;
      await tester.tap(attachButton);
      await tester.pumpAndSettle();

      // Verify attachment sheet options
      expect(find.text('Share with Village Cattle Group'), findsOneWidget);
      expect(find.text('Send Photo'), findsOneWidget);
      expect(find.text('Share Health Card'), findsOneWidget);
      expect(find.text('Broadcast Alert'), findsOneWidget);
      expect(find.text('Voice Note'), findsOneWidget);
      expect(find.text('Fodder Notice'), findsOneWidget);

      // Tap Share Health Card
      await tester.tap(find.text('Share Health Card'));
      await tester.pumpAndSettle();

      // Verify Health Card is posted
      expect(find.textContaining('Sharing Digital Health Passport for Gauri'), findsOneWidget);
      expect(find.text('Gauri (PA-COW-000124)'), findsOneWidget);

      // Dismiss SnackBar before tapping mic button
      ScaffoldMessenger.of(tester.element(find.byType(CommunityAlertsScreen))).hideCurrentSnackBar();
      await tester.pumpAndSettle();

      // Now tap voice note mic button
      final micButton = find.byIcon(Icons.mic_rounded);
      expect(micButton, findsOneWidget);
      await tester.tap(micButton);
      await tester.pumpAndSettle();

      // Verify voice note message is posted with duration and waveform
      expect(find.textContaining('0:24'), findsWidgets);
      expect(find.textContaining('Voice note sent to village group!'), findsOneWidget);
    });

    testWidgets('Quote reply banner opens and user can reply to village post', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Village Chat'));
      await tester.pumpAndSettle();

      // Tap 'Reply' on first post
      final replyButton = find.text('Reply').first;
      await tester.tap(replyButton);
      await tester.pumpAndSettle();

      // Verify quoted reply preview banner is shown above the input bar
      expect(find.textContaining('Replying to Balasaheb Patil'), findsOneWidget);

      // Type reply text and send
      final chatField = find.byType(TextField);
      await tester.enterText(chatField, 'I had similar fever symptoms in my cow last month.');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      // Verify new reply appears in feed
      expect(find.text('I had similar fever symptoms in my cow last month.'), findsOneWidget);
    });

    testWidgets('Farmer can delete own message with confirmation dialog', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Village Chat'));
      await tester.pumpAndSettle();

      // Post a quick message first
      final chatField = find.byType(TextField);
      await tester.enterText(chatField, 'Quick question about mineral mixture ratio');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Quick question about mineral mixture ratio'), findsOneWidget);

      // Tap trash icon on the newly posted message
      final deleteIcon = find.byIcon(Icons.delete_outline_rounded).first;
      await tester.tap(deleteIcon);
      await tester.pumpAndSettle();

      // Verify delete confirmation dialog
      expect(find.text('Delete Message?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Verify message is removed from feed
      expect(find.text('Quick question about mineral mixture ratio'), findsNothing);
    });
  });
}
