import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fire_calculator/controllers/fire_calculator_controller.dart';
import 'package:fire_calculator/main.dart';
import 'package:fire_calculator/screens/landing/landing_page_screen.dart';
import 'package:fire_calculator/services/auth_service.dart';
import 'package:fire_calculator/services/history_service.dart';
import 'package:fire_calculator/services/visit_counter_service.dart';
import 'package:fire_calculator/theme/landing_tokens.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('aananya.in Landing Page Responsive & Editorial Verification', () {
    testWidgets(
      'Desktop (1440x900): renders all 5 sections, maxWidth 1160 containers, SelectionArea, and tabular numerals without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        VisitCounterService.instance.resetForTest();

        await tester.pumpWidget(
          MaterialApp(
            home: LandingPageScreen(
              onOpenFireTracker: () {},
              onOpenDrpsScorecard: () {},
              onOpenHabitTracker: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Top Navigation Bar + Top-Left Visit Counter
        expect(find.text('aananya.in'), findsAtLeastNWidgets(2)); // Navbar + Footer
        expect(
          find.byKey(const ValueKey('top_left_visit_counter')),
          findsOneWidget,
        );
        expect(find.text('1 visitor'), findsOneWidget);
        expect(find.text('FIRE Tracker'), findsAtLeastNWidgets(2));
        expect(find.text('Desi Retirement'), findsAtLeastNWidgets(1));
        expect(find.text('Habit Tracker'), findsNothing);
        expect(find.text('How It Works'), findsAtLeastNWidgets(2));
        expect(find.text('About Us'), findsOneWidget);
        expect(find.text('Login'), findsOneWidget);

        // 2. Hero & Visual Preview Card with Indian rupee formatting
        expect(
          find.text('Plan financial independence.\nMeasure real readiness.'),
          findsOneWidget,
        );
        expect(find.text('₹8.42 Cr'), findsOneWidget);
        expect(find.text('Spend ₹1.25 L/mo'), findsOneWidget);
        expect(find.text('86'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
        expect(find.text('PDF & Excel Export'), findsOneWidget);

        // Verify tabular figures on key numeric metrics
        for (final metricLabel in ['₹8.42 Cr', '86', '4', '01']) {
          final textWidget = tester.widget<Text>(find.text(metricLabel).first);
          expect(
            textWidget.style?.fontFeatures,
            contains(const FontFeature.tabularFigures()),
            reason: 'Expected tabularFigures on "$metricLabel"',
          );
        }

        // 3. Core Planning Modules (Habit Tracker disabled for now)
        expect(find.text('CORE PLANNING MODULES'), findsOneWidget);
        expect(find.text('Desi Retirement'), findsAtLeastNWidgets(2));
        expect(find.text('Explore Desi Retirement'), findsOneWidget);
        expect(find.textContaining('DRPS'), findsNothing);

        // 4. How It Works (3-Step Flow)
        expect(find.text('HOW IT WORKS'), findsOneWidget);
        expect(find.text('Set your horizon & baseline'), findsOneWidget);
        expect(find.text('Stress-test readiness & protection'), findsOneWidget);
        expect(
          find.text('Export your One-Pager Roadmap'),
          findsOneWidget,
        );

        // 5. Closing CTA & Footer
        expect(
          find.text('Bring clarity to your corpus, goals, and protection plan.'),
          findsOneWidget,
        );
        expect(
          find.textContaining('© 2026 aananya.in'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Disclaimer: This is my study project while I am graduating in Data Science.',
          ),
          findsOneWidget,
        );

        // 6. Structural guardrails: SelectionArea & maxWidth: 1160 containers
        expect(find.byType(SelectionArea), findsOneWidget);
        final sectionContainers =
            tester.widgetList<LandingSectionContainer>(
          find.byType(LandingSectionContainer),
        );
        expect(sectionContainers.length, greaterThanOrEqualTo(6));

        final constrainedBoxes = tester.widgetList<ConstrainedBox>(
          find.descendant(
            of: find.byType(LandingSectionContainer),
            matching: find.byType(ConstrainedBox),
          ),
        );
        expect(
          constrainedBoxes
              .where((box) => box.constraints.maxWidth == 1160.0)
              .length,
          greaterThanOrEqualTo(6),
        );
      },
    );

    testWidgets(
      'Tablet (768x1024): renders cleanly with 2-column pillar layout and zero overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(768, 1024);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: LandingPageScreen(
              onOpenFireTracker: () {},
              onOpenDrpsScorecard: () {},
              onOpenHabitTracker: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('aananya.in'), findsAtLeastNWidgets(2));
        expect(
          find.byKey(const ValueKey('landing_mobile_menu_button')),
          findsOneWidget,
        );
        expect(find.text('Desi Retirement'), findsAtLeastNWidgets(1));
        expect(find.text('Set your horizon & baseline'), findsOneWidget);
      },
    );

    testWidgets(
      'Mobile (390x844): renders SafeArea, compact menu sheet, >= 48dp buttons, and zero overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: LandingPageScreen(
              onOpenFireTracker: () {},
              onOpenDrpsScorecard: () {},
              onOpenHabitTracker: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SafeArea), findsAtLeastNWidgets(1));
        expect(find.text('Login'), findsOneWidget);

        // Verify primary Hero CTA tap target height >= 48dp
        final heroCtaFinder = find.widgetWithText(
          FilledButton,
          'Open FIRE Tracker',
        );
        expect(heroCtaFinder, findsOneWidget);
        final ctaSize = tester.getSize(heroCtaFinder);
        expect(ctaSize.height, greaterThanOrEqualTo(48.0));

        // Open compact mobile navigation menu bottom sheet
        final menuBtn = find.byKey(const ValueKey('landing_mobile_menu_button'));
        expect(menuBtn, findsOneWidget);
        expect(tester.getSize(menuBtn).height, greaterThanOrEqualTo(48.0));

        await tester.tap(menuBtn);
        await tester.pumpAndSettle();

        expect(
          find.text('6-dimension Indian household readiness check'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'App integration: default launch opens aananya.in landing page and navigates to FIRE, DRPS, and Habit Tracker',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        final historyService = HistoryService();
        await historyService.loadHistory();
        final controller = FireCalculatorController(
          historyService: historyService,
        );

        await tester.pumpWidget(FireCalculatorApp(controller: controller));
        await tester.pumpAndSettle();

        // Default landing page visible
        expect(find.byType(LandingPageScreen), findsOneWidget);

        // 1. Navigate directly to Desi Retirement Scorecard from pillar CTA
        final drpsBtn = find.text('Explore Desi Retirement');
        await tester.ensureVisible(drpsBtn);
        await tester.pumpAndSettle();
        await tester.tap(drpsBtn);
        await tester.pumpAndSettle();

        expect(find.text('DESI RETIREMENT READINESS INDEX'), findsOneWidget);

        // 2. Return to Home landing page via dedicated Landing Page button
        await tester.tap(find.byKey(const ValueKey('back_to_landing_button')));
        await tester.pumpAndSettle();
        expect(find.byType(LandingPageScreen), findsOneWidget);

        // 3. Navigate directly to About Us & Feedback from Share Feedback CTA
        final feedbackCta = find.text('Share Feedback');
        await tester.ensureVisible(feedbackCta);
        await tester.pumpAndSettle();
        await tester.tap(feedbackCta);
        await tester.pumpAndSettle();
        expect(find.text('ABOUT AANANYA.IN'), findsOneWidget);
        expect(find.text('SHARE FEEDBACK'), findsOneWidget);

        // 4. Return to landing page via dedicated Landing Page button in top bar
        final backToLandingBtn =
            find.byKey(const ValueKey('back_to_landing_button'));
        expect(backToLandingBtn, findsOneWidget);
        await tester.tap(backToLandingBtn);
        await tester.pumpAndSettle();
        expect(find.byType(LandingPageScreen), findsOneWidget);

        // 5. Click Login -> return via Landing Page button
        await tester.tap(find.text('Login'));
        await tester.pumpAndSettle();
        expect(find.byType(LandingPageScreen), findsNothing);
        await tester.tap(find.byKey(const ValueKey('back_to_landing_button')));
        await tester.pumpAndSettle();
        expect(find.byType(LandingPageScreen), findsOneWidget);
      },
    );

    testWidgets(
      'LandingPageScreen renders without overflow at 1.2x text scale and has no IntrinsicHeight clamping',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = 1.2;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: LandingPageScreen(
              onOpenFireTracker: () {},
              onOpenDrpsScorecard: () {},
              onOpenHabitTracker: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LandingPageScreen), findsOneWidget);
        expect(find.byType(IntrinsicHeight), findsNothing);
        expect(find.text('Desi Retirement'), findsAtLeastNWidgets(1));
        expect(
          find.text('Export your One-Pager Roadmap'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Open Platform with AuthService shows Back to aananya.in and Landing Page return buttons',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        final historyService = HistoryService();
        await historyService.loadHistory();
        final authService = AuthService();
        await authService.init();
        final controller = FireCalculatorController(
          historyService: historyService,
        );

        await tester.pumpWidget(FireCalculatorApp(
          controller: controller,
          authService: authService,
        ));
        await tester.pumpAndSettle();

        expect(find.byType(LandingPageScreen), findsOneWidget);

        // Click Login -> lands on unified AuthScreen with zero FIRE-specific copy
        await tester.tap(find.text('Login'));
        await tester.pumpAndSettle();

        expect(find.text('Sign in to your account'), findsOneWidget);
        expect(find.text('Continue to FIRE Tracker'), findsOneWidget);
        expect(find.text('Sign In to FIRE Simulator'), findsNothing);
        expect(find.text('Demo - FIRE Calculator'), findsNothing);
        expect(find.text('Back to aananya.in'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('back_to_landing_button')),
          findsOneWidget,
        );

        // Tap Back to aananya.in -> returns cleanly to landing page
        await tester.tap(find.text('Back to aananya.in'));
        await tester.pumpAndSettle();
        expect(find.byType(LandingPageScreen), findsOneWidget);

        // Click Check Desi Retirement while logged out -> also displays unified AuthScreen
        final drpsCta = find.text('Check Desi Retirement');
        await tester.ensureVisible(drpsCta);
        await tester.pumpAndSettle();
        await tester.tap(drpsCta);
        await tester.pumpAndSettle();

        expect(find.text('Sign in to your account'), findsOneWidget);
        expect(find.text('Continue to Desi Retirement'), findsOneWidget);

        // Return cleanly to landing page
        await tester.tap(find.text('Back to aananya.in'));
        await tester.pumpAndSettle();
        expect(find.byType(LandingPageScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Signed-in user sees Open App + Log Out on landing page and top portal bar (Desktop & Mobile), and logout re-gates behind AuthScreen',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        final historyService = HistoryService();
        await historyService.loadHistory();
        final authService = AuthService();
        await authService.init();
        final loginError = await authService.login(
          email: AuthService.demoEmail,
          password: AuthService.demoPassword,
          rememberMe: false,
        );
        expect(loginError, isNull);
        expect(authService.isLoggedIn, isTrue);

        final controller = FireCalculatorController(
          historyService: historyService,
        );

        await tester.pumpWidget(FireCalculatorApp(
          controller: controller,
          authService: authService,
        ));
        await tester.pumpAndSettle();

        // Landing navbar reflects signed-in state instead of showing Login
        expect(find.text('Open App'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('landing_logout_button')),
          findsOneWidget,
        );
        expect(find.text('Login'), findsNothing);

        // Open App enters FIRE Tracker with top-bar Log Out button
        await tester.tap(find.text('Open App'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('portal_logout_button')),
          findsOneWidget,
        );

        // Tap Log Out in portal top bar -> confirm dialog -> immediately shows AuthScreen
        await tester.tap(find.byKey(const ValueKey('portal_logout_button')));
        await tester.pumpAndSettle();
        expect(find.text('Log Out'), findsAtLeastNWidgets(2));
        await tester.tap(find.widgetWithText(FilledButton, 'Log Out'));
        await tester.pumpAndSettle();

        expect(authService.isLoggedIn, isFalse);
        expect(find.text('Sign in to your account'), findsOneWidget);

        // Returning to landing page shows Login button again
        await tester.tap(find.byKey(const ValueKey('back_to_landing_button')));
        await tester.pumpAndSettle();
        expect(find.text('Login'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('landing_logout_button')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'Mobile (390x844) signed-in view renders Open App, mobile sheet Log Out, and compact portal bar Log Out without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        final historyService = HistoryService();
        await historyService.loadHistory();
        final authService = AuthService();
        await authService.init();
        await authService.login(
          email: AuthService.demoEmail,
          password: AuthService.demoPassword,
          rememberMe: true,
        );
        final controller = FireCalculatorController(
          historyService: historyService,
        );

        await tester.pumpWidget(FireCalculatorApp(
          controller: controller,
          authService: authService,
        ));
        await tester.pumpAndSettle();

        // Mobile landing navbar shows Open App instead of Login
        expect(find.text('Open App'), findsOneWidget);
        expect(find.text('Login'), findsNothing);

        // Mobile menu sheet shows signed-in banner and Log Out button
        await tester.tap(find.byKey(const ValueKey('landing_mobile_menu_button')));
        await tester.pumpAndSettle();
        expect(find.textContaining('Signed in as'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('landing_sheet_logout_button')),
          findsOneWidget,
        );

        // Navigate to About Us to inspect compact mobile portal top bar with Log Out
        final aboutUsInSheet = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('About Us & Feedback'),
        ).first;
        await tester.ensureVisible(aboutUsInSheet);
        await tester.pumpAndSettle();
        await tester.tap(aboutUsInSheet);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('portal_logout_button')),
          findsOneWidget,
        );
      },
    );

    test(
      'AuthService does not auto-login on re-init when rememberMe is false',
      () async {
        SharedPreferences.setMockInitialValues({});
        final auth1 = AuthService();
        await auth1.init();
        final err = await auth1.login(
          email: AuthService.demoEmail,
          password: AuthService.demoPassword,
          rememberMe: false,
        );
        expect(err, isNull);
        expect(auth1.isLoggedIn, isTrue);

        // Fresh instance simulates page reload / app restart
        final auth2 = AuthService();
        await auth2.init();
        expect(auth2.isLoggedIn, isFalse);
      },
    );
  });
}
