import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Controller/animals/animals_controller.dart';
import 'package:pashuarogya_mobile_app/Model/app/app_state.dart';
import 'package:pashuarogya_mobile_app/Model/goshala/goshala_adoption_model.dart';
import 'package:pashuarogya_mobile_app/Model/goshala/goshala_daily_care_model.dart';
import 'package:pashuarogya_mobile_app/Model/goshala/goshala_inventory_model.dart';
import 'package:pashuarogya_mobile_app/Model/goshala/goshala_shelter_care_model.dart';
import 'package:pashuarogya_mobile_app/Model/goshala/goshala_store_model.dart';
import 'package:pashuarogya_mobile_app/Model/goshala/goshala_transfer_model.dart';
import 'package:pashuarogya_mobile_app/Services/firebase_auth_service.dart';
import 'package:pashuarogya_mobile_app/Services/goshala_notification_service.dart';
import 'package:pashuarogya_mobile_app/Services/user_role_service.dart';
import 'package:pashuarogya_mobile_app/View/goshala/goshala_animals_screen.dart';
import 'package:pashuarogya_mobile_app/View/goshala/goshala_bottom_nav_bar.dart';
import 'package:pashuarogya_mobile_app/View/goshala/goshala_care_screen.dart';
import 'package:pashuarogya_mobile_app/View/goshala/goshala_community_support_screen.dart';
import 'package:pashuarogya_mobile_app/View/goshala/goshala_more_screen.dart';
import 'package:pashuarogya_mobile_app/View/goshala/goshala_reports_screen.dart';
import 'package:pashuarogya_mobile_app/View/goshala/goshala_requests_screen.dart';
import 'package:pashuarogya_mobile_app/View/shell/farmer_bottom_nav_bar.dart';
import 'package:pashuarogya_mobile_app/View/shell/main_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GoshalaDailyCareRepository.instance.resetForTesting();
    GoshalaShelterCareRepository.instance.resetForTesting();
    GoshalaAdoptionRepository.instance.resetForTesting();
    GoshalaTransferRepository.instance.resetForTesting();
    GoshalaInventoryRepository.instance.resetForTesting();
    GoshalaStoreRepository.instance.resetForTesting();
    GoshalaNotificationService.instance.resetForTesting();
  });

  group('Goshala Bottom Navigation Bar & 5-Tab Shell Tests', () {
    testWidgets(
      'Goshala portal displays floating oval GoshalaBottomNavBar with Home, Animals, Care, Requests, Profile',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('shreeram@goshala.org');
        await appState.updateProfile(
          name: 'Shree Ram Goshala',
          villageName: 'Khed',
          districtName: 'Pune',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // GoshalaBottomNavBar is shown (not FarmerBottomNavBar)
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
        expect(find.byType(FarmerBottomNavBar), findsNothing);

        // Matches the exact floating oval capsule geometry (BorderRadius 32 & sleek height)
        final navContainer = tester.widget<Container>(
          find.byKey(const Key('goshala_oval_bottom_nav_bar')),
        );
        final decoration = navContainer.decoration as BoxDecoration;
        expect(decoration.borderRadius, BorderRadius.circular(32));

        final navSize = tester.getSize(
          find.byKey(const Key('goshala_oval_bottom_nav_bar')),
        );
        expect(navSize.height, lessThanOrEqualTo(76));

        // Exact 5 tab labels & icons from specification
        final navFinder = find.byType(GoshalaBottomNavBar);
        expect(
          find.descendant(of: navFinder, matching: find.text('Home')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navFinder, matching: find.text('Animals')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navFinder, matching: find.text('Care')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navFinder, matching: find.text('Requests')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navFinder, matching: find.text('Profile')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navFinder, matching: find.text('More')),
          findsNothing,
        );

        expect(
          find.descendant(
            of: navFinder,
            matching: find.byIcon(Icons.home_rounded),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: navFinder,
            matching: find.byIcon(Icons.pets_outlined),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: navFinder,
            matching: find.byIcon(Icons.medical_services_outlined),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: navFinder,
            matching: find.byIcon(Icons.assignment_outlined),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: navFinder,
            matching: find.byIcon(Icons.person_outline_rounded),
          ),
          findsOneWidget,
        );

        // Home tab shows real logged-in Goshala name, location, hero banner, 4 KPI cards, 8 quick actions, Today's Overview & essentials
        expect(find.text('Shree Ram Goshala'), findsWidgets);
        expect(find.text('Khed, Pune'), findsOneWidget);
        expect(
          find.byKey(const Key('goshala_home_hero_banner')),
          findsOneWidget,
        );

        // 4 Color-tinted KPI Stat Cards
        expect(find.text('Total Animals'), findsOneWidget);
        expect(find.text('New Intake'), findsOneWidget);
        expect(find.text('Under Treatment'), findsOneWidget);
        expect(find.text('Adoption Ready'), findsOneWidget);

        // Quick Action Grid (Rows 1-2 with 3 tiles each + Row 3 Daily Care & Adoption)
        final row1 = find.byKey(const Key('goshala_quick_actions_row_1'));
        final row2 = find.byKey(const Key('goshala_quick_actions_row_2'));
        final row3 = find.byKey(const Key('goshala_quick_actions_row_3'));
        expect(row1, findsOneWidget);
        expect(row2, findsOneWidget);
        expect(row3, findsOneWidget);
        expect(
          find.descendant(of: row1, matching: find.text('Add Animal')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row1, matching: find.text('Health Check')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row1, matching: find.text('Treatment')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row2, matching: find.text('Requests')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row2, matching: find.text('Community')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row2, matching: find.text('Reports')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row3, matching: find.text('Daily Care')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row3, matching: find.text('Adoption')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row3, matching: find.text('Transfer')),
          findsOneWidget,
        );

        // Shelter Capacity & Fodder Stock appears ABOVE Today's Overview, and Urgent Rescue Alert is removed
        await tester.scrollUntilVisible(
          find.text('5 Adoption Inquiries'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.byKey(const Key('goshala_shelter_capacity_card')),
          findsOneWidget,
        );
        expect(find.text('Shelter Capacity & Stock'), findsOneWidget);
        expect(
          find.byKey(const Key('goshala_todays_overview_card')),
          findsOneWidget,
        );
        expect(find.text("Today's Overview"), findsOneWidget);
        expect(find.text('2 New Requests'), findsOneWidget);
        expect(find.text('1 Vet Visit Scheduled'), findsOneWidget);
        expect(find.text('3 Follow-ups Due'), findsOneWidget);
        expect(find.text('5 Adoption Inquiries'), findsOneWidget);

        final capacityTop = tester
            .getTopLeft(find.byKey(const Key('goshala_shelter_capacity_card')))
            .dy;
        final overviewTop = tester
            .getTopLeft(find.byKey(const Key('goshala_todays_overview_card')))
            .dy;
        expect(capacityTop, lessThan(overviewTop));

        expect(find.text('Urgent Rescue Alert'), findsNothing);
        expect(find.text('1962 Vet'), findsNothing);
      },
    );

    testWidgets(
      'Goshala Home quick actions open Add Animal intake, Reports, Adoption requests, and Vet Visit sheet',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('seva@goshala.org');
        await appState.updateProfile(
          name: 'Gau Seva Dham',
          villageName: 'Wagholi',
          districtName: 'Pune',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Add Animal quick action opens 3-stage Animal Intake flow
        await tester.tap(find.text('Add Animal'));
        await tester.pumpAndSettle();
        expect(find.text('Animal Intake'), findsOneWidget);
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
        expect(find.text('Intake Type'), findsOneWidget);
        expect(find.text('Rescue / Stray'), findsOneWidget);
        expect(find.text('Surrender'), findsOneWidget);
        expect(find.text('Transfer'), findsOneWidget);
        expect(find.text('Donated'), findsOneWidget);
        expect(find.text('Add Photos'), findsOneWidget);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 2. Reports quick action opens Goshala Analytics screen
        await tester.tap(find.text('Reports'));
        await tester.pumpAndSettle();
        expect(find.text('Goshala Analytics'), findsOneWidget);
        expect(find.text('This Month'), findsOneWidget);
        expect(find.text('Animal Count Trend'), findsOneWidget);
        expect(find.text('View Detailed Report'), findsOneWidget);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 3. Today's Overview -> 5 Adoption Inquiries opens Adoption & Rehoming Requests tab
        await tester.scrollUntilVisible(
          find.text('5 Adoption Inquiries'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('5 Adoption Inquiries'));
        await tester.pumpAndSettle();
        expect(find.text('Adoption & Rehoming'), findsOneWidget);
        expect(
          find.text('Sita — Healthy Sahiwal Heifer (1.5 yrs)'),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 4. Today's Overview -> 1 Vet Visit Scheduled opens vet visit details sheet
        await tester.ensureVisible(find.text('1 Vet Visit Scheduled'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('1 Vet Visit Scheduled'));
        await tester.pumpAndSettle();
        expect(find.text('Scheduled Veterinary Visit'), findsOneWidget);
      },
    );

    testWidgets(
      'Tapping all 5 Goshala tabs opens Animals, Care, Requests, and Profile with working interactions',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('kamdhenu@trust.org');
        await UserRoleService().saveGoshalaApplication(
          email: 'kamdhenu@trust.org',
          details: {
            'goshala_name': 'Kamdhenu Goshala Trust',
            'trustee_name': 'Jayesh Nanaware',
            'phone': '+91 98765 43210',
            'village': 'Narhe',
            'district': 'Pune',
            'shelter_capacity': '200',
          },
        );
        await appState.updateProfile(
          name: 'Kamdhenu Goshala Trust',
          villageName: 'Narhe',
          districtName: 'Pune',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final navFinder = find.byType(GoshalaBottomNavBar);

        // 1. Tap Animals tab
        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Animals')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaAnimalsScreen), findsOneWidget);
        expect(find.text('My Animals'), findsOneWidget);

        // 2. Tap Care tab -> Health check, treatment, daily care and nutrition
        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Care')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaCareScreen), findsOneWidget);
        expect(find.text('Health Check'), findsOneWidget);
        expect(find.text('Care & Vaccines'), findsOneWidget);
        expect(find.text('Nutrition & Fodder'), findsOneWidget);
        expect(find.text('2 / 4 completed'), findsOneWidget);

        // 3. Tap Requests tab -> Shelter Requests UI (All | Shelter | Rescue | Donation)
        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Requests')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaRequestsScreen), findsOneWidget);
        expect(find.text('Shelter Requests'), findsOneWidget);
        final reqFilterBar = find.byKey(
          const Key('goshala_requests_filter_bar'),
        );
        expect(
          find.descendant(of: reqFilterBar, matching: find.text('All')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: reqFilterBar, matching: find.text('Shelter')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: reqFilterBar, matching: find.text('Rescue')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: reqFilterBar, matching: find.text('Donation')),
          findsOneWidget,
        );
        expect(find.text('Injured Cow Rescue'), findsOneWidget);
        expect(find.text('Stray Calf Shelter'), findsOneWidget);
        expect(find.text('Temporary Care'), findsOneWidget);

        // Filter to Rescue and accept the first pending request
        await tester.tap(
          find.descendant(of: reqFilterBar, matching: find.text('Rescue')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Injured Cow Rescue'), findsOneWidget);
        expect(find.text('From: Ramesh Patil'), findsOneWidget);
        expect(find.text('Wagholi • 2 km'), findsOneWidget);
        await tester.tap(find.byKey(const Key('shelter_req_accept_REQ-2041')));
        await tester.pumpAndSettle();
        expect(find.text('Accepted'), findsOneWidget);
        expect(find.text('REQ-2041 marked as Accepted'), findsOneWidget);
        expect(find.text('Add to Animals'), findsOneWidget);

        // Verify the bottom SnackBar is compact and single-line (text & action aligned horizontally)
        final snackBarRect = tester.getRect(
          find
              .ancestor(
                of: find.text('REQ-2041 marked as Accepted'),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(snackBarRect.height, lessThanOrEqualTo(56));
        final msgCenterY = tester
            .getCenter(find.text('REQ-2041 marked as Accepted'))
            .dy;
        final actionCenterY = tester.getCenter(find.text('Add to Animals')).dy;
        expect((msgCenterY - actionCenterY).abs(), lessThan(8));

        // Verify the bottom SnackBar notification auto-dismisses after 5 seconds
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(find.text('REQ-2041 marked as Accepted'), findsNothing);

        // 4. Tap Profile tab -> Identity card + categorized SETTINGS section where each item opens its own page
        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Profile')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaMoreScreen), findsOneWidget);
        expect(
          find.descendant(
            of: navFinder,
            matching: find.byIcon(Icons.person_rounded),
          ),
          findsOneWidget,
        );
        expect(find.text('Goshala profile & settings'), findsOneWidget);
        expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
        expect(find.text('Goshala Profile & Account'), findsNothing);
        expect(find.text('Edit Shelter Details'), findsNothing);
        expect(find.text('App Settings'), findsNothing);
        expect(find.text('SETTINGS'), findsOneWidget);
        expect(find.text('Language & Display'), findsOneWidget);
        expect(find.text('Notifications & Field Alerts'), findsOneWidget);
        expect(find.text('Connectivity & Storage'), findsOneWidget);
        expect(find.text('Account & Security'), findsOneWidget);
        expect(find.text('Help & Support'), findsOneWidget);
        expect(find.text('Community Support'), findsNothing);
        expect(find.text('Community Alerts & Village Network'), findsNothing);
        expect(find.text('Shelter Notifications'), findsNothing);
        expect(find.text('Kamdhenu Goshala Trust'), findsWidgets);
        // Registered owner name is hydrated and displayed on Profile card
        expect(
          find.byKey(const Key('goshala_profile_owner_name')),
          findsOneWidget,
        );
        expect(find.text('Owner: Jayesh Nanaware'), findsOneWidget);

        // Tap pencil edit icon -> Edit Profile displays Goshala Name & registered Owner / Trustee Name
        await tester.tap(find.byTooltip('Edit Profile'));
        await tester.pumpAndSettle();
        expect(find.text('Goshala Name *'), findsOneWidget);
        expect(find.text('Owner / Trustee Name *'), findsOneWidget);
        final ownerField = tester.widget<TextFormField>(
          find.byKey(const Key('edit_profile_owner_name_field')),
        );
        expect(ownerField.controller?.text, equals('Jayesh Nanaware'));
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 4a. Tap Language & Display -> opens dedicated page with Dark Theme & App Language
        await tester.tap(
          find.byKey(const Key('goshala_settings_tile_language_display')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(GoshalaLanguageDisplaySettingsScreen),
          findsOneWidget,
        );
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
        expect(find.text('Dark Theme'), findsOneWidget);
        expect(find.text('App Language'), findsOneWidget);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 4b. Tap Notifications & Field Alerts -> opens dedicated page with Daily Log Reminder, Vaccine & Outbreak toggles
        await tester.tap(
          find.byKey(const Key('goshala_settings_tile_notifications_alerts')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(GoshalaNotificationsAlertsSettingsScreen),
          findsOneWidget,
        );
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
        expect(
          find.byKey(const Key('goshala_daily_reminder_card')),
          findsOneWidget,
        );
        expect(find.textContaining('Daily Log Reminder'), findsOneWidget);
        expect(
          find.byKey(const Key('goshala_daily_reminder_time_btn')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('goshala_daily_reminder_switch')),
          findsOneWidget,
        );
        expect(find.text('Vaccine & Booster Reminders'), findsOneWidget);
        expect(find.text('Village Outbreak Radar (SMS)'), findsOneWidget);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 4c. Tap Connectivity & Storage -> opens dedicated page with Offline Sync & Temporary Image Cache
        await tester.tap(
          find.byKey(const Key('goshala_settings_tile_connectivity_storage')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(GoshalaConnectivityStorageSettingsScreen),
          findsOneWidget,
        );
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
        expect(find.text('Offline Sync & Local Database'), findsOneWidget);
        expect(find.text('Temporary Image Cache'), findsOneWidget);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 4d. Tap Account & Security -> opens dedicated page with Change Password & Biometric Lock
        await tester.tap(
          find.byKey(const Key('goshala_settings_tile_account_security')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(GoshalaAccountSecuritySettingsScreen),
          findsOneWidget,
        );
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
        expect(find.text('Change Password'), findsOneWidget);
        expect(find.text('Biometric / PIN Shelter Lock'), findsOneWidget);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'GoshalaBottomNavBar adapts cleanly to Dark Mode and compact 320px width with zero overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('dark@goshala.org');
        await appState.setDarkMode(true);

        await tester.pumpWidget(
          MaterialApp(
            themeMode: ThemeMode.dark,
            darkTheme: ThemeData.dark(),
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
      },
    );

    testWidgets(
      'Back arrow buttons beside Animal Care and Requests return to the previous page',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('backnav@goshala.org');
        await appState.updateProfile(
          name: 'Shree Ram Goshala',
          villageName: 'Haveli',
          districtName: 'Pune',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final navFinder = find.byType(GoshalaBottomNavBar);

        // Navigate Home -> Animals -> Care
        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Animals')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaAnimalsScreen), findsOneWidget);

        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Care')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaCareScreen), findsOneWidget);

        // Tap back arrow beside Animal Care -> returns to Animals (previous page)
        final careBackBtn = find.descendant(
          of: find.byType(GoshalaCareScreen),
          matching: find.byIcon(Icons.arrow_back_rounded),
        );
        expect(careBackBtn, findsOneWidget);
        await tester.tap(careBackBtn);
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaAnimalsScreen), findsOneWidget);

        // Navigate Animals -> Requests, then tap back arrow beside Requests -> returns to Animals
        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Requests')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaRequestsScreen), findsOneWidget);

        final reqBackBtn = find.descendant(
          of: find.byType(GoshalaRequestsScreen),
          matching: find.byIcon(Icons.arrow_back_rounded),
        );
        expect(reqBackBtn, findsOneWidget);
        await tester.tap(reqBackBtn);
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaAnimalsScreen), findsOneWidget);

        // Navigate Animals -> Profile, then tap back arrow beside Profile -> returns to Animals
        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Profile')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaMoreScreen), findsOneWidget);

        final profileBackBtn = find.descendant(
          of: find.byType(GoshalaMoreScreen),
          matching: find.byIcon(Icons.arrow_back_rounded),
        );
        expect(profileBackBtn, findsOneWidget);
        await tester.tap(profileBackBtn);
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaAnimalsScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Goshala Analytics updates KPIs, trend chart, and detailed report dynamically when date or month changes',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('analytics@goshala.org');
        await appState.updateProfile(
          name: 'Shree Ram Goshala',
          villageName: 'Haveli',
          districtName: 'Pune',
        );

        await tester.pumpWidget(
          MaterialApp(home: GoshalaReportsScreen(state: appState)),
        );
        await tester.pumpAndSettle();

        // Default: This Month view matching reference image
        expect(find.text('Goshala Analytics'), findsOneWidget);
        expect(find.text('This Month'), findsOneWidget);
        expect(find.text('Total Animals'), findsOneWidget);
        expect(find.text('New Intake'), findsOneWidget);
        expect(find.text('Adoptions'), findsOneWidget);
        expect(find.text('Treatments'), findsOneWidget);
        expect(find.text('Animal Count Trend'), findsOneWidget);
        expect(find.text('Jan'), findsOneWidget);
        expect(find.text('Jun'), findsOneWidget);

        // Switch period via dropdown pill -> Last Month
        await tester.tap(find.byKey(const Key('analytics_period_selector')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Last Month'));
        await tester.pumpAndSettle();

        expect(find.text('Last Month'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('analytics_kpi_total_animals')),
            matching: find.text('39'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('analytics_kpi_new_intake')),
            matching: find.text('9'),
          ),
          findsOneWidget,
        );
        expect(find.text('Wk 1'), findsOneWidget);
        expect(find.text('End'), findsOneWidget);

        // Switch via Month picker to March
        await tester.tap(find.byKey(const Key('analytics_period_selector')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Choose Specific Month'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mar'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Apply Month'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Mar '), findsWidgets);

        // Open View Detailed Report and verify it matches selected month
        await tester.tap(
          find.byKey(const Key('analytics_view_detailed_report_btn')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Detailed Goshala Report'), findsOneWidget);
        expect(find.text('Export Report Summary'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Community quick action opens Community Support with Donations, Volunteers, Medical Camps, and Awareness Programs sub-screens',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('community@goshala.org');
        await appState.updateProfile(
          name: 'Shree Ram Goshala',
          villageName: 'Haveli',
          districtName: 'Pune',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap Community quick action on Home
        await tester.tap(find.text('Community'));
        await tester.pumpAndSettle();

        expect(find.byType(GoshalaCommunitySupportScreen), findsOneWidget);
        expect(find.text('Community Support'), findsOneWidget);
        expect(find.text('Donations'), findsOneWidget);
        expect(
          find.text('Receive food, medicine, fund support'),
          findsOneWidget,
        );
        expect(find.text('Volunteers'), findsOneWidget);
        expect(find.text('Manage and assign volunteers'), findsOneWidget);
        expect(find.text('Medical Camps'), findsOneWidget);
        expect(
          find.text('Organize/participate in local camps'),
          findsOneWidget,
        );
        expect(find.text('Awareness Programs'), findsOneWidget);
        expect(find.text('Animal care and welfare education'), findsOneWidget);

        // 1. Open Donations & publish a new donation appeal (regression test for TextEditingController disposal)
        await tester.tap(find.byKey(const Key('community_card_donations')));
        await tester.pumpAndSettle();
        expect(
          find.text('Green Fodder & Maize Silage Support'),
          findsOneWidget,
        );
        expect(find.text('80G Eligible'), findsOneWidget);

        await tester.tap(find.text('New Appeal'));
        await tester.pumpAndSettle();
        expect(find.text('Request Community Support'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextField, 'Appeal Title *'),
          'Winter Fodder Support Drive',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Target Quantity / Amount *'),
          '500 kg Green Fodder',
        );
        await tester.tap(find.text('Publish Support Appeal'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Winter Fodder Support Drive'), findsOneWidget);
        expect(find.text('Goal: 500 kg Green Fodder'), findsOneWidget);

        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 2. Open Volunteers
        await tester.tap(find.byKey(const Key('community_card_volunteers')));
        await tester.pumpAndSettle();
        expect(find.text('Suresh More'), findsOneWidget);
        expect(find.text('Assign Task'), findsWidgets);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 3. Open Medical Camps
        await tester.tap(find.byKey(const Key('community_card_medical_camps')));
        await tester.pumpAndSettle();
        expect(
          find.text('FMD & Lumpy Skin Vaccination Mega Camp'),
          findsOneWidget,
        );
        expect(find.text('Participate in Camp'), findsWidgets);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 4. Open Awareness Programs & add a custom program with specific place, time, and agenda
        await tester.tap(find.byKey(const Key('community_card_awareness')));
        await tester.pumpAndSettle();
        expect(
          find.text('Preventing Plastic Ingestion in Stray Cattle'),
          findsOneWidget,
        );

        // Tap + Add Program
        await tester.tap(find.byKey(const Key('add_awareness_program_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Add Awareness Program'), findsOneWidget);

        // Verify validation when submitted empty
        await tester.tap(find.text('Schedule Awareness Program'));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Please fill in program title, place, specific time, and agenda.',
          ),
          findsOneWidget,
        );

        // Fill custom title, place, specific time, and multi-line agenda
        await tester.enterText(
          find.widgetWithText(TextField, 'Program Title *'),
          'Zero-Plastic Cattle Safety Drive',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Place / Venue *'),
          'Wagholi Gram Panchayat Chowk, Pune',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Specific Time *'),
          '4:30 PM – 6:00 PM',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Specific Agenda *'),
          'Segregate market waste before dumping\nDistribute clean cattle feeding bins\nShare 1962 helpline stickers',
        );

        await tester.tap(find.text('Schedule Awareness Program'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Newly added program appears at the top with exact place, time, and agenda
        expect(find.text('Zero-Plastic Cattle Safety Drive'), findsOneWidget);
        expect(find.text('Wagholi Gram Panchayat Chowk, Pune'), findsOneWidget);
        expect(find.textContaining('4:30 PM – 6:00 PM'), findsOneWidget);
        expect(find.text('Scheduled'), findsOneWidget);

        // Tap the new awareness program card to view its full agenda & takeaways
        await tester.tap(find.text('Zero-Plastic Cattle Safety Drive'));
        await tester.pumpAndSettle();
        expect(find.text('Program Agenda'), findsOneWidget);
        expect(find.text('Key Welfare Takeaways'), findsOneWidget);
        expect(
          find.text('Segregate market waste before dumping'),
          findsOneWidget,
        );
        expect(
          find.text('Distribute clean cattle feeding bins'),
          findsOneWidget,
        );
        expect(find.text('Share 1962 helpline stickers'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Close sheet, go back, and re-enter Awareness Programs to confirm persistence
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('community_card_awareness')));
        await tester.pumpAndSettle();
        expect(find.text('Zero-Plastic Cattle Safety Drive'), findsOneWidget);
        expect(find.text('Wagholi Gram Panchayat Chowk, Pune'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Goshala My Animals displays All/Healthy/Treatment/Adoption filters, animal cards, status update, and + Add Animal CTA',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('animals@goshala.org');

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap Animals tab
        final navFinder = find.byType(GoshalaBottomNavBar);
        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Animals')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(GoshalaAnimalsScreen), findsOneWidget);
        expect(find.text('My Animals'), findsOneWidget);

        // Verify all 4 filter pills exist
        final filterBar = find.byKey(const Key('goshala_animals_filter_bar'));
        expect(
          find.descendant(of: filterBar, matching: find.text('All')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: filterBar, matching: find.text('Healthy')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: filterBar, matching: find.text('Treatment')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: filterBar, matching: find.text('Adoption')),
          findsOneWidget,
        );

        // Verify seeded reference cards appear cleanly
        expect(find.text('Gauri'), findsOneWidget);
        expect(find.text('Cow • 3 years'), findsOneWidget);
        expect(find.text('Rani'), findsOneWidget);
        expect(find.text('Buffalo • 5 years'), findsWidgets);
        expect(find.text('Moti'), findsOneWidget);
        expect(find.text('Calf • 1 year'), findsOneWidget);
        expect(find.text('Kali'), findsOneWidget);
        expect(find.text('Cow • 4 years'), findsOneWidget);
        expect(find.text('Adoption Ready'), findsOneWidget);

        // Filter to Treatment -> shows Rani (Under Treatment) and hides Kali
        await tester.tap(
          find.descendant(of: filterBar, matching: find.text('Treatment')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Rani'), findsOneWidget);
        expect(find.text('Kali'), findsNothing);

        // Filter to Adoption -> shows Kali (Adoption Ready) and hides Rani
        await tester.tap(
          find.descendant(of: filterBar, matching: find.text('Adoption')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Kali'), findsOneWidget);
        expect(find.text('Rani'), findsNothing);

        // Back to All -> tap bottom "+ Add Animal" button and complete all 3 stages
        await tester.tap(
          find.descendant(of: filterBar, matching: find.text('All')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('goshala_my_animals_add_btn')));
        await tester.pumpAndSettle();

        // Stage 1: Intake Type & Add Photos (max 5)
        expect(find.text('Animal Intake'), findsOneWidget);
        expect(find.text('Intake Type'), findsOneWidget);
        expect(find.text('Rescue / Stray'), findsOneWidget);
        expect(find.text('Surrender'), findsOneWidget);
        expect(find.text('Transfer'), findsOneWidget);
        expect(find.text('Donated'), findsOneWidget);
        expect(find.text('(max 5)'), findsOneWidget);

        await tester.tap(find.text('Donated'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('intake_next_btn')));
        await tester.pumpAndSettle();

        // Stage 2: Animal Details
        expect(find.text('Animal Details'), findsOneWidget);
        expect(find.text('Estimated Age'), findsOneWidget);
        expect(find.text('Weight (Kg)'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextField, 'Name (Optional)'),
          'Kamdhenu',
        );
        await tester.enterText(find.byKey(const Key('intake_age_field')), '4');
        await tester.enterText(
          find.byKey(const Key('intake_weight_field')),
          '280',
        );
        await tester.tap(find.byKey(const Key('intake_next_btn')));
        await tester.pumpAndSettle();

        // Stage 3: Initial Health Check
        expect(find.text('Initial Health Check'), findsOneWidget);
        expect(find.text('Body Condition'), findsOneWidget);
        expect(find.text('Good'), findsOneWidget);
        expect(find.text('Moderate'), findsOneWidget);
        expect(find.text('Poor'), findsOneWidget);
        expect(find.text('Visible Issues'), findsOneWidget);
        expect(find.text('Skin'), findsOneWidget);
        expect(find.text('Injury'), findsOneWidget);
        expect(find.text('Lameness'), findsOneWidget);

        await tester.tap(find.text('Skin'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('intake_notes_field')),
          'Multiple small skin lesions observed.',
        );
        await tester.tap(find.byKey(const Key('intake_submit_btn')));
        await tester.pumpAndSettle();

        expect(find.text('Kamdhenu'), findsOneWidget);
        expect(find.text('Cow • 4 years'), findsWidgets);
        expect(tester.takeException(), isNull);

        // Drain SnackBar & OfflineSyncService timers cleanly
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Goshala Animal Profile hides Sell & Transfer and Update Details, enforces View-Only on personal/medical/previous records, and allows Update Health Record only',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('profile@goshala.org');

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Navigate to My Animals -> tap Rani -> Animal Hub -> View Full Record (AnimalProfileScreen)
        final navFinder = find.byType(GoshalaBottomNavBar);
        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Animals')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Rani'));
        await tester.pumpAndSettle();
        expect(find.text('AI Health Check'), findsOneWidget);
        expect(find.text('Veterinary Consultation'), findsOneWidget);
        expect(find.text('Prescription'), findsOneWidget);
        expect(find.text('Treatment Plan'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('goshala_hub_view_full_record_btn')),
        );
        await tester.pumpAndSettle();

        // Verify profile opened for Rani
        expect(find.text("Rani's Profile"), findsOneWidget);

        // 1. Sell & Transfer and Edit Details must be completely absent for Goshala
        expect(find.text('Sell & Transfer'), findsNothing);
        expect(find.text('Sell & Transfer Animal Ownership'), findsNothing);
        expect(find.text('Sell'), findsNothing);
        expect(find.text('Update Details'), findsNothing);
        expect(find.byIcon(Icons.handshake_rounded), findsNothing);
        expect(find.byTooltip('Update Animal Details'), findsNothing);

        // 2. Only "Update Health Record" action is exposed
        expect(
          find.byKey(const Key('goshala_update_health_record_btn')),
          findsOneWidget,
        );
        expect(find.text('Previous records: View Only'), findsOneWidget);

        // 3. Personal Info (Basic Info) is strictly View-Only (no Edit Details button)
        await tester.tap(find.text('Basic Info'));
        await tester.pumpAndSettle();
        expect(find.textContaining('View-Only'), findsWidgets);
        expect(find.text('Edit Details'), findsNothing);
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        // 4. Vaccinations & Deworming are strictly View-Only (no Add/Save form)
        await tester.tap(find.text('Vaccinations'));
        await tester.pumpAndSettle();
        expect(
          find.text('Previous Medical Record • View-Only for Goshala'),
          findsOneWidget,
        );
        expect(find.text('Save Vaccination Record'), findsNothing);
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Deworming'));
        await tester.pumpAndSettle();
        expect(
          find.text('Previous Medical Record • View-Only for Goshala'),
          findsOneWidget,
        );
        expect(find.text('Save Deworming Log'), findsNothing);
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // 5. Calving & Milk Records are strictly View-Only
        await tester.tap(find.text('Calving & Calves'));
        await tester.pumpAndSettle();
        expect(
          find.text('Previous Farm & Medical Record • View-Only for Goshala'),
          findsOneWidget,
        );
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Milk Records'));
        await tester.pumpAndSettle();
        expect(
          find.text('Previous Farm & Medical Record • View-Only for Goshala'),
          findsOneWidget,
        );
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // 6. Goshala owner CAN update the health record
        await tester.tap(
          find.byKey(const Key('goshala_update_health_record_btn')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Save Health Record'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextField, 'Health Observation / Care Update *'),
          'Hoof dressing done, appetite improved',
        );
        await tester.tap(find.text('Save Health Record'));
        await tester.pumpAndSettle();

        expect(find.text('Health record updated for Rani.'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Drain SnackBar & OfflineSyncService timers cleanly
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Goshala Animal Hub supports multimodal AI Health Check + record update, Vet Directory -> Vet Consultation profile, Doctor Prescriptions history, and Doctor-Only Treatment Plan',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('hub@goshala.org');

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap Animals -> Gauri -> GoshalaAnimalHubScreen (Image 1)
        final navFinder = find.byType(GoshalaBottomNavBar);
        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Animals')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Gauri'));
        await tester.pumpAndSettle();

        final hubTabs = find.byKey(const Key('goshala_animal_hub_tabs'));
        expect(
          find.descendant(of: hubTabs, matching: find.text('Health')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: hubTabs, matching: find.text('Treatment')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: hubTabs, matching: find.text('History')),
          findsOneWidget,
        );
        expect(find.text('AI Health Check'), findsOneWidget);
        expect(find.text('Veterinary Consultation'), findsOneWidget);
        expect(find.text('Prescription'), findsOneWidget);
        expect(find.text('Treatment Plan'), findsOneWidget);
        expect(find.text('View Full Record'), findsOneWidget);

        // 1. AI Health Check: Clinical AI Triage UI (Image 2) + multimodal inputs + update record
        await tester.tap(find.byKey(const Key('goshala_hub_ai_health_check')));
        await tester.pumpAndSettle();
        expect(find.text('AI analysis unavailable'), findsOneWidget);
        expect(
          find.text('Clinical AI analysis is not configured'),
          findsOneWidget,
        );
        expect(find.text('Patient'), findsOneWidget);
        expect(find.text('Inputs captured locally'), findsOneWidget);
        expect(find.text('0 of 4 added'), findsOneWidget);
        expect(find.byKey(const Key('goshala_ai_image_input')), findsOneWidget);
        expect(find.byKey(const Key('goshala_ai_video_input')), findsOneWidget);
        expect(find.byKey(const Key('goshala_ai_voice_btn')), findsOneWidget);
        expect(
          find.byKey(const Key('goshala_ai_symptoms_input')),
          findsOneWidget,
        );
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);

        // Open Select Symptoms modal -> select clinical symptoms -> Apply
        await tester.ensureVisible(
          find.byKey(const Key('goshala_ai_symptoms_input')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('goshala_ai_symptoms_input')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Skin Nodules / Lesions'));
        await tester.tap(find.text('High Fever'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('goshala_ai_symptoms_apply_btn')),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('1 of 4 added'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('1 of 4 added'), findsOneWidget);

        // Open Record Voice modal -> capture voice note
        await tester.ensureVisible(
          find.byKey(const Key('goshala_ai_voice_btn')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('goshala_ai_voice_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('goshala_ai_voice_transcript_field')),
          'Caretaker observed reduced appetite today.',
        );
        await tester.tap(find.byKey(const Key('goshala_ai_voice_confirm_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Caretaker observation (local only)'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('2 of 4 added'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('2 of 4 added'), findsOneWidget);

        // AI analysis remains unavailable until its backend service is configured.
        await tester.tap(find.byKey(const Key('goshala_ai_run_analysis_btn')));
        await tester.pumpAndSettle();

        expect(find.text('AI analysis unavailable'), findsOneWidget);
        expect(find.byKey(const Key('goshala_ai_result_card')), findsNothing);
        expect(
          find.byKey(const Key('goshala_ai_update_record_btn')),
          findsNothing,
        );

        // Return to the Animal Hub; the unavailable AI flow makes no clinical updates.
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(find.text('AI Health Check'), findsOneWidget);

        // 2. Veterinary Consultation: Doctor Directory (Nearest filter) -> Vet Consultation Profile (Image 4)
        await tester.tap(find.byKey(const Key('goshala_hub_vet_consultation')));
        await tester.pumpAndSettle();
        expect(find.text('Veterinary Doctors'), findsOneWidget);
        expect(find.text('Dr. Priya Sharma'), findsOneWidget);
        expect(find.text('Dr. Amit Kulkarni'), findsOneWidget);

        final vetFilterBar = find.byKey(const Key('goshala_vet_filter_bar'));
        await tester.tap(
          find.descendant(of: vetFilterBar, matching: find.text('Nearest')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Dr. Priya Sharma'), findsOneWidget);

        await tester.tap(find.text('Dr. Priya Sharma'));
        await tester.pumpAndSettle();

        expect(find.text('Vet Consultation'), findsOneWidget);
        expect(find.text('Dr. Priya Sharma'), findsOneWidget);
        expect(find.text('B.V.Sc & A.H.'), findsOneWidget);
        expect(
          find.textContaining('Consultation: Today, 11:00 AM'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('vet_consult_chat_tile')), findsOneWidget);
        expect(find.byKey(const Key('vet_consult_audio_tile')), findsOneWidget);
        expect(find.byKey(const Key('vet_consult_video_tile')), findsOneWidget);
        expect(find.text('Case: Gauri (Cow)'), findsOneWidget);
        expect(
          find.byKey(const Key('vet_start_consultation_btn')),
          findsOneWidget,
        );

        // Return to Animal Hub
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 3. Prescription: shows Current + Past History doctor prescriptions
        await tester.tap(find.byKey(const Key('goshala_hub_prescription')));
        await tester.pumpAndSettle();
        expect(find.text('Prescriptions'), findsOneWidget);
        expect(find.text('Current Rx'), findsWidgets);
        expect(find.text('Past History'), findsWidgets);
        expect(find.textContaining('Tab. Oxytetracycline'), findsWidgets);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 4. Treatment Plan: Doctor-Prescribed Only view
        await tester.tap(find.byKey(const Key('goshala_hub_treatment_plan')));
        await tester.pumpAndSettle();
        expect(find.text('Treatment Plan'), findsOneWidget);
        expect(
          find.textContaining('Doctor Prescribed Plan Only'),
          findsOneWidget,
        );
        expect(find.text('Doctor Treatment Phases'), findsWidgets);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // Drain SnackBar & OfflineSyncService timers cleanly
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Daily Care quick action supports per-animal checkboxes, missed red indicator, Daily/Weekly/Monthly analysis, custom edit/delete logs, treatment completion, and 1-click multi-animal update',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('dailycare@goshala.org');

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Tap Daily Care Quick Action on Home Dashboard
        expect(
          find.byKey(const Key('goshala_quick_action_daily_care')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const Key('goshala_quick_action_daily_care')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Daily Care'), findsOneWidget);
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
        expect(find.text('Gauri'), findsOneWidget);
        expect(find.text('Rani'), findsOneWidget);

        // 2. Open Gauri's Daily Care Log (Image 2 UI)
        await tester.tap(find.text('Gauri'));
        await tester.pumpAndSettle();

        expect(find.text('Daily Care Log'), findsOneWidget);
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
        expect(find.byKey(const Key('daily_care_date_pill')), findsOneWidget);
        expect(find.text('Morning Feed'), findsOneWidget);
        expect(find.text('Water Provided'), findsOneWidget);
        expect(find.text('Shelter Cleaning'), findsOneWidget);
        expect(find.text('Health Observation'), findsOneWidget);
        expect(
          find.byKey(const Key('daily_care_save_log_btn')),
          findsOneWidget,
        );

        // 3. Mark "Shelter Cleaning" as Missed -> shows red Missed badge
        await tester.tap(
          find.byKey(const Key('daily_care_task_menu_shelter_cleaning')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mark Missed'));
        await tester.pumpAndSettle();
        expect(find.text('Missed'), findsWidgets);

        // 4. Add a custom extra care log -> Edit it -> Delete it for Gauri
        await tester.tap(find.byKey(const Key('daily_care_add_task_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('care_task_title_field')),
          'Evening Calcium Tonic',
        );
        await tester.enterText(
          find.byKey(const Key('care_task_subtitle_field')),
          '50 ml oral calcium syrup',
        );
        await tester.tap(find.byKey(const Key('care_task_save_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Evening Calcium Tonic'), findsOneWidget);

        // Edit the custom task
        final customMenuFinder = find.descendant(
          of: find
              .ancestor(
                of: find.text('Evening Calcium Tonic'),
                matching: find.byType(Row),
              )
              .last,
          matching: find.byIcon(Icons.more_vert_rounded),
        );
        await tester.tap(customMenuFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Edit Log'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('care_task_title_field')),
          'Evening Mineral Tonic',
        );
        await tester.tap(find.byKey(const Key('care_task_save_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Evening Mineral Tonic'), findsOneWidget);

        // Delete the extra task when no longer required
        final editedMenuFinder = find.descendant(
          of: find
              .ancestor(
                of: find.text('Evening Mineral Tonic'),
                matching: find.byType(Row),
              )
              .last,
          matching: find.byIcon(Icons.more_vert_rounded),
        );
        await tester.tap(editedMenuFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete Log'));
        await tester.pumpAndSettle();
        expect(find.text('Evening Mineral Tonic'), findsNothing);

        // 5. Verify Daily / Weekly / Monthly Care Analysis tabs
        await tester.ensureVisible(
          find.byKey(const Key('daily_care_analysis_tabs')),
        );
        await tester.pumpAndSettle();
        final analysisTabs = find.byKey(const Key('daily_care_analysis_tabs'));
        await tester.tap(
          find.descendant(of: analysisTabs, matching: find.text('Weekly')),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('7-Day Adherence:'), findsOneWidget);

        await tester.tap(
          find.descendant(of: analysisTabs, matching: find.text('Monthly')),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Monthly Adherence:'), findsOneWidget);

        // 6. Save Log & Complete Treatment Plan
        await tester.tap(find.byKey(const Key('daily_care_save_log_btn')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const Key('daily_care_complete_plan_btn')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('daily_care_complete_plan_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Completed • 7/7 Days'), findsOneWidget);

        // 7. Return to Daily Care Hub -> Multi-Select all animals -> Update in 1 Click
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('daily_care_multi_select_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('daily_care_select_all_btn')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('daily_care_bulk_update_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Bulk Daily Care Update'), findsOneWidget);

        await tester.tap(find.byKey(const Key('bulk_care_apply_btn')));
        await tester.pumpAndSettle();
        expect(find.textContaining('Daily care updated for'), findsOneWidget);

        // Drain SnackBar & OfflineSyncService timers cleanly
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Adoption quick action displays Adoption Ready animals in Available, Farmer requests in Requests, and approved adoptions in History with bottom nav visible',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('adoption@goshala.org');

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Tap Adoption Quick Action on Home Dashboard -> Bottom Nav stays visible!
        expect(
          find.byKey(const Key('goshala_quick_action_adoption')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const Key('goshala_quick_action_adoption')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Adoption & Rehoming'), findsOneWidget);
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);

        final tabs = find.byKey(const Key('goshala_adoption_tabs'));
        expect(
          find.descendant(of: tabs, matching: find.text('Available')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: tabs, matching: find.text('Requests')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: tabs, matching: find.text('History')),
          findsOneWidget,
        );

        // Seeded Adoption Ready animal ("Kali") is displayed with "View" CTA
        expect(find.text('Kali'), findsOneWidget);
        expect(find.text('View'), findsWidgets);
        expect(
          find.byKey(const Key('adoption_add_for_adoption_btn')),
          findsOneWidget,
        );

        // 2. Setting an animal's status to "Adoption Ready" displays it immediately in Available
        final animalsCtrl = AnimalsController();
        final gauri = animalsCtrl.animals.firstWhere(
          (a) => a.name.toLowerCase() == 'gauri',
        );
        final originalGauriStatus = gauri.status;
        addTearDown(() {
          animalsCtrl.update(gauri.copyWith(status: originalGauriStatus));
        });
        animalsCtrl.update(gauri.copyWith(status: 'Adoption Ready'));
        await tester.pumpAndSettle();
        expect(find.text('Gauri'), findsOneWidget);

        // 3. Farmer submits an adoption request -> appears in Requests tab -> Approve & Adopt
        final submittedReq = await GoshalaAdoptionRepository.instance
            .submitFarmerAdoptionRequest(
              animal: gauri,
              farmerName: 'Kisan Pawar (Verified Farmer)',
              farmerVillage: 'Junnar, Pune',
              farmerPhone: '+91 98111 22334',
              farmDetails: 'Verified Organic Dairy Farm',
              reason: 'Ready to adopt Gauri with clean barn and daily fodder.',
            );
        await tester.pumpAndSettle();

        await tester.tap(
          find.descendant(of: tabs, matching: find.text('Requests')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Kisan Pawar (Verified Farmer)'), findsOneWidget);
        expect(
          find.byKey(Key('adoption_approve_req_${submittedReq.id}')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(Key('adoption_approve_req_${submittedReq.id}')),
        );
        await tester.pumpAndSettle();

        // 4. Switch to Available -> Gauri moved out (status is now Adopted)
        await tester.tap(
          find.descendant(of: tabs, matching: find.text('Available')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Gauri'), findsNothing);

        // 5. Switch to History -> Gauri + seeded Nandi & Tulsi maintained in History
        await tester.tap(
          find.descendant(of: tabs, matching: find.text('History')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Gauri'), findsOneWidget);
        expect(find.textContaining('Farmer: Kisan Pawar'), findsOneWidget);
        expect(find.text('Nandi'), findsOneWidget);
        expect(find.text('Tulsi'), findsOneWidget);

        // Tap Gauri's history card -> verify 30-day welfare check
        await tester.tap(find.text('Gauri'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('adoption_verify_followup_btn')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('adoption_verify_followup_btn')));
        await tester.pumpAndSettle();

        // Drain SnackBar timers cleanly
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Transfer quick action beside Adoption supports Outgoing, Incoming, and History tabs and syncs live herd counts & records across the app',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('transfer@goshala.org');

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final animalsCtrl = AnimalsController();
        final initialHerdCount = animalsCtrl.animals.length;

        // 1. Tap Transfer Quick Action right beside Adoption -> Bottom Nav stays visible!
        expect(
          find.byKey(const Key('goshala_quick_action_transfer')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const Key('goshala_quick_action_transfer')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Transfer'), findsOneWidget);
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);

        final tabs = find.byKey(const Key('goshala_transfer_tabs'));
        expect(
          find.descendant(of: tabs, matching: find.text('Outgoing')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: tabs, matching: find.text('Incoming')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: tabs, matching: find.text('History')),
          findsOneWidget,
        );

        // Ongoing outgoing transfers displayed
        expect(find.text('To: Sanatan Goshala'), findsOneWidget);
        expect(find.text('Animal: 2 (Cow, Calf)'), findsOneWidget);

        // 2. Switch to Incoming -> Accept "From: Krishna Farm" (+1 animal "Radha") -> herd count increments!
        await tester.tap(
          find.descendant(of: tabs, matching: find.text('Incoming')),
        );
        await tester.pumpAndSettle();
        expect(find.text('From: Krishna Farm'), findsOneWidget);
        expect(
          find.byKey(const Key('transfer_accept_btn_TRF-303')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('transfer_accept_btn_TRF-303')));
        await tester.pumpAndSettle();

        expect(animalsCtrl.animals.length, equals(initialHerdCount + 1));
        expect(animalsCtrl.animals.any((a) => a.id == 'GSH-INC-303-A'), isTrue);

        // 3. Switch to Outgoing -> Initiate Transfer for Radha -> Complete Transfer -> herd count decrements!
        await tester.tap(
          find.descendant(of: tabs, matching: find.text('Outgoing')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('transfer_initiate_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('transfer_destination_field')),
          'Gau Seva Ashram',
        );
        // Radha was inserted at index 0 of AnimalsController, so she is auto-selected!
        await tester.ensureVisible(
          find.byKey(const Key('transfer_create_confirm_btn')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('transfer_create_confirm_btn')));
        await tester.pumpAndSettle();

        expect(find.text('To: Gau Seva Ashram'), findsOneWidget);
        final createdRec = GoshalaTransferRepository.instance.outgoingRecords
            .firstWhere((r) => r.partnerName == 'Gau Seva Ashram');

        await tester.tap(
          find.byKey(Key('transfer_complete_btn_${createdRec.id}')),
        );
        await tester.pumpAndSettle();

        expect(animalsCtrl.animals.length, equals(initialHerdCount));
        expect(
          animalsCtrl.animals.any((a) => a.id == 'GSH-INC-303-A'),
          isFalse,
        );

        // 4. Switch to History -> Verify both completed Outgoing & accepted Incoming records exist!
        await tester.tap(
          find.descendant(of: tabs, matching: find.text('History')),
        );
        await tester.pumpAndSettle();
        expect(find.text('To: Gau Seva Ashram'), findsOneWidget);
        expect(find.text('From: Krishna Farm'), findsOneWidget);
        expect(find.text('To: Rescue Center'), findsOneWidget);

        // Tap history record -> opens Transfer Certificate & Animal Records detail sheet
        await tester.tap(find.text('To: Gau Seva Ashram'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Transferred Animal Records'),
          findsOneWidget,
        );
        expect(find.text('Radha'), findsWidgets);
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        // 5. Return to Home -> verify New Intake KPI updated (+1 from Krishna Farm -> 13)
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(find.text('13'), findsOneWidget);

        // Drain SnackBar timers cleanly
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Shelter Capacity shows Food & Medicine percentage bars with dynamic Green (>60%), Yellow (30-60%), Red (<30%) colors, plus Restock Food (Manure Market) and Order Medicines',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('inventory@goshala.org');

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.byKey(const Key('goshala_order_medicines_btn')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        Color barColorOf(Key key) {
          final bar = tester.widget<LinearProgressIndicator>(find.byKey(key));
          return (bar.valueColor as AlwaysStoppedAnimation<Color>).value;
        }

        // 1. Default values: Shelter Capacity meter + Food 72% (>60% Green) + Medicine 45% (30-60% Yellow)
        expect(
          find.byKey(const Key('goshala_shelter_space_section')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('goshala_shelter_space_bar')),
          findsOneWidget,
        );
        expect(find.textContaining('Food Capacity'), findsOneWidget);
        expect(find.text('72%'), findsOneWidget);
        expect(
          barColorOf(const Key('goshala_food_stock_bar')),
          equals(GoshalaInventoryRepository.greenBarColor),
        );
        expect(find.textContaining('Medicine Stock'), findsOneWidget);
        expect(find.text('45%'), findsOneWidget);
        expect(
          barColorOf(const Key('goshala_medicine_stock_bar')),
          equals(GoshalaInventoryRepository.yellowBarColor),
        );

        // 2. Update Food to 45% (Yellow) and Medicine to 80% (Green) via Update sheet
        await tester.tap(find.byKey(const Key('goshala_update_stock_btn')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('stock_food_avail_field')),
          '900',
        );
        await tester.enterText(
          find.byKey(const Key('stock_med_avail_field')),
          '160',
        );
        await tester.tap(find.byKey(const Key('stock_save_btn')));
        await tester.pumpAndSettle();

        expect(
          barColorOf(const Key('goshala_food_stock_bar')),
          equals(GoshalaInventoryRepository.yellowBarColor),
        );
        expect(
          barColorOf(const Key('goshala_medicine_stock_bar')),
          equals(GoshalaInventoryRepository.greenBarColor),
        );

        // 3. Drop both below 30% -> both bars turn Red!
        await GoshalaInventoryRepository.instance.updateFoodStock(
          availableKg: 400,
          capacityKg: 2000,
        );
        await GoshalaInventoryRepository.instance.updateMedicineStock(
          availableUnits: 40,
          capacityUnits: 200,
        );
        await tester.pumpAndSettle();

        expect(
          barColorOf(const Key('goshala_food_stock_bar')),
          equals(GoshalaInventoryRepository.redBarColor),
        );
        expect(
          barColorOf(const Key('goshala_medicine_stock_bar')),
          equals(GoshalaInventoryRepository.redBarColor),
        );

        // 4. Tap "Restock Food" -> Exclusive Animal Food Store (ONLY food items!) + Flipkart Cart & 3-Step Checkout!
        await tester.ensureVisible(
          find.byKey(const Key('goshala_restock_food_btn')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('goshala_restock_food_btn')));
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
        expect(find.text('Animal Food Store'), findsOneWidget);
        expect(
          find.text('Fresh Green Maize & Super Napier Fodder'),
          findsOneWidget,
        );
        expect(find.textContaining('Oxytetracycline'), findsNothing);

        // Add Food item to cart -> open Cart -> Place Order -> Address -> Summary -> Payment -> Confirm!
        await tester.tap(find.byKey(const Key('store_add_to_cart_FOOD-001')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('store_view_cart_bar_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Price Details'), findsOneWidget);
        await tester.tap(find.byKey(const Key('cart_place_order_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('checkout_step1_continue_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('checkout_step2_continue_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('checkout_confirm_order_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Order Placed Successfully!'), findsOneWidget);
        expect(
          GoshalaInventoryRepository.instance.foodAvailableKg,
          equals(500),
        );

        // Return to Home
        await tester.tap(find.byKey(const Key('order_success_done_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // 5. Tap "Order Medicines" -> Exclusive Veterinary Medicines Store (ONLY animal medicines!) + Buy Now!
        await tester.ensureVisible(
          find.byKey(const Key('goshala_order_medicines_btn')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('goshala_order_medicines_btn')));
        await tester.pumpAndSettle();
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
        expect(find.text('Veterinary Medicines'), findsOneWidget);
        expect(
          find.textContaining('Oxytetracycline LA Vet Injection'),
          findsOneWidget,
        );
        expect(
          find.text('Fresh Green Maize & Super Napier Fodder'),
          findsNothing,
        );

        await tester.tap(find.byKey(const Key('store_buy_now_MED-001')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('checkout_step1_continue_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('checkout_step2_continue_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('checkout_confirm_order_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Order Placed Successfully!'), findsOneWidget);
        expect(
          GoshalaInventoryRepository.instance.medicineAvailableUnits,
          equals(60),
        );

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Goshala Notifications fire outside-app OS dispatch and inside-app Notifications Center for Adoption, Transfer, Daily Log Reminder, Shelter Request, Supply Shortage, and Order Delivery',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('alerts@goshala.org');

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final notifSvc = GoshalaNotificationService.instance;
        final initialNativeDispatches =
            notifSvc.nativeNotificationDispatchCount;

        // 1. Adoption request -> triggers outside-app OS + inside-app notification
        final sampleAnimal = AnimalsController().animals.first;
        await GoshalaAdoptionRepository.instance.submitFarmerAdoptionRequest(
          animal: sampleAnimal,
          farmerName: 'Sandeep More',
          farmerVillage: 'Khed, Pune',
          farmerPhone: '+91 98220 55443',
          farmDetails: 'Verified Dairy Barn',
          reason: 'Ready for adoption',
        );

        // 2. Incoming Transfer request -> triggers outside-app OS + inside-app notification
        await GoshalaTransferRepository.instance.receiveIncomingTransferRequest(
          sourcePartnerName: 'Kamadhenu Ashram',
          sourceLocation: 'Saswad, Pune',
          sourcePhone: '+91 97650 11223',
          animals: const [
            GoshalaTransferAnimalEntry(
              id: 'TRF-NOTIF-1',
              name: 'Sundari',
              species: 'Cow',
              breed: 'Gir Cow',
              age: '3 years',
            ),
          ],
        );

        // 3. Daily Care Log update time reminder -> fires at configured 8:00 AM
        final firedDaily = await notifSvc.checkDailyLogReminderNow(
          now: DateTime(2026, 12, 14, 8, 5),
        );
        expect(firedDaily, isTrue);

        // 4. Shelter Animal Request -> triggers outside-app OS + inside-app notification
        await notifSvc.notifyShelterAnimalRequest(
          animalTitle: 'Rescued Bull Calf',
          fromName: 'Village Volunteer',
          location: 'Chakan • 5 km',
        );

        // 5. Food & Medicine Supply Shortage (<30%) -> triggers both shortage notifications
        await GoshalaInventoryRepository.instance.updateFoodStock(
          availableKg: 350,
          capacityKg: 2000,
        );
        await GoshalaInventoryRepository.instance.updateMedicineStock(
          availableUnits: 30,
          capacityUnits: 200,
        );

        // 6. Food Order Delivery -> triggers delivery notification (verified separately from supply-request API)
        await notifSvc.notifyOrderDelivered(
          isFood: true,
          orderId: 'test-delivery-1',
          restockedAmount: 100,
          restockUnit: 'kg',
        );

        await tester.pumpAndSettle();

        // Confirm all 7 live events dispatched outside-app OS notifications
        expect(
          notifSvc.nativeNotificationDispatchCount,
          equals(initialNativeDispatches + 7),
        );

        // Confirm Home bell shows live unread badge
        expect(
          find.byKey(const Key('goshala_home_notif_badge')),
          findsOneWidget,
        );

        // Open Notifications Center from Home bell (bottom nav remains visible!)
        await tester.tap(find.byKey(const Key('goshala_home_notif_bell')));
        await tester.pumpAndSettle();

        expect(find.text('Notifications'), findsOneWidget);
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
        // Daily Log Reminder setting has moved to Settings -> Notifications & Field Alerts
        expect(
          find.byKey(const Key('goshala_daily_reminder_card')),
          findsNothing,
        );

        // Verify Delivery & Shortage alerts appear in Stock & Orders tab
        final filters = find.byKey(const Key('goshala_notif_filters'));
        await tester.tap(
          find.descendant(of: filters, matching: find.text('Stock & Orders')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Animal Food Order Delivered!'), findsOneWidget);
        expect(
          find.textContaining('Low Medicine Stock Shortage Alert'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Low Food Supply Shortage Alert'),
          findsOneWidget,
        );

        // Verify Care tab shows Daily Care Log Reminder
        await tester.tap(
          find.descendant(of: filters, matching: find.text('Care')),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Daily Care Log Reminder'), findsWidgets);

        // Verify Requests tab shows Adoption, Transfer, and Shelter Animal Request alerts
        await tester.tap(
          find.descendant(of: filters, matching: find.text('Requests')),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('New Shelter Animal Request'), findsWidgets);
        expect(
          find.textContaining('Incoming Transfer Request — Kamadhenu Ashram'),
          findsOneWidget,
        );
        expect(find.textContaining('New Adoption Request —'), findsWidgets);

        // Mark all read -> unread badge disappears on Home
        await tester.tap(find.byKey(const Key('goshala_notif_mark_all_read')));
        await tester.pumpAndSettle();
        expect(notifSvc.unreadCount, equals(0));

        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('goshala_home_notif_badge')), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Nutrition Guidance allows switching animals, adapts milk yield to animal data, and analyzes daily rations dynamically',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('nutrition@goshala.org');

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Navigate to Care tab -> open Nutrition & Fodder
        final navFinder = find.byType(GoshalaBottomNavBar);
        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Care')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Nutrition & Fodder'));
        await tester.pumpAndSettle();

        expect(find.text('Nutrition Guidance'), findsOneWidget);
        expect(find.byType(GoshalaBottomNavBar), findsOneWidget);
        expect(
          find.byKey(const Key('nutrition_change_animal_btn')),
          findsOneWidget,
        );

        // Initial animal shows its calculated daily rations immediately
        final initialAnimal = AnimalsController().animals.first;
        expect(find.text(initialAnimal.name), findsWidgets);
        expect(find.text('Green Fodder'), findsOneWidget);
        expect(find.text('Dry Roughage'), findsOneWidget);

        // Scroll to verify Animal Nutrition Analysis card (DMI, CP, TDN, Cost)
        await tester.scrollUntilVisible(
          find.byKey(const Key('nutrition_analysis_card')),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Dry Matter'), findsOneWidget);
        expect(find.text('Protein (CP)'), findsOneWidget);
        expect(find.text('Energy (TDN)'), findsOneWidget);

        // Scroll back to top and tap Change -> switch to Shyam (Male Murrah Buffalo, non-milking)
        await tester.scrollUntilVisible(
          find.byKey(const Key('nutrition_change_animal_btn')),
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('nutrition_change_animal_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Select Animal for Diet Plan'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byKey(const Key('nutrition_pick_animal_PA-BUF-000089')),
          150,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('nutrition_pick_animal_PA-BUF-000089')),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Diet Plan for Shyam (Murrah Buffalo)'),
          findsOneWidget,
        );
        expect(find.text('0.0 Liters / Day (Non-Milking)'), findsOneWidget);
        expect(
          find.byKey(const Key('nutrition_milk_yield_slider')),
          findsNothing,
        );

        // Tap Change -> switch to Laxmi (Female Sahiwal Cross, 8.5 L/day)
        await tester.tap(find.byKey(const Key('nutrition_change_animal_btn')));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const Key('nutrition_pick_animal_PA-COW-000210')),
          150,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('nutrition_pick_animal_PA-COW-000210')),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Diet Plan for Laxmi (Sahiwal Cross)'),
          findsOneWidget,
        );
        expect(find.text('8.5 Liters / Day'), findsOneWidget);
        expect(
          find.byKey(const Key('nutrition_milk_yield_slider')),
          findsOneWidget,
        );

        // Scroll to verify calculated rations tile and drag slider to recalculate rations
        await tester.scrollUntilVisible(
          find.byKey(const Key('nutrition_tile_concentrate')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        final concBefore = tester
            .widget<Text>(
              find.descendant(
                of: find.byKey(const Key('nutrition_tile_concentrate')),
                matching: find.textContaining('kg'),
              ),
            )
            .data;

        await tester.scrollUntilVisible(
          find.byKey(const Key('nutrition_milk_yield_slider')),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        await tester.drag(
          find.byKey(const Key('nutrition_milk_yield_slider')),
          const Offset(150, 0),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('nutrition_save_yield_btn')),
          findsOneWidget,
        );

        await tester.scrollUntilVisible(
          find.byKey(const Key('nutrition_tile_concentrate')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        final concAfter = tester
            .widget<Text>(
              find.descendant(
                of: find.byKey(const Key('nutrition_tile_concentrate')),
                matching: find.textContaining('kg'),
              ),
            )
            .data;
        expect(concAfter, isNot(equals(concBefore)));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Animal Care updates Active Treatments (Vet Doctor order) & Daily Shelter Care Checklist daily, supports add/remove, and color-codes completed vs pending tasks',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final appState = AppState();
        await appState.setRole(UserRole.goshala);
        await appState.loginWithEmail('care@goshala.org');

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              state: appState,
              authService: FirebaseAuthService(ready: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final navFinder = find.byType(GoshalaBottomNavBar);
        await tester.tap(
          find.descendant(of: navFinder, matching: find.text('Care')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(GoshalaCareScreen), findsOneWidget);
        expect(find.byIcon(Icons.local_pharmacy_outlined), findsNothing);
        expect(find.text('2 / 4 completed'), findsOneWidget);

        // Scroll to Active Treatments -> arranged per Veterinary Doctor order
        await tester.scrollUntilVisible(
          find.text('Vet Doctor Order'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Vet Doctor Order'), findsOneWidget);
        expect(find.textContaining('Prescribed by '), findsWidgets);

        // Log dose on first doctor-ordered treatment -> switches from Due Today (amber) to Dose Logged (green)
        final treatments = GoshalaShelterCareRepository.instance
            .getDoctorArrangedTreatments(DateTime.now());
        expect(treatments, isNotEmpty);
        final firstTx = treatments.first;
        final txCardKey = Key('active_treatment_card_${firstTx.id}');
        await tester.scrollUntilVisible(
          find.byKey(txCardKey),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        final pendingTxColor =
            (tester.widget<Container>(find.byKey(txCardKey)).decoration
                    as BoxDecoration)
                .color;
        expect(pendingTxColor, equals(const Color(0xFFFFFBEB)));

        await tester.tap(
          find.byKey(Key('active_treatment_toggle_${firstTx.id}')),
        );
        await tester.pumpAndSettle();

        final completedTxColor =
            (tester.widget<Container>(find.byKey(txCardKey)).decoration
                    as BoxDecoration)
                .color;
        expect(completedTxColor, equals(const Color(0xFFECFDF5)));
        expect(completedTxColor, isNot(equals(pendingTxColor)));

        // Verify Daily Shelter Care Checklist completed (green) vs pending (amber) colors
        await tester.scrollUntilVisible(
          find.byKey(const Key('shelter_checklist_tile_quarantine_check')),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        final completedTileColor =
            (tester
                        .widget<Container>(
                          find.byKey(
                            const Key('shelter_checklist_tile_fodder_am'),
                          ),
                        )
                        .decoration
                    as BoxDecoration)
                .color;
        final pendingTileColor =
            (tester
                        .widget<Container>(
                          find.byKey(
                            const Key(
                              'shelter_checklist_tile_quarantine_check',
                            ),
                          ),
                        )
                        .decoration
                    as BoxDecoration)
                .color;
        expect(completedTileColor, equals(const Color(0xFFECFDF5)));
        expect(pendingTileColor, equals(const Color(0xFFFFFBEB)));
        expect(completedTileColor, isNot(equals(pendingTileColor)));

        // Add a new task to Daily Shelter Care Checklist
        await tester.scrollUntilVisible(
          find.byKey(const Key('shelter_checklist_add_btn')),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('shelter_checklist_add_btn')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('add_checklist_title_field')),
          'Evening Water Trough Scrub',
        );
        await tester.enterText(
          find.byKey(const Key('add_checklist_subtitle_field')),
          '6:00 PM • All Sheds',
        );
        await tester.tap(find.byKey(const Key('confirm_add_checklist_btn')));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Evening Water Trough Scrub'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Evening Water Trough Scrub'), findsOneWidget);

        // Remove an item from Daily Shelter Care Checklist
        await tester.scrollUntilVisible(
          find.byKey(const Key('shelter_checklist_remove_mineral_mix')),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('shelter_checklist_remove_mineral_mix')),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Evening Mineral Mixture & Concentrate'),
          findsNothing,
        );

        // Switch to Next Day (Tomorrow) -> checklist & active treatments reset and never say "Today" / "Due Today"
        await tester.scrollUntilVisible(
          find.byKey(const Key('care_next_day_btn')),
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('care_next_day_btn')));
        await tester.pumpAndSettle();
        expect(find.textContaining('Tomorrow,'), findsOneWidget);
        expect(find.text('Today'), findsNothing);
        expect(find.text('Due Today'), findsNothing);
        expect(find.text('Due Tomorrow'), findsWidgets);

        await tester.scrollUntilVisible(
          find.text('0 / 4 completed'),
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('0 / 4 completed'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
