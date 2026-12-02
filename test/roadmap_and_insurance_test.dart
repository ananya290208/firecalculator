import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fire_calculator/controllers/fire_calculator_controller.dart';
import 'package:fire_calculator/screens/insurance_screen.dart';
import 'package:fire_calculator/screens/roadmap_screen.dart';
import 'package:fire_calculator/services/history_service.dart';
import 'package:fire_calculator/services/roadmap_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Projection-Based Additional Insurance & One-Pager Roadmap Tests', () {
    test('Calculates additional Term & Health cover gaps dynamically from live retirement projection', () async {
      SharedPreferences.setMockInitialValues({});
      final history = HistoryService();
      await history.loadHistory();
      final controller = FireCalculatorController(historyService: history);

      // Set 7-year horizon with ₹2.00L/mo spend and modest existing cover
      controller.updateField(
        targetYears: 7,
        currentMonthlyExpenses: 200000.0,
        currentMFValue: 20000000.0, // ₹2 Cr
        currentEPFBalance: 5000000.0, // ₹50 L
        autoSave: false,
      );
      controller.updateInsuranceField(
        selfAge: 40,
        hasSpouse: true,
        numberOfChildren: 2,
        hasDependentParents: true,
        existingTermLifeCover: 10000000.0, // ₹1 Cr
        existingHealthBaseCover: 1000000.0, // ₹10L
        existingSuperTopUpCover: 2500000.0, // ₹25L
      );

      final ins = controller.insuranceResults;
      expect(ins.liveProjectedTermTarget, greaterThan(10000000.0));
      expect(ins.additionalTermCoverRecommended, greaterThan(0.0));
      expect(ins.termRecommendationHeadline, contains('Add +₹'));
      expect(ins.estimatedAdditionalTermPremiumAnnual, greaterThan(0.0));

      expect(ins.liveProjectedHealthBaseTarget, greaterThanOrEqualTo(2500000.0));
      expect(ins.liveProjectedHealthSuperTopUpTarget, equals(10000000.0));
      expect(ins.additionalHealthBaseRecommended, greaterThan(0.0));
      expect(ins.additionalHealthSuperTopUpRecommended, equals(7500000.0));
      expect(ins.healthRecommendationHeadline, contains('Add '));
    });

    test('RoadmapService generates complete 4-phase plan, Markdown, and Printable HTML', () async {
      SharedPreferences.setMockInitialValues({});
      final history = HistoryService();
      await history.loadHistory();
      final controller = FireCalculatorController(historyService: history);

      final roadmap = RoadmapService.generate(
        controller: controller,
        userName: 'Ananya Virmalwar',
        userEmail: 'ananya@aananya.in',
      );

      expect(roadmap.userName, 'Ananya Virmalwar');
      expect(roadmap.insuranceRows.length, 5);
      expect(roadmap.pillarScores.length, 6);
      expect(roadmap.phases.length, 4);

      final md = RoadmapService.toMarkdown(roadmap);
      expect(md, contains('Ananya Virmalwar'));
      expect(md, contains('## 2. Insurance & Additional Cover Blueprint'));
      expect(md, contains('PHASE 01'));
      expect(md, contains('PHASE 04'));

      final html = RoadmapService.toPrintableHtml(roadmap);
      expect(html, contains('<!DOCTYPE html>'));
      expect(html, contains('Ananya Virmalwar'));
      expect(html, contains('4-Phase Execution Roadmap'));
    });

    testWidgets('InsuranceScreen shows projection-based additional cover card and opens One-Pager Roadmap cleanly', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues({});
      final history = HistoryService();
      await history.loadHistory();
      final controller = FireCalculatorController(historyService: history);

      await tester.pumpWidget(
        MaterialApp(
          home: InsuranceScreen(
            controller: controller,
            userName: 'Ananya Virmalwar',
            userEmail: 'ananya@aananya.in',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('PROJECTION-BASED ADDITIONAL COVER RECOMMENDATION'),
        findsOneWidget,
      );
      expect(find.text('ADDITIONAL TERM LIFE COVER'), findsOneWidget);
      expect(find.text('ADDITIONAL HEALTH INSURANCE COVER'), findsOneWidget);

      // Tap Generate One-Pager Roadmap
      final roadmapBtn =
          find.byKey(const ValueKey('open_one_pager_roadmap_button'));
      expect(roadmapBtn, findsOneWidget);
      await tester.tap(roadmapBtn);
      await tester.pumpAndSettle();

      expect(find.byType(RoadmapScreen), findsOneWidget);
      expect(find.text('Personal One-Pager Roadmap'), findsOneWidget);
      expect(
        find.text('1. PROJECTION-BASED INSURANCE & ADDITIONAL COVER PLAN'),
        findsOneWidget,
      );
      expect(find.text('4. PHASED EXECUTION ROADMAP'), findsOneWidget);
      expect(find.text('PHASE 01'), findsOneWidget);
      expect(find.text('PHASE 04'), findsOneWidget);
    });

    testWidgets('RoadmapScreen renders cleanly on Mobile (390x844) without overflow', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues({});
      final history = HistoryService();
      await history.loadHistory();
      final controller = FireCalculatorController(historyService: history);

      await tester.pumpWidget(
        MaterialApp(
          home: RoadmapScreen(
            controller: controller,
            userName: 'Ananya Virmalwar',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Personal One-Pager Roadmap'), findsOneWidget);
      expect(find.text('PHASE 01'), findsOneWidget);
    });
  });
}
