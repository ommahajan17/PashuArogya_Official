import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/Model/app/brand.dart';
import 'package:pashuarogya_mobile_app/Model/vet/vet_chat_models.dart';
import 'package:pashuarogya_mobile_app/Model/vet/vet_doctor_model.dart';
import 'package:pashuarogya_mobile_app/View/vet/find_vet_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_chat_screen.dart';
import 'package:pashuarogya_mobile_app/View/vet/vet_profile_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    VetChatService.instance.cancelTimers();
  });

  group('Veterinary Doctor & Clinic Models Tests', () {
    test('VetDoctorRegistry contains Dr. Priya Sharma with rich clinic and review data', () {
      final registry = VetDoctorRegistry.instance;
      expect(registry.doctors, isNotEmpty);

      final priya = registry.getDoctorById('VET-1029');
      expect(priya, isNotNull);
      expect(priya!.name, 'Dr. Priya Sharma');
      expect(priya.qualification, 'B.V.Sc & A.H');
      expect(priya.clinic.name, contains('Pashu Sanjeevani'));
      expect(priya.clinic.address, contains('APMC Kisan Market Road'));
      expect(priya.clinic.facilities, isNotEmpty);
      expect(priya.reviews, isNotEmpty);
      expect(priya.ratingDistribution[5], greaterThan(0));
    });

    test('Submitting a new review updates doctor review list and rating distribution', () {
      final registry = VetDoctorRegistry.instance;
      final doctor = registry.getDoctorById('VET-1029')!;
      final initialCount = doctor.reviewCount;

      registry.submitReview(
        doctorId: 'VET-1029',
        farmerName: 'Balwant Shinde',
        farmerLocation: 'Khed Rural',
        rating: 5.0,
        animalType: 'HF Cow',
        treatment: 'Post-calving Care',
        comment: 'Doctor arrived quickly and treated my cow with utmost care.',
      );

      expect(doctor.reviewCount, initialCount + 1);
      expect(doctor.reviews.first.farmerName, 'Balwant Shinde');
      expect(doctor.reviews.first.comment, contains('Doctor arrived quickly'));
    });
  });

  group('VetChatService Models & Logic Tests', () {
    test('VetChatService loads initial conversation with text, image, video and document', () {
      final chatService = VetChatService.instance;
      final messages = chatService.getMessages('VET-1029');

      expect(messages, isNotEmpty);
      expect(messages.any((m) => m.type == ChatMessageType.text), isTrue);
      expect(messages.any((m) => m.type == ChatMessageType.image), isTrue);
      expect(messages.any((m) => m.type == ChatMessageType.video), isTrue);
      expect(messages.any((m) => m.type == ChatMessageType.document), isTrue);
    });

    test('Sending text message appends to chat list', () {
      final chatService = VetChatService.instance;
      final initialLength = chatService.getMessages('VET-1029').length;

      chatService.sendMessage(
        doctorId: 'VET-1029',
        message: ChatMessage(
          id: 'TEST-${DateTime.now().millisecondsSinceEpoch}',
          senderId: 'farmer',
          timestamp: DateTime.now(),
          type: ChatMessageType.text,
          text: 'How much mineral mixture should I feed daily?',
          status: MessageStatus.sent,
        ),
        triggerReply: false,
      );

      final newMessages = chatService.getMessages('VET-1029');
      expect(newMessages.length, greaterThanOrEqualTo(initialLength + 1));
      expect(newMessages.any((m) => m.text == 'How much mineral mixture should I feed daily?'), isTrue);
    });
  });

  group('VetProfileScreen UI & Features Tests', () {
    testWidgets('Renders Doctor Profile with Clinic on Map and Reviews Section', (tester) async {
      final doctor = VetDoctorRegistry.instance.getDoctorById('VET-1029')!;

      await tester.pumpWidget(
        MaterialApp(
          home: VetProfileScreen(vet: doctor),
        ),
      );
      await tester.pumpAndSettle();

      // Header Info
      expect(find.text('Dr. Priya Sharma'), findsWidgets);
      expect(find.text('Consultation Fee'), findsOneWidget);
      expect(find.text('₹300'), findsOneWidget);

      // Scroll to Clinic on Map section
      await tester.scrollUntilVisible(find.text('Clinic & Hospital Address on Map'), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text('Clinic & Hospital Address on Map'), findsOneWidget);
      expect(find.textContaining('Pashu Sanjeevani Veterinary Polyclinic'), findsWidgets);
      expect(find.textContaining('APMC Kisan Market Road'), findsOneWidget);
      expect(find.text('Get Directions'), findsOneWidget);

      // Scroll further to Reviews Section
      await tester.scrollUntilVisible(find.text('Doctor Reviews & Ratings'), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text('Doctor Reviews & Ratings'), findsOneWidget);
      expect(find.text('Write Review'), findsOneWidget);
      expect(find.textContaining('Verified Farmer'), findsWidgets);
    });

    testWidgets('Clicking Chat button on VetProfileScreen opens WhatsApp-style VetChatScreen', (tester) async {
      final doctor = VetDoctorRegistry.instance.getDoctorById('VET-1029')!;

      await tester.pumpWidget(
        MaterialApp(
          home: VetProfileScreen(vet: doctor),
        ),
      );
      await tester.pumpAndSettle();

      final chatButton = find.text('Chat');
      expect(chatButton, findsOneWidget);

      await tester.tap(chatButton);
      await tester.pumpAndSettle();

      // Now VetChatScreen must be opened!
      expect(find.byType(VetChatScreen), findsOneWidget);
      expect(find.text('Type a message...'), findsOneWidget);
      expect(find.byIcon(Icons.attach_file_rounded), findsOneWidget);
      expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
    });

    testWidgets('Tapping Get Directions opens turn-by-turn route modal', (tester) async {
      final doctor = VetDoctorRegistry.instance.getDoctorById('VET-1029')!;

      await tester.pumpWidget(
        MaterialApp(
          home: VetProfileScreen(vet: doctor),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Get Directions'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(ListView), const Offset(0, -100));
      await tester.pumpAndSettle();

      final directionsBtn = find.text('Get Directions');
      expect(directionsBtn, findsOneWidget);
      await tester.tap(directionsBtn);
      await tester.pumpAndSettle();

      expect(find.text('Route to Veterinary Hospital'), findsOneWidget);
      expect(find.text('Open in Google Maps'), findsOneWidget);
    });

    testWidgets('Tapping Write Review opens modal and submits feedback', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final doctor = VetDoctorRegistry.instance.getDoctorById('VET-1029')!;

      await tester.pumpWidget(
        MaterialApp(
          home: VetProfileScreen(vet: doctor),
        ),
      );
      await tester.pumpAndSettle();

      final writeReviewBtn = find.text('Write Review');
      expect(writeReviewBtn, findsOneWidget);
      await tester.tap(writeReviewBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining('Rate & Review'), findsOneWidget);
      expect(find.text('Submit Review'), findsOneWidget);

      final commentField = find.widgetWithText(TextField, 'Your Review...');
      await tester.enterText(commentField, 'Superb doctor! Cured my buffalo within 2 days.');
      await tester.pump();

      await tester.tap(find.text('Submit Review'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Cured my buffalo within 2 days'), findsOneWidget);
    });
  });

  group('VetChatScreen WhatsApp-style Chat Tests', () {
    testWidgets('Renders WhatsApp chat with media bubbles and bottom attachment options', (tester) async {
      final doctor = VetDoctorRegistry.instance.getDoctorById('VET-1029')!;

      await tester.pumpWidget(
        MaterialApp(
          home: VetChatScreen(doctor: doctor),
        ),
      );
      await tester.pumpAndSettle();

      // App bar
      expect(find.text('Dr. Priya Sharma'), findsOneWidget);
      expect(find.byIcon(Icons.phone_rounded), findsOneWidget);
      expect(find.byIcon(Icons.videocam_rounded), findsOneWidget);

      // Pre-seeded chat messages
      expect(find.textContaining('Namaste Ramesh ji!'), findsOneWidget);
      expect(find.textContaining('Cow_Right_Hoof_Swelling.jpg'), findsOneWidget);

      // Attachment button opens WhatsApp 6-button sheet
      final attachBtn = find.byIcon(Icons.attach_file_rounded);
      await tester.tap(attachBtn);
      await tester.pumpAndSettle();

      expect(find.text('Share with Doctor'), findsOneWidget);
      expect(find.text('Document'), findsOneWidget);
      expect(find.text('Video'), findsOneWidget);
      expect(find.text('Gallery'), findsOneWidget);
      expect(find.text('Camera'), findsOneWidget);
      expect(find.text('Location'), findsOneWidget);
      expect(find.text('Animal Card'), findsOneWidget);
    });

    testWidgets('Typing text switches Mic icon to Send button and posts message', (tester) async {
      final doctor = VetDoctorRegistry.instance.getDoctorById('VET-1029')!;

      await tester.pumpWidget(
        MaterialApp(
          home: VetChatScreen(doctor: doctor),
        ),
      );
      await tester.pumpAndSettle();

      // Initially mic is shown
      expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
      expect(find.byIcon(Icons.send_rounded), findsNothing);

      // Type a message
      final inputField = find.byType(TextField);
      await tester.enterText(inputField, 'Is there any side effect of this injection?');
      await tester.pump();

      // Now send button appears
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);

      // Tap send button
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Is there any side effect of this injection?'), findsOneWidget);

      // Advance doctor reply timer to finish gracefully
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('Tapping Document opens document selection modal', (tester) async {
      final doctor = VetDoctorRegistry.instance.getDoctorById('VET-1029')!;

      await tester.pumpWidget(
        MaterialApp(
          home: VetChatScreen(doctor: doctor),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.attach_file_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Document'));
      await tester.pumpAndSettle();

      expect(find.text('Select Document to Send'), findsOneWidget);
      expect(find.textContaining('Blood_Serum_Biochemistry_Report'), findsOneWidget);
    });

    testWidgets('Tapping Video opens video selection modal', (tester) async {
      final doctor = VetDoctorRegistry.instance.getDoctorById('VET-1029')!;

      await tester.pumpWidget(
        MaterialApp(
          home: VetChatScreen(doctor: doctor),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.attach_file_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Video'));
      await tester.pumpAndSettle();

      expect(find.text('Select Video Clip to Send'), findsOneWidget);
      expect(find.textContaining('Cow_Lameness_Right_Limb_Gait.mp4'), findsOneWidget);
    });
  });

  group('FindVetScreen Quick Chat & Profile Tests', () {
    testWidgets('FindVetScreen displays doctors with Chat and View Profile buttons', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FindVetScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Find Veterinarian'), findsOneWidget);
      expect(find.text('Dr. Priya Sharma'), findsOneWidget);
      expect(find.text('Chat'), findsWidgets);
      expect(find.text('View Profile'), findsWidgets);

      // Tap Chat button
      await tester.tap(find.text('Chat').first);
      await tester.pumpAndSettle();

      expect(find.byType(VetChatScreen), findsOneWidget);
    });
  });

  group('Compact Screen Responsiveness (Zero Overflow Tests)', () {
    testWidgets('VetProfileScreen has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final doctor = VetDoctorRegistry.instance.getDoctorById('VET-1029')!;
      await tester.pumpWidget(
        MaterialApp(
          home: VetProfileScreen(vet: doctor),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('VetChatScreen has zero overflow on 320x568 compact viewport', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final doctor = VetDoctorRegistry.instance.getDoctorById('VET-1029')!;
      await tester.pumpWidget(
        MaterialApp(
          home: VetChatScreen(doctor: doctor),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('VetChatScreen renders cleanly in Dark Mode with dark surfaces and bubbles', (tester) async {
      final doctor = VetDoctorRegistry.instance.getDoctorById('VET-1029')!;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: VetChatScreen(doctor: doctor),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Scaffold and AppBar use dark theme colors instead of light cream/forest
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, Brand.darkBg);

      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.backgroundColor, Brand.darkSurface);

      // Verify messages and input bar render cleanly in dark mode
      expect(find.text('Dr. Priya Sharma'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      // Open attachment sheet and verify it renders without errors in dark mode
      await tester.tap(find.byIcon(Icons.attach_file_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Share with Doctor'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
