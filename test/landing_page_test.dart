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
        expect(find.text('1 visit'), findsOneWidget);
        expect(find.text('FIRE Tracker'), findsAtLeastNWidgets(2));
        expect(find.text('Desi Retirement'), findsAtLeastNWidgets(1));
        expect(find.text('Habit Tracker'), findsAtLeastNWidgets(2));
        expect(find.text('How It Works'), findsAtLeastNWidgets(2));
        expect(find.text('Open Platform'), findsOneWidget);

        // 2. Hero & Visual Preview Card with Indian rupee formatting
        expect(
          find.text('Plan financial independence.\nExecute every single day.'),
          findsOneWidget,
        );
        expect(find.text('₹8.42 Cr'), findsOneWidget);
        expect(find.text('Spend ₹1.25 L/mo'), findsOneWidget);
        expect(find.text('86'), findsOneWidget);
        expect(find.text('21'), findsOneWidget);
        expect(find.text('92% weekly rhythm'), findsOneWidget);

        // Verify tabular figures on key numeric metrics
        for (final metricLabel in ['₹8.42 Cr', '86', '21', '01']) {
          final textWidget = tester.widget<Text>(find.text(metricLabel).first);
          expect(
            textWidget.style?.fontFeatures,
            contains(const FontFeature.tabularFigures()),
            reason: 'Expected tabularFigures on "$metricLabel"',
          );
        }

        // 3. Three Flagship Pillars
        expect(find.text('THREE FLAGSHIP PILLARS'), findsOneWidget);
        expect(find.text('Desi Retirement'), findsAtLeastNWidgets(2));
        expect(find.text('Explore Desi Retirement'), findsOneWidget);
        expect(find.textContaining('DRPS'), findsNothing);

        // 4. How It Works (3-Step Flow)
        expect(find.text('HOW IT WORKS'), findsOneWidget);
        expect(find.text('Set your horizon & baseline'), findsOneWidget);
        expect(find.text('Stress-test readiness & habits'), findsOneWidget);
        expect(
          find.text('Track steady progress without clutter'),
          findsOneWidget,
        );

        // 5. Closing CTA & Footer
        expect(
          find.text('Align your long-term corpus with your daily habits.'),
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
        expect(find.text('Launch'), findsOneWidget);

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

        // 3. Navigate directly to Habit Tracker from hero secondary CTA
        final habitCta = find.text('Explore Habit Tracker');
        await tester.ensureVisible(habitCta);
        await tester.pumpAndSettle();
        await tester.tap(habitCta);
        await tester.pumpAndSettle();
        expect(find.text('goodhabits'), findsOneWidget);
        expect(find.text('Today’s Consistency'), findsOneWidget);

        // 4. Return to landing page via dedicated Landing Page button in top bar
        final backToLandingBtn =
            find.byKey(const ValueKey('back_to_landing_button'));
        expect(backToLandingBtn, findsOneWidget);
        await tester.tap(backToLandingBtn);
        await tester.pumpAndSettle();
        expect(find.byType(LandingPageScreen), findsOneWidget);

        // 5. Click Open Platform -> return via Landing Page button
        await tester.tap(find.text('Open Platform'));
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
          find.text('Track steady progress without clutter'),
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

        // Click Open Platform -> lands on unified AuthScreen with zero FIRE-specific copy
        await tester.tap(find.text('Open Platform'));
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

        // Click Explore Habit Tracker while logged out -> also displays unified AuthScreen
        final habitCta = find.text('Explore Habit Tracker');
        await tester.ensureVisible(habitCta);
        await tester.pumpAndSettle();
        await tester.tap(habitCta);
        await tester.pumpAndSettle();

        expect(find.text('Sign in to your account'), findsOneWidget);
        expect(find.text('Continue to Habit Tracker'), findsOneWidget);

        // Return cleanly to landing page
        await tester.tap(find.text('Back to aananya.in'));
        await tester.pumpAndSettle();
        expect(find.byType(LandingPageScreen), findsOneWidget);
      },
    );
  });
}
