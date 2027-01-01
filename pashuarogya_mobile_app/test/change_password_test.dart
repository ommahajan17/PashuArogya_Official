import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Services/firebase_auth_service.dart';
import 'package:pashuarogya_mobile_app/View/profile/change_password_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ChangePasswordScreen UI & Logic Tests', () {
    late FirebaseAuthService authService;

    setUp(() {
      authService = FirebaseAuthService(ready: false);
    });

    testWidgets('Renders all security fields, headings, and CTA button',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: ChangePasswordScreen(authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Change Password'), findsOneWidget);
      expect(find.text('Account Security'), findsOneWidget);
      expect(find.text('Current Password'), findsOneWidget);
      expect(find.text('New Password'), findsOneWidget);
      expect(find.text('Confirm New Password'), findsOneWidget);
      expect(find.text('Update Password'), findsOneWidget);
      expect(find.text('Forgot Current Password?'), findsOneWidget);
    });

    testWidgets('Validates empty fields on submission', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangePasswordScreen(authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      // Tap submit with empty fields
      await tester.tap(find.text('Update Password'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your current password.'), findsOneWidget);
    });

    testWidgets('Live password strength indicator updates as user types',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangePasswordScreen(authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      final newPassField = find.byType(TextFormField).at(1);
      await tester.enterText(newPassField, 'Pass123!');
      await tester.pumpAndSettle();

      expect(find.text('8+ chars'), findsOneWidget);
      expect(find.text('Uppercase'), findsOneWidget);
      expect(find.text('Lowercase'), findsOneWidget);
      expect(find.text('Number'), findsOneWidget);
      expect(find.text('Symbol'), findsOneWidget);
    });

    testWidgets('Zero overflow on compact 320x568 mobile screen', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: ChangePasswordScreen(authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
