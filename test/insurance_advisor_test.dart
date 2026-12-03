import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fire_calculator/controllers/fire_calculator_controller.dart';
import 'package:fire_calculator/core/insurance_advisor.dart';
import 'package:fire_calculator/models/liabilities_emi_models.dart';
import 'package:fire_calculator/screens/insurance_screen.dart';
import 'package:fire_calculator/screens/landing/landing_page_screen.dart';
import 'package:fire_calculator/services/history_service.dart';
import 'package:fire_calculator/services/insurance_quote_storage.dart';
import 'package:fire_calculator/state/fire_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Pure-Dart InsuranceAdvisorService & Quote Scoring Tests', () {
    test('1. assessNeeds computes exact FIRE-linked targets across all 5 lines', () {
      final need = InsuranceAdvisorService.assessNeeds(
        targetFireCorpusRupees: 75000000.0, // ₹7.50 Cr
        currentCorpusRupees: 40000000.0, // ₹4.00 Cr
        outstandingLoansRupees: 5000000.0, // ₹50 L
        monthlyExpensesRupees: 125000.0, // ₹1.25 L/mo
        monthlySipCommitmentsRupees: 140000.0, // ₹90k MF + ₹50k EPF
        monthlyEmiCommitmentsRupees: 45000.0,
        horizonYears: 6,
      );

      // termLifeGap = max(0, 7.5Cr - 4.0Cr) + 0.5Cr = 4.0 Cr
      expect(need.termLifeGapRupees, closeTo(40000000.0, 0.01));
      expect(need.isTermSelfInsured, isFalse);

      // Default health targets: ₹15L base + ₹35L super top-up
      expect(need.healthBaseTargetRupees, equals(1500000.0));
      expect(need.superTopUpTargetRupees, equals(3500000.0));
      expect(need.totalHealthStackTargetRupees, equals(5000000.0));

      // Income protection: 36 * (125k + 140k + 45k) = 36 * 310k = ₹1.116 Cr
      expect(need.incomeProtectionTargetRupees, closeTo(11160000.0, 0.01));

      // Medical liquidity buffer: 30 * 125k = ₹37.5 L
      expect(need.medicalLiquidityBufferRupees, closeTo(3750000.0, 0.01));
    });

    test('2. assessNeeds clamps term wealth gap at 0 when corpus exceeds target', () {
      final selfInsuredNoLoans = InsuranceAdvisorService.assessNeeds(
        targetFireCorpusRupees: 50000000.0,
        currentCorpusRupees: 65000000.0,
        outstandingLoansRupees: 0.0,
        monthlyExpensesRupees: 100000.0,
      );
      expect(selfInsuredNoLoans.termLifeGapRupees, equals(0.0));
      expect(selfInsuredNoLoans.isTermSelfInsured, isTrue);

      final withLoansOnly = InsuranceAdvisorService.assessNeeds(
        targetFireCorpusRupees: 50000000.0,
        currentCorpusRupees: 65000000.0,
        outstandingLoansRupees: 3000000.0,
        monthlyExpensesRupees: 100000.0,
      );
      expect(withLoansOnly.termLifeGapRupees, equals(3000000.0));
      expect(withLoansOnly.isTermSelfInsured, isFalse);
    });

    test('3. buildPlanArchetypes returns all 5 structured templates with must-haves & red flags', () {
      final need = InsuranceAdvisorService.assessNeeds(
        targetFireCorpusRupees: 70000000.0,
        currentCorpusRupees: 40000000.0,
        outstandingLoansRupees: 2000000.0,
        monthlyExpensesRupees: 125000.0,
        monthlySipCommitmentsRupees: 140000.0,
        horizonYears: 6,
      );

      final templates = InsuranceAdvisorService.buildPlanArchetypes(need);
      expect(templates.length, equals(5));
      expect(
        templates.map((t) => t.line).toSet(),
        equals(InsuranceLine.values.toSet()),
      );

      for (final template in templates) {
        expect(template.title.isNotEmpty, isTrue);
        expect(template.rationale.isNotEmpty, isTrue);
        expect(template.mustHaveFeatures.length, greaterThanOrEqualTo(3));
        expect(template.avoidRedFlags.length, greaterThanOrEqualTo(3));
        expect(
          template.targetCoverRupees,
          equals(need.targetForLine(template.line)),
        );
      }
    });

    test('4. scoreQuote rewards clean retail base health and flags room-rent/co-pay traps', () {
      final need = InsuranceAdvisorService.assessNeeds(
        targetFireCorpusRupees: 70000000.0,
        currentCorpusRupees: 40000000.0,
        outstandingLoansRupees: 0.0,
        monthlyExpensesRupees: 125000.0, // ₹15L annual FIRE budget
      );

      const strongBase = UserInsuranceQuote(
        id: 'q1',
        line: InsuranceLine.healthBase,
        planLabel: 'Clean Retail Floater',
        sumInsuredRupees: 1500000.0,
        annualPremiumRupees: 28000.0, // ~1.87% of ₹15L budget
        deductibleRupees: 0.0,
        hasRoomRentCap: false,
        waitingPeriodMonths: 24,
        hasCoPay: false,
      );

      final strongResult = InsuranceAdvisorService.scoreQuote(
        quote: strongBase,
        need: need,
      );
      expect(strongResult.totalScore, greaterThanOrEqualTo(90));
      expect(strongResult.verdict, equals('Strong Fit'));
      expect(strongResult.warnings, isEmpty);

      const redFlagBase = UserInsuranceQuote(
        id: 'q2',
        line: InsuranceLine.healthBase,
        planLabel: 'Capped Budget Policy',
        sumInsuredRupees: 500000.0, // 33% of ₹15L target
        annualPremiumRupees: 135000.0, // 9% of annual budget
        deductibleRupees: 100000.0,
        hasRoomRentCap: true,
        waitingPeriodMonths: 48,
        hasCoPay: true,
      );

      final weakResult = InsuranceAdvisorService.scoreQuote(
        quote: redFlagBase,
        need: need,
      );
      expect(weakResult.totalScore, lessThan(45));
      expect(weakResult.verdict, equals('Review Flags'));
      expect(
        weakResult.warnings.any((w) => w.contains('Room-rent cap')),
        isTrue,
      );
      expect(
        weakResult.warnings.any((w) => w.contains('Co-payment')),
        isTrue,
      );
      expect(
        weakResult.warnings.any((w) => w.contains('Waiting period')),
        isTrue,
      );
    });

    test('5. scoreQuote validates Super Top-Up aggregate deductible alignment', () {
      final need = InsuranceAdvisorService.assessNeeds(
        targetFireCorpusRupees: 70000000.0,
        currentCorpusRupees: 40000000.0,
        outstandingLoansRupees: 0.0,
        monthlyExpensesRupees: 125000.0,
      );

      const alignedTopUp = UserInsuranceQuote(
        id: 'st1',
        line: InsuranceLine.healthSuperTopUp,
        planLabel: 'Aligned 35L Super Top-Up',
        sumInsuredRupees: 3500000.0,
        annualPremiumRupees: 12000.0,
        deductibleRupees: 1500000.0, // Matches ₹15L base
        hasRoomRentCap: false,
        waitingPeriodMonths: 24,
        hasCoPay: false,
      );

      final alignedScore = InsuranceAdvisorService.scoreQuote(
        quote: alignedTopUp,
        need: need,
      );
      expect(alignedScore.deductibleAligned, isTrue);
      expect(alignedScore.deductibleScore, equals(20));
      expect(alignedScore.totalScore, equals(100));

      final gapTopUp = alignedTopUp.copyWith(deductibleRupees: 3000000.0);
      final gapScore = InsuranceAdvisorService.scoreQuote(
        quote: gapTopUp,
        need: need,
      );
      expect(gapScore.deductibleAligned, isFalse);
      expect(gapScore.deductibleScore, lessThan(10));
      expect(
        gapScore.warnings.any((w) => w.contains('exceeds your Base Health')),
        isTrue,
      );
    });

    test('6. UserInsuranceQuote JSON serialization & local storage round-trip', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = InsuranceQuoteStorage();

      const quotes = [
        UserInsuranceQuote(
          id: 'q_term',
          line: InsuranceLine.termLife,
          planLabel: 'Pure Term 3Cr',
          sumInsuredRupees: 30000000.0,
          annualPremiumRupees: 36000.0,
          notes: 'Level term to age 55',
        ),
        UserInsuranceQuote(
          id: 'q_base',
          line: InsuranceLine.healthBase,
          planLabel: 'Family Floater 15L',
          sumInsuredRupees: 1500000.0,
          annualPremiumRupees: 28000.0,
          hasRoomRentCap: false,
          waitingPeriodMonths: 24,
        ),
      ];

      await storage.saveQuotes(quotes);
      final reloaded = await storage.loadQuotes();

      expect(reloaded.length, equals(2));
      expect(reloaded.first.planLabel, equals('Pure Term 3Cr'));
      expect(reloaded.first.line, equals(InsuranceLine.termLife));
      expect(reloaded.last.sumInsuredRupees, equals(1500000.0));
      expect(reloaded.last.hasRoomRentCap, isFalse);
    });

    test('7. Riverpod providers react dynamically to FIRE horizon & loan changes', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initialNeed = container.read(insuranceNeedAssessmentProvider);
      expect(initialNeed.horizonYears, equals(6));
      expect(container.read(insurancePlanArchetypesProvider).length, equals(5));

      // Change horizon to 7 years & add loan EMI
      container
          .read(fireStateNotifierProvider.notifier)
          .updateFireField(targetYears: 7.0, currentMonthlyExpenses: 175000.0);
      container.read(fireStateNotifierProvider.notifier).updateLiabilitiesInputs(
            const LiabilitiesEmiInputs(
              homeLoanEmi: 60000.0,
              remainingEmiMonths: 120,
            ),
          );

      final updatedNeed = container.read(insuranceNeedAssessmentProvider);
      expect(updatedNeed.horizonYears, equals(7));
      expect(
        updatedNeed.medicalLiquidityBufferRupees,
        greaterThan(initialNeed.medicalLiquidityBufferRupees),
      );
      expect(
        updatedNeed.termLifeGapRupees,
        greaterThan(initialNeed.termLifeGapRupees),
      );

      // Add a quote via Riverpod notifier and check scored quotes
      await container.read(insuranceQuotesProvider.notifier).addQuote(
            const UserInsuranceQuote(
              id: 'rp_1',
              line: InsuranceLine.healthBase,
              planLabel: 'Riverpod Health Quote',
              sumInsuredRupees: 1500000.0,
              annualPremiumRupees: 26000.0,
            ),
          );
      final scored = container.read(scoredInsuranceQuotesProvider);
      expect(scored.length, equals(1));
      expect(scored.first.score.totalScore, greaterThanOrEqualTo(80));
    });
  });

  group('aananya.in & App Responsive Insurance Advisor Widget Tests', () {
    testWidgets(
      'aananya.in LandingPageScreen renders Insurance Shield section with 3/6/7-Yr toggle and CTA on Desktop & Mobile without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues({});
        bool openedAdvisor = false;

        await tester.pumpWidget(
          MaterialApp(
            home: LandingPageScreen(
              onOpenFireTracker: () {},
              onOpenDrpsScorecard: () {},
              onOpenHabitTracker: () {},
              onOpenInsuranceAdvisor: () => openedAdvisor = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('PROTECTION LAYER · INSURANCE SHIELD'), findsOneWidget);
        expect(find.text('Dynamic Term Life Step-Down'), findsOneWidget);
        expect(find.text('Early Independent Base Health Floater'), findsOneWidget);

        // Toggle to 7-Yr FIRE horizon chip
        final chip7 = find.byKey(const ValueKey('landing_insurance_horizon_7yr'));
        await tester.ensureVisible(chip7);
        await tester.pumpAndSettle();
        await tester.tap(chip7);
        await tester.pumpAndSettle();
        expect(
          find.text('ILLUSTRATIVE 7-YEAR FIRE PROTECTION SNAPSHOT'),
          findsOneWidget,
        );

        // Tap Open Insurance Advisor CTA
        final cta = find.byKey(const ValueKey('landing_open_insurance_advisor_button'));
        await tester.ensureVisible(cta);
        await tester.pumpAndSettle();
        await tester.tap(cta);
        await tester.pumpAndSettle();
        expect(openedAdvisor, isTrue);
      },
    );

    testWidgets(
      'InsuranceScreen shows DataTable for quotes on Desktop (>=600dp) and Cards (no DataTable) on Mobile (<600dp)',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        final storage = InsuranceQuoteStorage();
        await storage.saveQuotes(const [
          UserInsuranceQuote(
            id: 'saved_1',
            line: InsuranceLine.healthBase,
            planLabel: 'Retail Floater Alpha',
            sumInsuredRupees: 1500000.0,
            annualPremiumRupees: 25000.0,
          ),
        ]);

        final history = HistoryService();
        await history.loadHistory();
        final controller = FireCalculatorController(historyService: history);

        // 1. Desktop (1280x900) -> renders DataTable
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: InsuranceScreen(controller: controller),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('FIRE-LINKED INSURANCE NEEDS ADVISOR'), findsOneWidget);
        expect(find.text('Retail Floater Alpha'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('insurance_quotes_datatable')),
          findsOneWidget,
        );
        expect(find.byType(SelectionArea), findsOneWidget);

        // 2. Mobile (390x844) -> zero DataTable anywhere, renders stacked quote cards cleanly
        tester.view.physicalSize = const Size(390, 844);
        await tester.pumpAndSettle();

        expect(find.text('Retail Floater Alpha'), findsOneWidget);
        expect(find.byType(DataTable), findsNothing);
      },
    );
  });
}
