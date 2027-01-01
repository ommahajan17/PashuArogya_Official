import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pashuarogya_mobile_app/Model/vet/vet_case_detail_model.dart';
import 'package:pashuarogya_mobile_app/Model/vet/vet_chat_models.dart';
import 'package:pashuarogya_mobile_app/Model/vet/vet_doctor_model.dart';
import 'package:pashuarogya_mobile_app/Model/vet/vet_prescription_model.dart';
import 'package:pashuarogya_mobile_app/Services/prescription_storage_service.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_case_detail_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_chat_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_consult_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_prescription_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempStorageDir;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    VetChatService.instance.resetForTest();
    tempStorageDir = Directory.systemTemp.createTempSync('pashuarogya_rx_test_');
    PrescriptionStorageService.instance.testOverrideDirectory = tempStorageDir;
  });

  tearDown(() {
    VetChatService.instance.cancelTimers();
    PrescriptionStorageService.instance.testOverrideDirectory = null;
    if (tempStorageDir.existsSync()) {
      tempStorageDir.deleteSync(recursive: true);
    }
  });

  group('Doctor E-Prescription to Farmer Chat & Device Storage PDF Save', () {
    testWidgets(
      'Doctor clicks Write E-Prescription (Rx), edits & sends to Farmer Chat, and Farmer saves PDF to device storage',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final shyamCase = VetClinicalCaseRepository.findByIdOrFallback('CASE-1025');

        await tester.pumpWidget(
          MaterialApp(
            home: VetCaseDetailScreen(caseData: shyamCase),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Doctor opens More -> Write E-Prescription (Rx)
        await tester.tap(find.byKey(const Key('case_detail_more')));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Write E-Prescription (Rx)'));
        await tester.pumpAndSettle();

        // 2. Verify E-Prescription Screen matches reference UI
        expect(find.byType(VetPrescriptionScreen), findsOneWidget);
        expect(find.text('Prescription'), findsOneWidget);
        expect(find.text('Treatment Plan'), findsOneWidget);
        expect(find.text('Tab. Oxytetracycline'), findsOneWidget);
        expect(find.text('Multivitamin Syrup'), findsOneWidget);
        expect(find.text('Mineral Mixture'), findsOneWidget);
        expect(find.text('Apply Antiseptic Cream'), findsOneWidget);
        expect(find.text('Notes'), findsOneWidget);
        expect(find.byKey(const Key('prescription_save_btn')), findsOneWidget);
        expect(find.byKey(const Key('prescription_send_to_farmer_btn')), findsOneWidget);

        // 3. Doctor adds a custom medication before sending
        await tester.tap(find.byKey(const Key('rx_add_medicine_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('rx_med_name_field')), 'Inj. Meloxicam');
        await tester.enterText(find.byKey(const Key('rx_med_dosage_field')), '15 ml IM once daily');
        await tester.enterText(find.byKey(const Key('rx_med_duration_field')), '3 days');
        await tester.tap(find.byKey(const Key('rx_med_save_dialog_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Inj. Meloxicam'), findsOneWidget);

        // 4. Switch to Treatment Plan tab and verify timeline & withdrawal advisory
        await tester.tap(find.byKey(const Key('prescription_tab_1')));
        await tester.pumpAndSettle();
        expect(find.text('Step-by-Step Recovery Timeline'), findsOneWidget);
        expect(find.text('Milk & Meat Withdrawal Advisory'), findsOneWidget);

        // Switch back to Prescription tab and tap Send to Farmer
        await tester.tap(find.byKey(const Key('prescription_tab_0')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('prescription_send_to_farmer_btn')));
        await tester.pumpAndSettle();

        // 5. Verify delivery directly into Farmer Chat (Doctor View shows Farmer Name & outgoing Sent to Farmer card)
        expect(find.byType(VetChatScreen), findsOneWidget);
        expect(find.text('Suresh More'), findsOneWidget);
        expect(find.text('Sent to Farmer'), findsOneWidget);
        expect(find.textContaining('Verified E-Prescription'), findsWidgets);
        expect(find.textContaining('Patient: Shyam'), findsOneWidget);
        expect(find.text('Rx Medications (5)'), findsOneWidget);
        expect(find.text('Tab. Oxytetracycline'), findsOneWidget);
        expect(find.text('Inj. Meloxicam'), findsOneWidget);
        expect(find.text('Save Prescription'), findsOneWidget);

        // Verify the Doctor's sent prescription bubble is RIGHT-aligned (outgoing)
        final doctorRxAlign = tester.widget<Align>(
          find.ancestor(
            of: find.text('Rx Medications (5)'),
            matching: find.byType(Align),
          ).first,
        );
        expect(doctorRxAlign.alignment, Alignment.centerRight);

        // 6. Farmer clicks Save Prescription directly in Farmer Chat -> saves real PDF to device storage
        final saveChatBtn = find.text('Save Prescription');
        await tester.ensureVisible(saveChatBtn);
        await tester.pumpAndSettle();
        await tester.tap(saveChatBtn);
        await tester.pumpAndSettle();

        expect(find.text('Saved to Device'), findsOneWidget);

        final savedFiles = tempStorageDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.pdf'))
            .toList();
        expect(savedFiles.length, 1);

        final pdfText = latin1.decode(savedFiles.first.readAsBytesSync());
        expect(pdfText.startsWith('%PDF-1.4'), isTrue);
        expect(pdfText.contains('Tab. Oxytetracycline'), isTrue);
        expect(pdfText.contains('Inj. Meloxicam'), isTrue);
        expect(pdfText.contains('%%EOF'), isTrue);

        // 7. Farmer clicks View Rx to open full read-only prescription & save from screen too
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();
        final viewRxBtn = find.text('View Rx');
        await tester.ensureVisible(viewRxBtn);
        await tester.pumpAndSettle();
        await tester.tap(viewRxBtn);
        await tester.pumpAndSettle();

        expect(find.byType(VetPrescriptionScreen), findsOneWidget);
        expect(find.text('Doctor E-Prescription'), findsOneWidget);
        expect(find.byKey(const Key('prescription_send_to_farmer_btn')), findsNothing);
        expect(find.byKey(const Key('prescription_save_btn')), findsOneWidget);

        await tester.tap(find.byKey(const Key('prescription_save_btn')));
        await tester.pumpAndSettle();
        expect(find.textContaining('Saved on device:'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // 8. Verify VetConsultScreen -> Farmer Chat (4) live preview updates with Rx Sent
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            home: const VetConsultScreen(),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Farmer Chat (4)'));
        await tester.pumpAndSettle();
        expect(find.text('Rx Sent'), findsOneWidget);
        expect(find.textContaining('E-Prescription sent • Shyam (5 medicines)'), findsOneWidget);

        // 9. Verify Farmer side opening Chat with Dr. Priya Sharma receives the prescription on the LEFT
        final doc = VetDoctorRegistry.instance.doctors.first;
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            home: VetChatScreen(
              doctor: doc,
              isDoctorView: false,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Dr. Priya Sharma'), findsOneWidget);
        expect(find.text('Rx Medications (5)'), findsOneWidget);
        final farmerRxAlign = tester.widget<Align>(
          find.ancestor(
            of: find.text('Rx Medications (5)'),
            matching: find.byType(Align),
          ).first,
        );
        expect(farmerRxAlign.alignment, Alignment.centerLeft);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'VetPrescriptionScreen and VetChatScreen prescription card render cleanly in Dark Mode without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final gauriCase = VetClinicalCaseRepository.findByIdOrFallback('CASE-1024');
        final doc = VetDoctorRegistry.instance.doctors.first;
        final rx = VetPrescription.fromCase(
          gauriCase,
          doctorName: doc.name,
          doctorId: doc.id,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: VetPrescriptionScreen(
              prescription: rx,
              doctor: doc,
              farmerLocation: gauriCase.location,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tab. Oxytetracycline'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const Key('prescription_tab_1')));
        await tester.pumpAndSettle();
        expect(find.text('Step-by-Step Recovery Timeline'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Send to Farmer in Dark Mode -> verify VetChatScreen Dark Mode prescription card
        await tester.tap(find.byKey(const Key('prescription_send_to_farmer_btn')));
        await tester.pumpAndSettle();

        expect(find.byType(VetChatScreen), findsOneWidget);
        expect(find.textContaining('Verified E-Prescription'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
