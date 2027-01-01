import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pashuarogya_mobile_app/Model/vet/vet_case_detail_model.dart';
import 'package:pashuarogya_mobile_app/View/animals/animal_profile_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/consultation_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/farmer_location_map_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_ai_health_analysis_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_case_detail_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_cases_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_chat_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_resource_detail_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Veterinarian Case Details Screen Tests', () {
    testWidgets('Tapping a case in VetCasesScreen opens full Case Details with Overview, AI Report, History, Owner tabs', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: VetCasesScreen()),
      );
      await tester.pumpAndSettle();

      // Filter to New Handoffs to open Gauri (Lumpy Skin Disease / Moderate Risk)
      final handoffChip = find.text('⚡ New Handoffs (2)');
      await tester.ensureVisible(handoffChip);
      await tester.pumpAndSettle();
      await tester.tap(handoffChip);
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Gauri').first);
      await tester.pumpAndSettle();

      // Verify Case Details layout matches design
      expect(find.byType(VetCaseDetailScreen), findsOneWidget);
      expect(find.text('Case Details'), findsOneWidget);
      expect(find.text('Gauri'), findsOneWidget);
      expect(find.text('Cow • 3 years • Female'), findsOneWidget);
      expect(find.text('MODERATE RISK'), findsOneWidget);

      // Overview tab content
      expect(find.text('Key Observations'), findsOneWidget);
      expect(find.text('AI Analysis'), findsOneWidget);
      expect(find.text('Confidence 82%'), findsOneWidget);
      expect(find.text('Possible Condition'), findsOneWidget);
      expect(find.text('Lumpy Skin Disease (LSD)'), findsOneWidget);
      expect(find.text("Farmer's Description"), findsOneWidget);

      // Bottom action dock
      expect(find.text('Start Consultation'), findsOneWidget);
      expect(find.text('Video Call'), findsOneWidget);
      expect(find.text('Chat'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);

      // Switch to AI Report tab
      await tester.tap(find.byKey(const Key('case_detail_tab_1')));
      await tester.pumpAndSettle();
      expect(find.text('AI Differential Diagnosis'), findsOneWidget);
      expect(find.text('Suggested Clinical Protocol & Dosage'), findsOneWidget);

      // Switch to History tab and test redirect to Animal Medical Records
      await tester.tap(find.byKey(const Key('case_detail_tab_2')));
      await tester.pumpAndSettle();
      expect(find.text('Clinical & Vaccination History'), findsOneWidget);
      await tester.tap(find.text('Open Full Animal Medical Records'));
      await tester.pumpAndSettle();
      expect(find.byType(AnimalProfileScreen), findsOneWidget);

      // Go back and switch to Owner tab
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('case_detail_tab_3')));
      await tester.pumpAndSettle();
      expect(find.text('Rajendra Patil'), findsOneWidget);
      expect(find.text('View Farm Location & Directions'), findsOneWidget);
    });

    testWidgets('Bottom dock Start Consultation, Video Call, Chat and Doctor More actions redirect properly', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final gauriCase = VetClinicalCaseRepository.findByIdOrFallback('CASE-1024');

      await tester.pumpWidget(
        MaterialApp(
          home: VetCaseDetailScreen(caseData: gauriCase),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Start Consultation -> ConsultationScreen
      await tester.tap(find.byKey(const Key('case_detail_start_consultation')));
      await tester.pumpAndSettle();
      expect(find.byType(ConsultationScreen), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // 2. Chat -> VetChatScreen
      await tester.tap(find.byKey(const Key('case_detail_chat')));
      await tester.pumpAndSettle();
      expect(find.byType(VetChatScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // 3. More button -> Doctor Clinical Actions sheet
      await tester.tap(find.byKey(const Key('case_detail_more')));
      await tester.pumpAndSettle();

      expect(find.text('Doctor Clinical Actions'), findsOneWidget);
      expect(find.text('Write E-Prescription (Rx)'), findsOneWidget);
      expect(find.text('Farm Location & Directions'), findsOneWidget);
      expect(find.text('Animal Medical Records'), findsOneWidget);
      expect(find.text('Schedule Follow-Up Visit'), findsOneWidget);
      expect(find.text('Clinical Protocol & Dosage Guide'), findsOneWidget);
      expect(find.text('Update Case Status / Escalate 1962'), findsOneWidget);

      // Tap Farm Location & Directions inside More -> FarmerLocationMapScreen
      await tester.tap(find.text('Farm Location & Directions'));
      await tester.pumpAndSettle();
      expect(find.byType(FarmerLocationMapScreen), findsOneWidget);

      // Return and open More -> Clinical Protocol & Dosage Guide -> VetResourceDetailScreen
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('case_detail_more')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clinical Protocol & Dosage Guide'));
      await tester.pumpAndSettle();
      expect(find.byType(VetResourceDetailScreen), findsOneWidget);

      // Return and test Update Case Status live update
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('case_detail_more')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update Case Status / Escalate 1962'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Under Treatment'));
      await tester.pumpAndSettle();

      expect(find.text('Under Treatment'), findsOneWidget);
    });

    testWidgets('VetCaseDetailScreen adapts cleanly to Dark Mode without overflow', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final emergencyCase = VetClinicalCaseRepository.findByIdOrFallback('CASE-1025');

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: VetCaseDetailScreen(caseData: emergencyCase),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Case Details'), findsOneWidget);
      expect(find.text('Shyam'), findsOneWidget);
      expect(find.text('CRITICAL EMERGENCY'), findsOneWidget);
      expect(find.text('Start Consultation'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AI Report tab AI Analyze opens VetAiHealthAnalysisScreen with working Image, Video, Symptoms, Summary & live case update', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final gauriCase = VetClinicalCaseRepository.findByIdOrFallback('CASE-1024');

      await tester.pumpWidget(
        MaterialApp(
          home: VetCaseDetailScreen(caseData: gauriCase),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to AI Report tab and tap AI Analyze button
      await tester.tap(find.byKey(const Key('case_detail_tab_1')));
      await tester.pumpAndSettle();

      final aiAnalyzeBtn = find.byKey(const Key('case_detail_ai_analyze_btn'));
      expect(aiAnalyzeBtn, findsOneWidget);
      expect(find.text('AI Analyze'), findsOneWidget);

      await tester.tap(aiAnalyzeBtn);
      await tester.pumpAndSettle();

      // Verify AI Health Analysis screen & 4 tabs
      expect(find.byType(VetAiHealthAnalysisScreen), findsOneWidget);
      expect(find.text('AI Health Analysis'), findsOneWidget);
      expect(find.byKey(const Key('ai_analysis_tab_0')), findsOneWidget);
      expect(find.byKey(const Key('ai_analysis_tab_1')), findsOneWidget);
      expect(find.byKey(const Key('ai_analysis_tab_2')), findsOneWidget);
      expect(find.byKey(const Key('ai_analysis_tab_3')), findsOneWidget);

      // Image tab content: detection card, Similar Conditions, 3 thumbnails
      expect(find.text('Detected Skin Lesions'), findsOneWidget);
      expect(find.text('Similar Conditions'), findsOneWidget);
      expect(find.byKey(const Key('ai_image_thumb_0')), findsOneWidget);
      expect(find.byKey(const Key('ai_image_thumb_1')), findsOneWidget);
      expect(find.byKey(const Key('ai_image_thumb_2')), findsOneWidget);

      // Toggle AI bounding box overlay & select second thumbnail
      await tester.tap(find.text('AI Overlay ON'));
      await tester.pumpAndSettle();
      expect(find.text('AI Overlay OFF'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('ai_image_thumb_1')));
      await tester.tap(find.byKey(const Key('ai_image_thumb_1')));
      await tester.pumpAndSettle();
      expect(find.text('Detected Cutaneous Nodules & Coat Roughness'), findsOneWidget);

      // Switch to Video tab and run Video AI Analysis
      await tester.tap(find.byKey(const Key('ai_analysis_tab_1')));
      await tester.pumpAndSettle();
      expect(find.text('Record Video'), findsOneWidget);
      expect(find.text('Upload Video'), findsOneWidget);

      final runVideoBtn = find.byKey(const Key('ai_run_video_analysis_btn'));
      await tester.ensureVisible(runVideoBtn);
      await tester.tap(runVideoBtn);
      await tester.pumpAndSettle();
      expect(find.text('Analyzed'), findsOneWidget);

      // Switch to Symptoms tab, select symptom, update vitals & analyze
      await tester.tap(find.byKey(const Key('ai_analysis_tab_2')));
      await tester.pumpAndSettle();
      expect(find.text('Select Observed Clinical Symptoms'), findsOneWidget);

      await tester.tap(find.text('Superficial Lymph Swelling'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('ai_temp_field')));
      await tester.enterText(find.byKey(const Key('ai_temp_field')), '104.6°F');
      await tester.enterText(find.byKey(const Key('ai_hr_field')), '86 bpm');
      await tester.pumpAndSettle();

      final analyzeSymptomsBtn = find.byKey(const Key('ai_analyze_symptoms_btn'));
      await tester.ensureVisible(analyzeSymptomsBtn);
      await tester.tap(analyzeSymptomsBtn);
      await tester.pumpAndSettle();

      // Automatically switched to Summary tab with updated findings
      expect(find.text('Recommended Treatment Protocol'), findsOneWidget);
      expect(find.textContaining('104.6°F'), findsOneWidget);
      expect(find.textContaining('86 bpm'), findsOneWidget);

      // Save & Update Case AI Report back to Case Details
      final saveBtn = find.byKey(const Key('ai_save_to_case_report_btn'));
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      // Returned to VetCaseDetailScreen with live updated AI Report & vitals
      expect(find.byType(VetCaseDetailScreen), findsOneWidget);
      expect(find.text('104.6°F'), findsOneWidget);
      expect(find.text('86 bpm'), findsOneWidget);
      expect(find.textContaining('Doctor AI Re-Analysis'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('VetAiHealthAnalysisScreen renders cleanly in Dark Mode across all 4 tabs without overflow', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final emergencyCase = VetClinicalCaseRepository.findByIdOrFallback('CASE-1025');

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: VetAiHealthAnalysisScreen(caseData: emergencyCase),
        ),
      );
      await tester.pumpAndSettle();

      // Walk through all 4 tabs in Dark Mode
      for (int i = 0; i < 4; i++) {
        await tester.tap(find.byKey(Key('ai_analysis_tab_$i')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
