import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Controller/app/app_controller.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Services/firebase_auth_service.dart';
import 'package:pashuarogya_mobile_app/View/auth/registration_screen.dart';
import 'package:pashuarogya_mobile_app/View/auth/sign_in_screen.dart';
import 'package:pashuarogya_mobile_app/View/role/role_selection_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Role Selection & Clean Top-Left Navigation Tests', () {
    testWidgets('RoleSelectionScreen displays only Farmer, Veterinarian, Goshala and excludes Medical Store', (tester) async {
      final appState = AppState();
      final controller = AppController(appState);

      await tester.pumpWidget(
        MaterialApp(
          home: RoleSelectionScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Verify the 3 roles exist
      expect(find.text('Farmer'), findsOneWidget);
      expect(find.text('Veterinarian'), findsOneWidget);
      expect(find.text('Goshala'), findsOneWidget);

      // Verify Medical Store login option is NOT displayed
      expect(find.text('Medical Store'), findsNothing);
      expect(find.text('Manage pharmacy inventory and fulfill medicine orders'), findsNothing);
    });

    testWidgets('SignInScreen has no Change Role button and back button is at standard top-left AppBar', (tester) async {
      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);

      await tester.pumpWidget(
        MaterialApp(
          home: SignInScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            onNavigateToRegister: () {},
            onOtpRequested: (email, id) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Change Role button removed
      expect(find.text('Change Role'), findsNothing);

      // Back button in AppBar
      final backButton = find.byType(BackButton).evaluate().isNotEmpty
          ? find.byType(BackButton)
          : find.widgetWithIcon(IconButton, Icons.arrow_back_rounded);
      expect(backButton, findsOneWidget);

      // Verify back button is in AppBar leading slot (top-left)
      final backPos = tester.getTopLeft(backButton);
      expect(backPos.dx, lessThanOrEqualTo(24.0));
      expect(backPos.dy, lessThanOrEqualTo(60.0));

      // Tapping back clears role to return to role selection
      await tester.tap(backButton);
      await tester.pumpAndSettle();
      expect(appState.role, isNull);
    });

    testWidgets('RegistrationScreen has no Change Role button and back button is at standard top-left AppBar', (tester) async {
      final appState = AppState();
      await appState.setRole(UserRole.veterinarian);

      await tester.pumpWidget(
        MaterialApp(
          home: RegistrationScreen(
            state: appState,
            authService: FirebaseAuthService(ready: false),
            onNavigateToSignIn: () {},
            onOtpRequested: (payload, id) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Change Role button removed
      expect(find.text('Change Role'), findsNothing);

      // Back button in AppBar
      final backButton = find.widgetWithIcon(IconButton, Icons.arrow_back_rounded);
      expect(backButton, findsOneWidget);

      // Top-left position
      final backPos = tester.getTopLeft(backButton);
      expect(backPos.dx, lessThanOrEqualTo(24.0));
      expect(backPos.dy, lessThanOrEqualTo(60.0));
    });
  });
}
