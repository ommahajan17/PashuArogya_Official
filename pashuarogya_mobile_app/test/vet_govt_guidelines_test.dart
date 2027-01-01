import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Services/prescription_storage_service.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_more_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_resource_detail_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.setLanguage('English');
    tempDir = Directory.systemTemp.createTempSync('pashuarogya_guideline_test_');
    PrescriptionStorageService.instance.testOverrideDirectory = tempDir;
  });

  tearDown(() async {
    PrescriptionStorageService.instance.testOverrideDirectory = null;
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
    await AppState.instance.setLanguage('English');
  });

  group('Knowledge Base Government Disease Guidelines Tests', () {
    testWidgets(
      'Guidelines tab shows disease-wise Government SOPs with treatment, prevention, quarantine & PDF download',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: const VetResourcesDetailView(isDark: true),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Verify all 4 category pills exist and Government Disease Guidelines card is NOT shown on Diseases tab
        expect(find.byKey(const Key('kb_tab_Diseases')), findsOneWidget);
        expect(find.byKey(const Key('kb_tab_Treatment')), findsOneWidget);
        expect(find.byKey(const Key('kb_tab_Prevention')), findsOneWidget);
        expect(find.byKey(const Key('kb_tab_Guidelines')), findsOneWidget);
        expect(find.text('Government Disease Guidelines'), findsNothing);

        // 2. Tap Guidelines tab
        final guidelinesTab = find.byKey(const Key('kb_tab_Guidelines'));
        await tester.ensureVisible(guidelinesTab);
        await tester.pumpAndSettle();
        await tester.tap(guidelinesTab);
        await tester.pumpAndSettle();

        // Verify Govt banner & disease-wise guideline items
        expect(find.text('Government Disease Guidelines'), findsOneWidget);
        expect(find.text('GOVT SOP'), findsWidgets);
        expect(find.text('Lumpy Skin Disease (LSD) — Govt. Guideline'), findsOneWidget);
        expect(find.text('African Swine Fever (ASF)'), findsOneWidget);
        expect(find.text('Avian Influenza (H5N1 Bird Flu)'), findsOneWidget);
        expect(find.text('PPR (Goat & Sheep Plague)'), findsOneWidget);

        // 3. Open Lumpy Skin Disease Govt Guideline and verify all clinical sections
        await tester.tap(find.text('Lumpy Skin Disease (LSD) — Govt. Guideline'));
        await tester.pumpAndSettle();

        expect(find.byType(VetResourceDetailScreen), findsOneWidget);
        expect(find.textContaining('DAHD/SOP/LSD-2026/014'), findsOneWidget);

        final detailScrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text('Clinical Symptoms & Triage Signs'),
          220,
          scrollable: detailScrollable,
        );
        expect(find.text('Clinical Symptoms & Triage Signs'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Veterinary Treatment Protocol (Rx)'),
          220,
          scrollable: detailScrollable,
        );
        expect(find.text('Veterinary Treatment Protocol (Rx)'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Prevention, Vaccination & Biosafety'),
          220,
          scrollable: detailScrollable,
        );
        expect(find.text('Prevention, Vaccination & Biosafety'), findsOneWidget);

        final quarantineHeading = find.text('Mandatory Quarantine & Reporting');
        await tester.scrollUntilVisible(
          quarantineHeading,
          250,
          scrollable: detailScrollable,
        );
        expect(quarantineHeading, findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Statutory Directives & VCI Regulations'),
          220,
          scrollable: detailScrollable,
        );
        expect(find.text('Statutory Directives & VCI Regulations'), findsOneWidget);

        // 4. Download Govt Guideline PDF to device storage
        await tester.tap(find.byTooltip('Download Clinical Guide (PDF)'));
        await tester.pumpAndSettle();

        final pdfs = tempDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.pdf'))
            .toList();
        expect(pdfs.length, 1);

        // 5. Return to Knowledge Base and test searching by disease name ("Swine")
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Swine');
        await tester.pumpAndSettle();
        expect(find.text('African Swine Fever (ASF)'), findsOneWidget);
        expect(find.text('DAHD/NAP-ASF/2026/08'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Guidelines tab label and banner translate cleanly in Marathi and Hindi without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        // Marathi
        await AppState.instance.setLanguage('मराठी');
        await tester.pumpWidget(
          const MaterialApp(home: VetResourcesDetailView(isDark: false)),
        );
        await tester.pumpAndSettle();

        final mrTab = find.byKey(const Key('kb_tab_Guidelines'));
        await tester.ensureVisible(mrTab);
        await tester.pumpAndSettle();
        expect(find.text('मार्गदर्शक तत्त्वे'), findsOneWidget);
        await tester.tap(mrTab);
        await tester.pumpAndSettle();
        expect(find.text('शासकीय आजार मार्गदर्शक तत्त्वे'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Hindi
        await AppState.instance.setLanguage('हिन्दी');
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            home: const VetResourcesDetailView(isDark: true),
          ),
        );
        await tester.pumpAndSettle();

        final hiTab = find.byKey(const Key('kb_tab_Guidelines'));
        await tester.ensureVisible(hiTab);
        await tester.pumpAndSettle();
        expect(find.text('दिशानिर्देश'), findsOneWidget);
        await tester.tap(hiTab);
        await tester.pumpAndSettle();
        expect(find.text('सरकारी रोग दिशानिर्देश'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
