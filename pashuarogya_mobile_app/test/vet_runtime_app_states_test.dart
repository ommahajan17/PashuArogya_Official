import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Model/vet/vet_case_detail_model.dart';
import 'package:pashuarogya_mobile_app/Services/firebase_auth_service.dart';
import 'package:pashuarogya_mobile_app/Services/network_connectivity_service.dart';
import 'package:pashuarogya_mobile_app/View/shell/main_shell.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_ai_health_analysis_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_bottom_nav_bar.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_cases_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_dashboard_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_more_popup_menu.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_more_screen.dart';
import 'package:pashuarogya_mobile_app/Widgets/app_runtime_states.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ThrowingWidget extends StatelessWidget {
  const _ThrowingWidget();

  @override
  Widget build(BuildContext context) {
    throw StateError('Simulated page build crash');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    VetClinicalCaseRepository.resetDefaultCases();
    NetworkConnectivityService.instance.resetForTesting();
    final state = AppState();
    await state.setLanguage('English');
  });

  tearDown(() {
    VetClinicalCaseRepository.resetDefaultCases();
    NetworkConnectivityService.instance.resetForTesting();
  });

  group('Runtime App States (Loading, Empty, Error, Offline) Integration Tests', () {
    testWidgets('1. Loading State appears automatically when VetCasesScreen data takes time to load', (tester) async {
      final completer = Completer<List<VetCaseDetailData>>();
      final seedCases = List<VetCaseDetailData>.from(VetClinicalCaseRepository.allCases);

      await tester.pumpWidget(
        MaterialApp(
          home: VetCasesScreen(
            loadCases: () => completer.future,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      // While waiting for data, the exact Loading State UI is shown (no "Loading State" section header)
      expect(find.byType(AppLoadingStateView), findsOneWidget);
      expect(find.text('Loading your data...'), findsOneWidget);
      expect(find.text('Loading State'), findsNothing);
      expect(find.text('App States'), findsNothing);

      // Complete async load
      completer.complete(seedCases);
      await tester.pumpAndSettle();

      expect(find.byType(AppLoadingStateView), findsNothing);
      expect(find.text('Clinical Cases'), findsOneWidget);
      expect(find.text('Shyam • Murrah Buffalo'), findsOneWidget);
    });

    testWidgets('1b. Loading State appears in VetAiHealthAnalysisScreen while AI analysis runs', (tester) async {
      final sampleCase = VetClinicalCaseRepository.allCases.first;
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: VetAiHealthAnalysisScreen(caseData: sampleCase),
        ),
      );
      await tester.pumpAndSettle();

      // Trigger AI re-scan from AppBar refresh button
      await tester.tap(find.byTooltip('Re-run AI Scan'));
      await tester.pump(const Duration(milliseconds: 80));

      expect(find.byType(AppLoadingStateView), findsOneWidget);
      expect(find.text('Loading your data...'), findsOneWidget);

      // Wait for simulated AI scan (350ms) to finish
      await tester.pumpAndSettle();
      expect(find.byType(AppLoadingStateView), findsNothing);
    });

    testWidgets('2. Empty State appears automatically in VetCasesScreen and VetDashboardScreen when no cases are assigned', (tester) async {
      VetClinicalCaseRepository.setAssignedCases(const []);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // Check VetCasesScreen
      await tester.pumpWidget(const MaterialApp(home: VetCasesScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(AppEmptyCasesStateView), findsOneWidget);
      expect(find.byKey(const Key('empty_cases_cow_illustration')), findsOneWidget);
      expect(find.text('No cases yet'), findsOneWidget);
      expect(find.text('New cases will appear here'), findsOneWidget);
      expect(find.text('Empty State'), findsNothing);

      // Check VetDashboardScreen
      await tester.pumpWidget(const MaterialApp(home: VetDashboardScreen()));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('No cases yet'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(AppEmptyCasesStateView), findsOneWidget);
      expect(find.text('No cases yet'), findsOneWidget);
      expect(find.text('New cases will appear here'), findsOneWidget);
    });

    testWidgets('3a. Error State appears automatically when data loading fails and Retry recovers cleanly', (tester) async {
      final seedCases = List<VetCaseDetailData>.from(VetClinicalCaseRepository.allCases);
      var shouldFail = true;

      await tester.pumpWidget(
        MaterialApp(
          home: VetCasesScreen(
            loadCases: () async {
              if (shouldFail) {
                throw Exception('Backend 503 failure');
              }
              return seedCases;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify exact Error State UI (no "Error State" section header)
      expect(find.byType(AppErrorStateView), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Please try again'), findsOneWidget);
      expect(find.text('Error State'), findsNothing);

      final retryBtn = find.byKey(const Key('app_error_retry_btn'));
      expect(retryBtn, findsOneWidget);

      // Tap Retry after error clears
      shouldFail = false;
      await tester.tap(retryBtn);
      await tester.pumpAndSettle();

      expect(find.byType(AppErrorStateView), findsNothing);
      expect(find.text('Shyam • Murrah Buffalo'), findsOneWidget);
    });

    testWidgets('3b. Global ErrorWidget.builder renders AppErrorStateView on any uncaught widget error across the app', (tester) async {
      final previousBuilder = ErrorWidget.builder;
      final previousOnError = FlutterError.onError;
      var retryTapped = false;

      addTearDown(() {
        ErrorWidget.builder = previousBuilder;
        FlutterError.onError = previousOnError;
      });

      FlutterError.onError = (_) {}; // suppress expected test error report
      installGlobalErrorWidget(onRetry: () => retryTapped = true);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: _ThrowingWidget(),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AppErrorStateView), findsOneWidget);
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Please try again'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

      await tester.tap(find.byKey(const Key('app_error_retry_btn')));
      expect(retryTapped, isTrue);
    });

    testWidgets('4. Offline State banner appears globally across pages when internet/Wi-Fi disconnects and disappears on reconnect', (tester) async {
      final connectivity = NetworkConnectivityService.instance;
      var simulatedOnline = false;
      connectivity.setProbeForTesting(() async => simulatedOnline);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => AppConnectivityGuard(
            connectivity: connectivity,
            child: child ?? const SizedBox.shrink(),
          ),
          home: const VetCasesScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Initially online -> offline banner is NOT shown
      expect(find.byKey(const Key('app_offline_banner')), findsNothing);
      expect(find.text('You are offline'), findsNothing);

      // Disconnect internet & Wi-Fi -> checkNow detects offline
      await connectivity.checkNow();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('app_offline_banner')), findsOneWidget);
      expect(find.byIcon(Icons.wifi_rounded), findsOneWidget);
      expect(find.text('You are offline'), findsOneWidget);
      expect(find.text('Some features may be limited'), findsOneWidget);
      expect(find.text('Offline State'), findsNothing);

      // Reconnect Wi-Fi and tap manual re-check icon -> banner hides cleanly
      simulatedOnline = true;
      await tester.tap(find.byKey(const Key('app_offline_recheck_btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('app_offline_banner')), findsNothing);
      expect(find.text('You are offline'), findsNothing);
    });

    testWidgets('5. No fake "States" menu section exists in Vet More popup or Settings', (tester) async {
      final state = AppState();
      await state.setRole(UserRole.veterinarian);
      final authService = FirebaseAuthService();

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: MainShell(state: state, authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(VetBottomNavBar),
          matching: find.text('More'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(VetMorePopupMenu), findsOneWidget);
      expect(find.textContaining('States'), findsNothing);

      // Open Settings and verify no States showcase section exists there either
      await tester.tap(
        find.descendant(
          of: find.byType(VetMorePopupMenu),
          matching: find.text('Settings'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(VetSettingsDetailView), findsOneWidget);
      expect(find.textContaining('States'), findsNothing);
    });

    testWidgets('6. All 4 runtime states translate cleanly to Marathi & Hindi with zero overflow on 320x568 in Light & Dark modes', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      for (final lang in ['English', 'मराठी', 'हिंदी']) {
        await AppState.instance.setLanguage(lang);
        for (final dark in [false, true]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData.light(),
              darkTheme: ThemeData.dark(),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      const AppLoadingStateView(animate: false),
                      const AppEmptyCasesStateView(),
                      AppErrorStateView(onRetry: () {}),
                      AppOfflineBanner(onRetry: () {}),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        }
      }

      // Spot-check Marathi text rendering
      await AppState.instance.setLanguage('मराठी');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const AppLoadingStateView(animate: false),
                  const AppEmptyCasesStateView(),
                  AppErrorStateView(onRetry: () {}),
                  AppOfflineBanner(onRetry: () {}),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.text('तुमचा डेटा लोड होत आहे...'), findsOneWidget);
      expect(find.text('अद्याप कोणतेही प्रकरण नाही'), findsOneWidget);
      expect(find.text('काहीतरी चूक झाली'), findsOneWidget);
      expect(find.text('तुम्ही ऑफलाइन आहात'), findsOneWidget);
    });
  });
}
