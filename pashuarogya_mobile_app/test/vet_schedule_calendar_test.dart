import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pashuarogya_mobile_app/View/vet/farmer_location_map_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_schedule_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('VetScheduleScreen Date Switching & Horizontal Calendar Tests', () {
    testWidgets('Changing selected date dynamically changes appointments and header', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: VetScheduleScreen()),
      );
      await tester.pumpAndSettle();

      // Day 0 (Today): 4 appointments starting with Ramesh Patil
      expect(find.text("Today's Appointments (4)"), findsOneWidget);
      expect(find.text('Ramesh Patil'), findsOneWidget);
      expect(find.text('Ganpat Rao'), findsNothing);

      // Tap Day 1 (Tomorrow)
      await tester.tap(find.byKey(const Key('schedule_day_1')));
      await tester.pumpAndSettle();

      expect(find.text("Tomorrow's Appointments (3)"), findsOneWidget);
      expect(find.text('Ganpat Rao'), findsOneWidget);
      expect(find.text('Ramesh Patil'), findsNothing);

      // Tap Day 2
      await tester.tap(find.byKey(const Key('schedule_day_2')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Appointments (2)'), findsOneWidget);
      expect(find.text('Sunita Shinde'), findsOneWidget);
      expect(find.text('Ganpat Rao'), findsNothing);
    });

    testWidgets('Doctor can scroll horizontally to future dates and schedule a new appointment there', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: VetScheduleScreen()),
      );
      await tester.pumpAndSettle();

      // Scroll horizontally past day 7 to reach day 12
      final dateStrip = find.byKey(const Key('vet_schedule_date_strip'));
      expect(dateStrip, findsOneWidget);

      await tester.drag(dateStrip, const Offset(-450, 0));
      await tester.pumpAndSettle();
      await tester.drag(dateStrip, const Offset(-350, 0));
      await tester.pumpAndSettle();

      // Day 12 should now be visible in the horizontal calendar strip
      final day12 = find.byKey(const Key('schedule_day_12'));
      expect(day12, findsOneWidget);

      // Select Day 12 — initially open (0 appointments)
      await tester.tap(day12);
      await tester.pumpAndSettle();

      expect(find.textContaining('Appointments (0)'), findsOneWidget);
      expect(find.textContaining('No appointments scheduled for'), findsOneWidget);

      // Schedule a new appointment for Day 12 directly from the open-day button
      await tester.tap(find.text('Schedule Appointment'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('schedule_farmer_field')),
        'Vitthal Pawar',
      );
      await tester.enterText(
        find.byKey(const Key('schedule_animal_field')),
        'Sahiwal Cow (Tag: MH-RJN-7734)',
      );
      await tester.enterText(
        find.byKey(const Key('schedule_reason_field')),
        'Scheduled vaccination & mineral booster check',
      );

      await tester.tap(find.text('Save Appointment'));
      await tester.pumpAndSettle();

      // Newly scheduled appointment appears on Day 12 with map directions
      expect(find.textContaining('Appointments (1)'), findsOneWidget);
      expect(find.text('Vitthal Pawar'), findsOneWidget);
      expect(find.text('Sahiwal Cow (Tag: MH-RJN-7734)'), findsOneWidget);
      expect(find.text('View Farm Map & Directions'), findsOneWidget);

      // Verify tapping View Farm Map & Directions opens map routed to Vitthal Pawar
      // Scroll slightly so button is well clear of the confirmation SnackBar
      await tester.drag(find.byType(ListView).first, const Offset(0, -160));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Farm Map & Directions'));
      await tester.pumpAndSettle();

      expect(find.byType(FarmerLocationMapScreen), findsOneWidget);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Route to Vitthal Pawar'), findsOneWidget);
    });

    testWidgets('Next Dates arrow button scrolls horizontal calendar smoothly', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: VetScheduleScreen()),
      );
      await tester.pumpAndSettle();

      // Day 10 is initially off-screen
      expect(find.byKey(const Key('schedule_day_10')), findsNothing);

      // Tap Next Dates button twice to advance the strip
      await tester.tap(find.byTooltip('Next Dates'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Next Dates'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('schedule_day_10')), findsOneWidget);
    });

    testWidgets('Doctor can update existing appointment details including time, notes, type, and status', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: VetScheduleScreen()),
      );
      await tester.pumpAndSettle();

      // Open Edit dialog on first appointment (Ramesh Patil)
      await tester.tap(find.byKey(const Key('edit_appointment_0')));
      await tester.pumpAndSettle();

      expect(find.text('Update Appointment'), findsWidgets);

      // Update time, clinical notes, consultation type, and status
      await tester.enterText(
        find.byKey(const Key('schedule_time_field')),
        '10:00 AM',
      );
      await tester.enterText(
        find.byKey(const Key('schedule_reason_field')),
        'Updated mastitis follow-up with teat dip check',
      );

      final videoChip = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('HD Video Consult'),
      );
      await tester.ensureVisible(videoChip);
      await tester.tap(videoChip);
      await tester.pumpAndSettle();

      final completedChip = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Completed'),
      );
      await tester.ensureVisible(completedChip);
      await tester.tap(completedChip);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Update Appointment'));
      await tester.pumpAndSettle();

      // Verify updated details appear immediately on Today's schedule
      expect(find.text('10:00 AM'), findsOneWidget);
      expect(find.text('Updated mastitis follow-up with teat dip check'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text("Today's Appointments (4)"), findsOneWidget);
    });

    testWidgets('Doctor can delete an individual appointment and undo deletion', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: VetScheduleScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text("Today's Appointments (4)"), findsOneWidget);
      expect(find.text('Ramesh Patil'), findsOneWidget);

      // Tap Delete on first appointment and confirm
      await tester.tap(find.byKey(const Key('delete_appointment_0')));
      await tester.pumpAndSettle();

      expect(find.text('Delete Appointment?'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
      await tester.pumpAndSettle();

      // Appointment removed and count updated
      expect(find.text("Today's Appointments (3)"), findsOneWidget);
      expect(find.text('Ramesh Patil'), findsNothing);

      // Tap Undo in SnackBar to restore
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(find.text("Today's Appointments (4)"), findsOneWidget);
      expect(find.text('Ramesh Patil'), findsOneWidget);
    });

    testWidgets('Doctor can clear full day schedule and undo it', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: VetScheduleScreen()),
      );
      await tester.pumpAndSettle();

      // Switch to Day 2 (2 appointments: Sunita Shinde & Rajendra Patil)
      await tester.tap(find.byKey(const Key('schedule_day_2')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Appointments (2)'), findsOneWidget);
      expect(find.text('Sunita Shinde'), findsOneWidget);

      // Tap Clear Day button and confirm Delete All
      await tester.tap(find.byKey(const Key('clear_day_schedule_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Clear Day Schedule?'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete All'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Appointments (0)'), findsOneWidget);
      expect(find.textContaining('No appointments scheduled for'), findsOneWidget);

      // Undo restores all Day 2 appointments
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Appointments (2)'), findsOneWidget);
      expect(find.text('Sunita Shinde'), findsOneWidget);
    });

    testWidgets('Delete appointment SnackBar automatically disappears after 5 seconds', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: VetScheduleScreen()),
      );
      await tester.pumpAndSettle();

      // Delete first appointment (Ramesh Patil)
      await tester.tap(find.byKey(const Key('delete_appointment_0')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // SnackBar is visible immediately
      expect(find.textContaining('Deleted appointment for Ramesh Patil'), findsOneWidget);

      // Still visible after 3 seconds
      await tester.pump(const Duration(seconds: 3));
      expect(find.textContaining('Deleted appointment for Ramesh Patil'), findsOneWidget);

      // Automatically dismissed after 5 seconds total
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.textContaining('Deleted appointment for Ramesh Patil'), findsNothing);
    });
  });
}
