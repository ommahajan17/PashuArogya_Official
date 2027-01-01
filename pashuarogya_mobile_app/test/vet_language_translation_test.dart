import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Model/vet/vet_case_detail_model.dart';
import 'package:pashuarogya_mobile_app/Model/vet/vet_prescription_model.dart';
import 'package:pashuarogya_mobile_app/Services/firebase_auth_service.dart';
import 'package:pashuarogya_mobile_app/View/shell/main_shell.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_ai_health_analysis_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_case_detail_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_notifications_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_prescription_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await AppState.instance.setLanguage('English');
  });

  group('Full-App English / Marathi / Hindi Language Switch Tests', () {
    testWidgets(
      'Changing language in Vet Settings translates Settings, Bottom Nav, More Popup, Cases, Consult & Schedule live',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final state = AppState();
        await state.setLanguage('English');
        await state.setRole(UserRole.veterinarian);
        final auth = FirebaseAuthService();

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: MainShell(state: state, authService: auth),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Open More popup -> Settings
        final messenger = tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger));
        messenger.clearSnackBars();
        await tester.pumpAndSettle();
        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();

        // Verify English Settings & 3 language pills
        expect(find.text('Settings & Preferences'), findsOneWidget);
        expect(find.text('App Language'), findsOneWidget);
        expect(find.byKey(const Key('vet_lang_en')), findsOneWidget);
        expect(find.byKey(const Key('vet_lang_mr')), findsOneWidget);
        expect(find.byKey(const Key('vet_lang_hi')), findsOneWidget);

        // 2. Switch to Marathi (मराठी)
        await tester.tap(find.byKey(const Key('vet_lang_mr')));
        await tester.pumpAndSettle();

        expect(state.isMarathi, isTrue);
        expect(find.text('सेटिंग्ज आणि क्लिनिक प्राधान्ये'), findsOneWidget);
        expect(find.text('डार्क मोड प्रदर्शन'), findsOneWidget);
        expect(find.text('अॅप भाषा'), findsOneWidget);
        expect(find.text('पशुवैद्यकीय पोर्टलमधून साइन आउट करा'), findsOneWidget);

        // Persistent bottom nav translates to Marathi live
        expect(find.text('मुख्यपृष्ठ'), findsOneWidget);
        expect(find.text('प्रकरणे'), findsOneWidget);
        expect(find.text('सल्ला'), findsOneWidget);
        expect(find.text('वेळापत्रक'), findsOneWidget);
        expect(find.text('अधिक'), findsOneWidget);

        // Switch tabs to verify Cases, Consult & Schedule are all in Marathi
        await tester.tap(find.text('प्रकरणे'));
        await tester.pumpAndSettle();
        expect(find.text('क्लिनिकल प्रकरणे'), findsOneWidget);

        await tester.tap(find.text('सल्ला'));
        await tester.pumpAndSettle();
        expect(find.text('क्लिनिकल सल्लामसलत'), findsOneWidget);

        await tester.tap(find.text('वेळापत्रक'));
        await tester.pumpAndSettle();
        expect(find.text('क्लिनिकल वेळापत्रक'), findsOneWidget);

        // 3. Re-open More popup (in Marathi) -> Settings -> switch to Hindi (हिंदी)
        await tester.tap(find.text('अधिक'));
        await tester.pumpAndSettle();
        expect(find.text('प्रोफाइल'), findsOneWidget);
        expect(find.text('अहवाल'), findsOneWidget);
        expect(find.text('संसाधने'), findsOneWidget);
        expect(find.text('सेटिंग्ज'), findsOneWidget);

        await tester.tap(find.text('सेटिंग्ज'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('vet_lang_hi')));
        await tester.pumpAndSettle();

        expect(state.isHindi, isTrue);
        expect(find.text('सेटिंग्स और क्लिनिक प्राथमिकताएँ'), findsOneWidget);
        expect(find.text('डार्क मोड उपस्थिति'), findsOneWidget);
        expect(find.text('ऐप भाषा'), findsOneWidget);
        expect(find.text('पशुचिकित्सा पोर्टल से साइन आउट करें'), findsOneWidget);

        // Bottom nav translates to Hindi live
        expect(find.text('होम'), findsOneWidget);
        expect(find.text('मामले'), findsOneWidget);
        expect(find.text('परामर्श'), findsOneWidget);
        expect(find.text('शेड्यूल'), findsOneWidget);

        // 4. Switch back to English and verify clean restoration
        await tester.tap(find.byKey(const Key('vet_lang_en')));
        await tester.pumpAndSettle();

        expect(state.isEnglish, isTrue);
        expect(find.text('Settings & Preferences'), findsOneWidget);
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Cases'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Clinical sub-screens (Notifications, Case Details, AI Analysis, E-Prescription) render cleanly in Marathi & Hindi',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final gauriCase = VetClinicalCaseRepository.findByIdOrFallback('CASE-1024');
        final rx = VetPrescription.fromCase(gauriCase, doctorName: 'Dr. Priya Sharma');

        // Verify Marathi across all clinical screens
        await AppState.instance.setLanguage('मराठी');

        await tester.pumpWidget(const MaterialApp(home: VetNotificationsScreen()));
        await tester.pumpAndSettle();
        expect(find.text('सूचना'), findsOneWidget);
        expect(find.text('नवीन प्रकरण नेमले'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          MaterialApp(key: UniqueKey(), home: VetCaseDetailScreen(caseData: gauriCase)),
        );
        await tester.pumpAndSettle();
        expect(find.text('प्रकरण तपशील'), findsOneWidget);
        expect(find.text('सल्लामसलत सुरू करा'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          MaterialApp(key: UniqueKey(), home: VetAiHealthAnalysisScreen(caseData: gauriCase)),
        );
        await tester.pumpAndSettle();
        expect(find.text('AI आरोग्य विश्लेषण'), findsOneWidget);
        expect(find.text('समान आजार'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          MaterialApp(key: UniqueKey(), home: VetPrescriptionScreen(prescription: rx)),
        );
        await tester.pumpAndSettle();
        expect(find.text('ई-प्रिस्क्रिप्शन लिहा'), findsOneWidget);
        expect(find.text('प्रिस्क्रिप्शन जतन करा'), findsOneWidget);
        expect(find.text('शेतकऱ्याला पाठवा'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Verify Hindi across Notification & Prescription screens
        await AppState.instance.setLanguage('हिन्दी');

        await tester.pumpWidget(
          MaterialApp(key: UniqueKey(), home: const VetNotificationsScreen()),
        );
        await tester.pumpAndSettle();
        expect(find.text('सूचनाएं'), findsOneWidget);
        expect(find.text('नया मामला सौंपा गया'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          MaterialApp(key: UniqueKey(), home: VetPrescriptionScreen(prescription: rx)),
        );
        await tester.pumpAndSettle();
        expect(find.text('ई-प्रिस्क्रिप्शन लिखें'), findsOneWidget);
        expect(find.text('प्रिस्क्रिप्शन सहेजें'), findsOneWidget);
        expect(find.text('किसान को भेजें'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
