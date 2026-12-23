import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fire_calculator/screens/about_us_screen.dart';
import 'package:fire_calculator/services/feedback_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('FeedbackService Validation & Persistence Tests', () {
    test('Validates name, email, and strict 2000-character limit', () {
      expect(FeedbackService.validateName(''), isNotNull);
      expect(FeedbackService.validateName('A'), isNotNull);
      expect(FeedbackService.validateName('Ananya'), isNull);

      expect(FeedbackService.validateEmail(''), isNotNull);
      expect(FeedbackService.validateEmail('not-an-email'), isNotNull);
      expect(FeedbackService.validateEmail('ananya@aananya.in'), isNull);

      expect(FeedbackService.validateMessage(''), isNotNull);
      expect(FeedbackService.validateMessage('a' * 2000), isNull);
      expect(FeedbackService.validateMessage('a' * 2001), isNotNull);
    });

    test('Submits valid feedback and persists locally', () async {
      SharedPreferences.setMockInitialValues({});
      final service = FeedbackService();

      final tooLong = await service.submitFeedback(
        name: 'Ananya',
        email: 'ananya@aananya.in',
        message: 'x' * 2001,
      );
      expect(tooLong.success, isFalse);

      final ok = await service.submitFeedback(
        name: 'Ananya Virmalwar',
        email: 'ananya@aananya.in',
        message: 'Love the updated One-Pager Roadmap and SIP adjustments!',
      );
      expect(ok.success, isTrue);
      expect(ok.entry?.name, 'Ananya Virmalwar');
      expect(ok.entry?.email, 'ananya@aananya.in');

      final saved = await service.loadLocalSubmissions();
      expect(saved.length, 1);
      expect(saved.first.message, contains('One-Pager Roadmap'));
    });
  });

  group('AboutUsScreen Responsive & Feedback Form Widget Tests', () {
    testWidgets(
      'Desktop (1280x900) enforces 2000-char limit and submits feedback cleanly',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        await tester.pumpWidget(
          const MaterialApp(home: AboutUsScreen()),
        );
        await tester.pumpAndSettle();

        expect(find.text('ABOUT AANANYA.IN'), findsOneWidget);
        expect(find.text('SHARE FEEDBACK'), findsOneWidget);
        expect(find.text('0 / 2000 chars'), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('feedback_name_field')),
          'Rahul Sharma',
        );
        await tester.enterText(
          find.byKey(const ValueKey('feedback_email_field')),
          'rahul@example.com',
        );
        // Attempt entering 2050 characters -> clamped to 2000 by inputFormatter + maxLength
        await tester.enterText(
          find.byKey(const ValueKey('feedback_message_field')),
          'A' * 2050,
        );
        await tester.pumpAndSettle();

        expect(find.text('2000 / 2000 chars'), findsOneWidget);

        final submitBtn = find.byKey(const ValueKey('feedback_submit_button'));
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('feedback_success_banner')),
          findsOneWidget,
        );
        expect(find.text('Thank you, Rahul Sharma!'), findsOneWidget);
        expect(find.text('0 / 2000 chars'), findsOneWidget);
      },
    );

    testWidgets(
      'Mobile (390x844) renders AboutUsScreen cleanly without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        await tester.pumpWidget(
          const MaterialApp(home: AboutUsScreen()),
        );
        await tester.pumpAndSettle();

        expect(find.text('ABOUT AANANYA.IN'), findsOneWidget);
        expect(find.text('SHARE FEEDBACK'), findsOneWidget);
        expect(find.byKey(const ValueKey('feedback_submit_button')), findsOneWidget);
      },
    );
  });
}
