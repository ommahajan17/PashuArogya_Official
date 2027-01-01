import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Controller/animals/animals_controller.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/View/animals/animals_screen.dart';
import 'package:pashuarogya_mobile_app/View/profile/app_settings_screen.dart';
import 'package:pashuarogya_mobile_app/Widgets/pashu_animation.dart';
import 'package:pashuarogya_mobile_app/Widgets/pashu_app_states.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PashuArogya App States (Loading, Empty, Error, Offline) Tests', () {
    // -------------------------------------------------------------------------
    // 1. Loading State (Image 0)
    // -------------------------------------------------------------------------
    testWidgets('PashuLoadingDots renders 4 dots with screenshot opacity wave', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: PashuLoadingDots(
                count: 4,
                animate: false,
              ),
            ),
          ),
        ),
      );

      final dotsFinder = find.byType(Container);
      expect(dotsFinder, findsAtLeastNWidgets(4));
    });

    testWidgets('PashuLoadingCard displays exact layout: App States, Logo, Loading data..., 4 dots', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: PashuLoadingCard(
                headerTitle: 'App States',
                message: 'Loading data...',
                animate: false,
              ),
            ),
          ),
        ),
      );

      expect(find.text('App States'), findsOneWidget);
      expect(find.byType(PashuLoadingLogo), findsOneWidget);
      expect(find.text('Loading data...'), findsOneWidget);
      expect(find.byType(PashuLoadingDots), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // 2. Empty State (Image 1)
    // -------------------------------------------------------------------------
    testWidgets('PashuEmptyCard displays exact layout without "Empty State" header: Cow illustration, No animals yet, Add your first animal, Add Animal button', (tester) async {
      var actionTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: PashuEmptyCard(
                title: 'No animals yet',
                subtitle: 'Add your first animal',
                buttonText: 'Add Animal',
                onAction: () => actionTriggered = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Empty State'), findsNothing);
      expect(find.byType(CowLineArtIllustration), findsOneWidget);
      expect(find.text('No animals yet'), findsOneWidget);
      expect(find.text('Add your first animal'), findsOneWidget);

      final buttonFinder = find.widgetWithText(ElevatedButton, 'Add Animal');
      expect(buttonFinder, findsOneWidget);

      await tester.tap(buttonFinder);
      expect(actionTriggered, isTrue);
    });

    // -------------------------------------------------------------------------
    // 3. Error State (Image 2)
    // -------------------------------------------------------------------------
    testWidgets('PashuErrorCard displays exact layout: Error State, Warning badge, Something went wrong, Please try again, Retry button', (tester) async {
      var retryTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: PashuErrorCard(
                headerTitle: 'Error State',
                title: 'Something went wrong',
                subtitle: 'Please try again',
                buttonText: 'Retry',
                onRetry: () => retryTriggered = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Error State'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Please try again'), findsOneWidget);

      final retryBtnFinder = find.widgetWithText(ElevatedButton, 'Retry');
      expect(retryBtnFinder, findsOneWidget);

      await tester.tap(retryBtnFinder);
      expect(retryTriggered, isTrue);
    });

    // -------------------------------------------------------------------------
    // 4. Offline State (Image 3)
    // -------------------------------------------------------------------------
    testWidgets('PashuOfflineCard displays exact layout: Offline State, Wi-Fi badge, You are offline, Some features may be limited', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: PashuOfflineCard(
                headerTitle: 'Offline State',
                title: 'You are offline',
                subtitle: 'Some features may be limited',
              ),
            ),
          ),
        ),
      );

      expect(find.text('Offline State'), findsOneWidget);
      expect(find.byIcon(Icons.wifi_rounded), findsOneWidget);
      expect(find.text('You are offline'), findsOneWidget);
      expect(find.text('Some features may be limited'), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // 5. Unified PashuAppStateCard
    // -------------------------------------------------------------------------
    testWidgets('PashuAppStateCard correctly delegates across all 4 state types', (tester) async {
      for (final type in AppStateType.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: PashuAppStateCard(
                  type: type,
                  animate: false,
                ),
              ),
            ),
          ),
        );

        switch (type) {
          case AppStateType.loading:
            expect(find.text('App States'), findsOneWidget);
            expect(find.text('Loading data...'), findsOneWidget);
            break;
          case AppStateType.empty:
            expect(find.text('Empty State'), findsNothing);
            expect(find.text('No animals yet'), findsOneWidget);
            break;
          case AppStateType.error:
            expect(find.text('Error State'), findsOneWidget);
            expect(find.text('Something went wrong'), findsOneWidget);
            break;
          case AppStateType.offline:
            expect(find.text('Offline State'), findsOneWidget);
            expect(find.text('You are offline'), findsOneWidget);
            break;
        }
      }
    });

    // -------------------------------------------------------------------------
    // 6. PashuAnimation integrations
    // -------------------------------------------------------------------------
    testWidgets('PashuAnimation integrates loading, emptyAnimals, error, and offline', (tester) async {
      // Loading
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PashuAnimation(type: PashuAnimationType.loading),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Loading data...'), findsOneWidget);
      expect(find.byType(PashuLoadingDots), findsOneWidget);

      // Empty animals
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PashuAnimation(type: PashuAnimationType.emptyAnimals),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('No animals yet'), findsOneWidget);
      expect(find.text('Add your first animal'), findsOneWidget);
      expect(find.byType(CowLineArtIllustration), findsOneWidget);

      // Error
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PashuAnimation(
              type: PashuAnimationType.error,
              onRetry: () => retried = true,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Please try again'), findsOneWidget);
      final retryBtn = find.widgetWithText(FilledButton, 'Retry');
      expect(retryBtn, findsOneWidget);
      await tester.tap(retryBtn);
      expect(retried, isTrue);

      // Offline
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PashuAnimation(type: PashuAnimationType.offline),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('You are offline'), findsOneWidget);
      expect(find.text('Some features may be limited'), findsOneWidget);
      expect(find.byIcon(Icons.wifi_rounded), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // 7. AnimalsScreen Empty State Integration
    // -------------------------------------------------------------------------
    testWidgets('AnimalsScreen shows truthful auth error state when unauthenticated', (tester) async {
      final controller = AnimalsController()..clearSession();
      expect(controller.animals, isEmpty);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AnimalsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Animal records are unavailable'), findsOneWidget);
      expect(find.text('Please sign in again to continue.'), findsOneWidget);
      expect(find.byTooltip('Retry'), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // 8. AppSettingsScreen Clean Settings (No App States Preview Tile)
    // -------------------------------------------------------------------------
    testWidgets('AppSettingsScreen does not contain App States & Feedback Screens section', (tester) async {
      final state = AppState();
      await tester.pumpWidget(
        MaterialApp(
          home: AppSettingsScreen(state: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('App States & Feedback Screens'), findsNothing);
      expect(find.text('Preview Loading, Empty, Error, and Offline states'), findsNothing);
      expect(find.text('Language & Display'), findsOneWidget);
      expect(find.text('Dark Theme'), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // 9. Zero Overflow on Compact 320x568 (Light & Dark)
    // -------------------------------------------------------------------------
    for (final dark in [false, true]) {
      testWidgets('Zero overflow on compact 320x568 screen across all 4 states (dark: $dark)', (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        for (final type in AppStateType.values) {
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData.light(),
              darkTheme: ThemeData.dark(),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              home: Scaffold(
                body: Center(
                  child: SingleChildScrollView(
                    child: PashuAppStateCard(
                      type: type,
                      animate: false,
                    ),
                  ),
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
        }
      });
    }
  });
}
