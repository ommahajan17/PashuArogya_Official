import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pashuarogya_mobile_app/Model/vet/farmer_location_model.dart';
import 'package:pashuarogya_mobile_app/Model/vet/vet_case_detail_model.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_ai_health_analysis_screen.dart';

void main() {
  testWidgets(
    'AI summary does not present client-generated diagnoses or care',
    (tester) async {
      const caseData = VetCaseDetailData(
        id: 'CASE-TEST-1024',
        animalName: 'Gauri',
        species: 'Cow',
        breed: 'Gir',
        age: '4 yrs',
        gender: 'Female',
        tag: 'PA-TEST-1024',
        category: 'General',
        triage: 'MODERATE',
        riskColor: Colors.amber,
        reportedTime: 'Just now',
        imageAsset: '',
        keyObservations: ['Fever'],
        aiConfidence: 0,
        possibleCondition: 'Pending server analysis',
        differentials: [],
        farmerDescription: 'Reduced appetite',
        aiObservation: '',
        recommendedProtocol: '',
        vitals: {},
        historyEntries: [],
        location: FarmerLocation(
          farmerName: 'Test Farmer',
          village: 'Khed',
          fullAddress: 'Khed',
          landmark: '',
          phone: '',
          latitude: 0,
          longitude: 0,
          animalSummary: 'Cow',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(home: VetAiHealthAnalysisScreen(caseData: caseData)),
      );

      await tester.tap(find.byKey(const Key('ai_analysis_tab_3')));
      await tester.pumpAndSettle();

      expect(find.text('AI analysis unavailable'), findsOneWidget);
      expect(find.textContaining('Lumpy Skin Disease'), findsNothing);
      expect(find.textContaining('mg/kg'), findsNothing);
      expect(find.textContaining('Confidence'), findsNothing);

      final saveButton = tester.widget<ElevatedButton>(
        find.byKey(const Key('ai_save_to_case_report_btn')),
      );
      expect(saveButton.onPressed, isNull);
    },
  );
}
