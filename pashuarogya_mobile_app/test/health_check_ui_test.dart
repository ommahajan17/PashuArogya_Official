import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Model/app/brand.dart';
import 'package:pashuarogya_mobile_app/View/health/health_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpHealth(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    bool dark = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        home: const HealthScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('AI Health Check redesigned UI', () {
    testWidgets('shows header, patient section, 4 input tiles and CTA', (
      tester,
    ) async {
      await pumpHealth(tester);

      expect(find.text('AI Health Check'), findsOneWidget);
      expect(
        find.text('Clinical AI analysis is not configured'),
        findsOneWidget,
      );
      expect(find.text('Patient'), findsOneWidget);
      expect(find.text('Inputs captured locally'), findsOneWidget);
      expect(find.text('0 of 3 added'), findsOneWidget);
      expect(find.text('Take Photo'), findsOneWidget);
      expect(find.text('Record Video'), findsOneWidget);
      expect(find.text('Record Voice'), findsOneWidget);
      expect(find.text('Select Symptoms'), findsOneWidget);
      expect(find.text('AI analysis unavailable'), findsOneWidget);
    });

    testWidgets('selecting symptoms updates progress and summary card', (
      tester,
    ) async {
      await pumpHealth(tester);

      await tester.scrollUntilVisible(find.text('Select Symptoms'), 50.0);
      await tester.drag(find.byType(ListView), const Offset(0, -120));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select Symptoms'));
      await tester.pumpAndSettle();

      expect(find.text('Select symptoms'), findsOneWidget);
      await tester.tap(find.text('High Fever'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Diarrhea'));
      await tester.pumpAndSettle();

      expect(find.text('Apply (2)'), findsOneWidget);
      await tester.tap(find.text('Apply (2)'));
      await tester.pumpAndSettle();

      expect(find.text('1 of 3 added'), findsOneWidget);
      expect(find.text('2 symptoms selected'), findsOneWidget);
      expect(find.text('Reported symptoms'), findsOneWidget);
      expect(find.widgetWithText(InputChip, 'High Fever'), findsOneWidget);

      await tester.tap(find.byKey(const Key('health_ai_analysis_btn')));
      await tester.pumpAndSettle();
      expect(find.textContaining('AI analysis is unavailable'), findsOneWidget);
      expect(find.text('AI Health Report'), findsNothing);
    });

    testWidgets('how-it-works info sheet opens', (tester) async {
      await pumpHealth(tester);
      await tester.tap(find.byTooltip('How it works'));
      await tester.pumpAndSettle();
      expect(find.text('How AI Health Check works'), findsOneWidget);
    });

    for (final dark in [false, true]) {
      testWidgets('no overflow on compact 320x568 (dark: $dark)', (
        tester,
      ) async {
        await pumpHealth(tester, size: const Size(320, 568), dark: dark);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('uses Brand.cream background in light mode', (tester) async {
      await pumpHealth(tester, dark: false);
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, equals(Brand.cream));
    });
  });
}
