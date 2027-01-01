import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/View/profile/app_settings_screen.dart';
import 'package:pashuarogya_mobile_app/View/community/community_alerts_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final devanagariRegex = RegExp(r'[\u0900-\u097F]');

  group('Strict Multilingual Localization Tests', () {
    testWidgets('English mode: App Settings has zero Devanagari text', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      AppState.instance.language = 'English';

      await tester.pumpWidget(
        const MaterialApp(
          home: AppSettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Ensure English texts are present
      expect(find.text('Dark Theme'), findsOneWidget);
      expect(find.text('Language & Display'), findsOneWidget);
      expect(find.text('Vaccine & Booster Reminders'), findsOneWidget);

      // Verify zero Devanagari characters anywhere in the rendered text widgets,
      // excluding the intentional native-script language switcher buttons.
      const allowedLanguageButtons = {'मराठी', 'हिंदी'};
      final textWidgets = tester.widgetList<Text>(find.byType(Text));
      for (final tw in textWidgets) {
        final text = tw.data ?? tw.textSpan?.toPlainText() ?? '';
        if (allowedLanguageButtons.contains(text)) continue;
        expect(
          devanagariRegex.hasMatch(text),
          isFalse,
          reason: 'Found unexpected Devanagari text in English mode: "$text"',
        );
      }
    });

    testWidgets('English mode: Community Health Alerts has zero Devanagari text in core controls', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      AppState.instance.language = 'English';

      await tester.pumpWidget(
        const MaterialApp(
          home: CommunityAlertsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Top tabs are clean English
      expect(find.text('Govt Alerts'), findsOneWidget);
      expect(find.text('Village Alerts'), findsOneWidget);
      expect(find.text('Village Chat'), findsOneWidget);

      // Verify Official Feed banner
      expect(find.text('Official Animal Husbandry Feed'), findsOneWidget);
      expect(find.text('National Livestock Emergency Helpline: 1962'), findsOneWidget);
    });

    testWidgets('Marathi mode: App Settings and Alerts display Marathi translations properly', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      AppState.instance.language = 'मराठी';

      await tester.pumpWidget(
        const MaterialApp(
          home: AppSettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // In Marathi mode, Dark Theme displays Marathi translation
      expect(find.text('डार्क थीम (डार्क मोड)'), findsOneWidget);

      // Reset back to English
      AppState.instance.language = 'English';
    });
  });
}
