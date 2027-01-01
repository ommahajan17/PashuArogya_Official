import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Services/firebase_auth_service.dart';
import 'package:pashuarogya_mobile_app/View/auth/sign_in_screen.dart';
import 'package:pashuarogya_mobile_app/View/splash/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('SignInScreen UI & Responsiveness Tests', () {
    testWidgets('Renders clean greeting without space before comma', (
      tester,
    ) async {
      final state = AppState();
      await state.setRole(UserRole.farmer);
      final auth = FirebaseAuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: SignInScreen(
            state: state,
            authService: auth,
            onNavigateToRegister: () {},
            onOtpRequested: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check clean title without space before comma
      expect(find.text('Welcome Back, Farmer'), findsOneWidget);
      expect(find.text('Welcome Back , Farmer'), findsNothing);
    });

    testWidgets(
      'Zero overflow on compact 320x568 screen (iPhone SE / compact Android)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final state = AppState();
        await state.setRole(UserRole.farmer);
        final auth = FirebaseAuthService();

        await tester.pumpWidget(
          MaterialApp(
            home: SignInScreen(
              state: state,
              authService: auth,
              onNavigateToRegister: () {},
              onOtpRequested: (_, _) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify that options wrap gracefully without 75px or any overflow
        expect(tester.takeException(), isNull);
        expect(find.text('Forgot password?'), findsOneWidget);
        expect(find.text('Sign in with OTP instead'), findsOneWidget);
        expect(find.text('Sign In'), findsOneWidget);
        expect(find.text('Continue with Google / Gmail'), findsOneWidget);
        expect(find.text('Register Here'), findsOneWidget);
      },
    );

    testWidgets(
      'Toggling OTP button switches primary CTA label without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final state = AppState();
        final auth = FirebaseAuthService();

        await tester.pumpWidget(
          MaterialApp(
            home: SignInScreen(
              state: state,
              authService: auth,
              onNavigateToRegister: () {},
              onOtpRequested: (_, _) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap "Sign in with OTP instead"
        await tester.ensureVisible(find.text('Sign in with OTP instead'));
        await tester.tap(find.text('Sign in with OTP instead'));
        await tester.pumpAndSettle();

        expect(find.text('Send 6-Digit Email OTP'), findsOneWidget);
        expect(find.text('Sign in with password'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('SplashScreen UI Tests', () {
    testWidgets('Skip button is completely removed from SplashScreen', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: SplashScreen(onFinished: () {})),
      );
      await tester.pump();

      // Verify branded content renders
      expect(find.text('PashuArogya'), findsOneWidget);
      expect(find.text('AI-Powered Preventive Healthcare'), findsOneWidget);

      // Verify Skip button is NOT present
      expect(find.text('Skip'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 3));
    });
  });
}
