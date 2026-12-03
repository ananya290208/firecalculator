import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fire_calculator/controllers/fire_calculator_controller.dart';
import 'package:fire_calculator/models/debt_bucket_models.dart';
import 'package:fire_calculator/models/fire_inputs.dart';
import 'package:fire_calculator/models/insurance_models.dart';
import 'package:fire_calculator/models/liabilities_emi_models.dart';
import 'package:fire_calculator/models/milestone_expense_models.dart';
import 'package:fire_calculator/screens/insurance_screen.dart';
import 'package:fire_calculator/services/debt_bucket_service.dart';
import 'package:fire_calculator/services/fire_calculator_service.dart';
import 'package:fire_calculator/services/history_service.dart';
import 'package:fire_calculator/services/insurance_service.dart';
import 'package:fire_calculator/services/liabilities_emi_service.dart';
import 'package:fire_calculator/state/fire_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Insurance Planner Formula, Persistence & State Tests', () {
    test('1. Step 1 exact formulas match FIRE inputs, loans & ring-fenced goals', () {
      const fireInputs = FireInputs(
        targetYears: 6.0,
        currentMonthlyExpenses: 125000.0,
        expectedInflationRate: 0.06,
        currentMFValue: 30000000.0, // ₹3 Cr
        currentEPFBalance: 5000000.0, // ₹50 L -> Current Investable = ₹3.50 Cr
        monthlyMFSIP: 90000.0,
        monthlyEPFContribution: 50000.0,
      );
      final fireResults = FireCalculatorService.calculate(fireInputs);

      const emiInputs = LiabilitiesEmiInputs(
        homeLoanEmi: 50000.0,
        remainingEmiMonths: 108, // 9 yrs -> 36 months post-FIRE
        outstandingLoanPrincipal: 4000000.0, // ₹40 L
      );
      final emiResults = LiabilitiesEmiService.calculate(
        fireInputs: fireInputs,
        fireResults: fireResults,
        emiInputs: emiInputs,
      );

      final milestoneSummary = MilestoneExpensesSummary.calculate(
        goals: [
          MilestoneExpenseGoal(
            id: 'g1',
            name: 'College Education',
            targetAmount: 2500000.0, // ₹25 L
            endDate: DateTime.now().add(const Duration(days: 365 * 6)),
          ),
        ],
        retirementYears: 6.0,
      );

      final debtResults = DebtBucketService.calculate(const DebtBucketInputs());

      final ins = InsuranceService().calculate(
        insuranceInputs: const InsuranceInputs(
          use30xTarget: true,
          existingTermLifeCover: 20000000.0, // ₹2 Cr
          existingHealthBaseCover: 1000000.0, // ₹10 L
          existingSuperTopUpCover: 3500000.0, // ₹35 L
          existingPersonalAccidentCover: 5000000.0,
          existingCriticalIllnessCover: 2500000.0,
          linkDebtBucketToMedicalBuffer: false,
          existingLiquidMedicalBuffer: 2000000.0,
        ),
        fireInputs: fireInputs,
        fireResults: fireResults,
        emiInputs: emiInputs,
        emiResults: emiResults,
        milestoneSummary: milestoneSummary,
        debtBucketResults: debtResults,
      );

      // 1. Term Life = max(0, Target_30x - 3.5Cr) + 40L + 25L
      final expectedTerm =
          (fireResults.fireTarget30x - 35000000.0).clamp(0.0, double.infinity) +
              4000000.0 +
              2500000.0;
      expect(ins.requiredTermLifeCover, closeTo(expectedTerm, 1.0));
      expect(ins.termStepDownNote, contains('Dynamic step-down'));

      // 2. Health Base ₹15L + Super Top-Up ₹35L
      expect(ins.requiredHealthBaseCover, equals(1500000.0));
      expect(ins.requiredHealthSuperTopUpCover, equals(3500000.0));
      expect(ins.healthBaseShortfall, equals(500000.0));
      expect(ins.healthSuperTopUpShortfall, equals(0.0));

      // 3. Disability & CI = (Future Monthly Spend + Active EMI + MF SIP + EPF) * 36
      final expectedDisCi =
          (fireResults.futureMonthlyExpenses + 50000.0 + 90000.0 + 50000.0) *
              36.0;
      expect(ins.requiredDisabilityCiCover, closeTo(expectedDisCi, 1.0));
      expect(
        ins.disabilityCiShortfall,
        closeTo(expectedDisCi - 7500000.0, 1.0),
      );

      // 4. Post-FIRE EMI & Medical Reserve = Post-FIRE EMI PV + (Future Monthly Spend * 30)
      final expectedReserve = emiResults.postRetirementEmiPv +
          (fireResults.futureMonthlyExpenses * 30.0);
      expect(ins.requiredEmiMedicalReserve, closeTo(expectedReserve, 1.0));
      expect(ins.effectiveLiquidMedicalBuffer, equals(2000000.0));
      expect(ins.gapRows.length, equals(5));
    });

    test('2. Local persistence saves and reloads InsuranceInputs faithfully', () async {
      SharedPreferences.setMockInitialValues({});
      const inputs = InsuranceInputs(
        use30xTarget: false,
        existingTermLifeCover: 30000000.0,
        termPolicyEndAgeOrYear: 2038,
        existingHealthBaseCover: 1500000.0,
        existingSuperTopUpCover: 3500000.0,
        hasEmployerHealthCover: false,
        existingPersonalAccidentCover: 7500000.0,
        existingCriticalIllnessCover: 5000000.0,
        existingLiquidMedicalBuffer: 4000000.0,
        linkDebtBucketToMedicalBuffer: false,
        annualRetailInsurancePremium: 72000.0,
        includePremiumsInFireExpenses: true,
      );

      await InsuranceService.saveInputsLocally(inputs);
      final reloaded = await InsuranceService.loadInputsLocally();

      expect(reloaded, isNotNull);
      expect(reloaded!.use30xTarget, isFalse);
      expect(reloaded.existingTermLifeCover, equals(30000000.0));
      expect(reloaded.termPolicyEndAgeOrYear, equals(2038));
      expect(reloaded.existingHealthBaseCover, equals(1500000.0));
      expect(reloaded.existingSuperTopUpCover, equals(3500000.0));
      expect(reloaded.hasEmployerHealthCover, isFalse);
      expect(reloaded.annualRetailInsurancePremium, equals(72000.0));
      expect(reloaded.includePremiumsInFireExpenses, isTrue);
    });

    test('3. Toggle "Add annual retail premiums to FIRE monthly expenses" updates FIRE baseline cleanly in Riverpod & Controller', () async {
      SharedPreferences.setMockInitialValues({});

      // A. Riverpod FireStateNotifier
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final baseMonthly = container.read(fireInputsProvider).currentMonthlyExpenses;
      container.read(fireStateNotifierProvider.notifier).updateInsuranceField(
            annualRetailInsurancePremium: 60000.0, // ₹5,000/mo
            includePremiumsInFireExpenses: true,
          );
      expect(
        container.read(fireInputsProvider).currentMonthlyExpenses,
        closeTo(baseMonthly + 5000.0, 0.01),
      );

      // Turn OFF -> returns cleanly to exact original baseline
      container.read(fireStateNotifierProvider.notifier).updateInsuranceField(
            includePremiumsInFireExpenses: false,
          );
      expect(
        container.read(fireInputsProvider).currentMonthlyExpenses,
        closeTo(baseMonthly, 0.01),
      );

      // B. FireCalculatorController
      final history = HistoryService();
      await history.loadHistory();
      final controller = FireCalculatorController(historyService: history);
      final ctrlBase = controller.inputs.currentMonthlyExpenses;

      controller.updateInsuranceField(
        annualRetailInsurancePremium: 96000.0, // ₹8,000/mo
        includePremiumsInFireExpenses: true,
      );
      expect(
        controller.inputs.currentMonthlyExpenses,
        closeTo(ctrlBase + 8000.0, 0.01),
      );

      controller.updateInsuranceField(includePremiumsInFireExpenses: false);
      expect(
        controller.inputs.currentMonthlyExpenses,
        closeTo(ctrlBase, 0.01),
      );
    });
  });

  group('Insurance Planner Multi-Device Responsive Widget Tests', () {
    testWidgets(
      'Desktop (1280x900) renders 2-pane split with DataTable, maxWidth 1200, and SelectionArea without overflow',
      (WidgetTester tester) async {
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
            home: InsuranceScreen(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('INSURANCE PLANNER'), findsOneWidget);
        expect(find.byKey(const ValueKey('step1_term_life_card')), findsOneWidget);
        expect(find.byKey(const ValueKey('step1_health_card')), findsOneWidget);
        expect(find.byKey(const ValueKey('step1_disability_ci_card')), findsOneWidget);
        expect(find.byKey(const ValueKey('step1_emi_medical_reserve_card')), findsOneWidget);
        expect(find.byKey(const ValueKey('insurance_gap_datatable')), findsOneWidget);
        expect(find.byType(SelectionArea), findsOneWidget);
        expect(
          find.text(InsuranceService.planningEstimateNote),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Mobile (390x844) renders SafeArea, single-column cards, ZERO DataTable, and live toggle reactivity without overflow',
      (WidgetTester tester) async {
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
            home: InsuranceScreen(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SafeArea), findsAtLeastNWidgets(1));
        expect(find.byType(DataTable), findsNothing);
        expect(find.text('LIVE NET GAP / SURPLUS'), findsOneWidget);

        // Toggle "Add annual retail premiums to FIRE monthly expenses"
        final beforeMonthly = controller.inputs.currentMonthlyExpenses;
        final switchFinder =
            find.byKey(const ValueKey('include_premiums_in_fire_switch'));
        await tester.ensureVisible(switchFinder);
        await tester.pumpAndSettle();
        await tester.tap(switchFinder);
        await tester.pumpAndSettle();

        expect(controller.insuranceInputs.includePremiumsInFireExpenses, isTrue);
        expect(
          controller.inputs.currentMonthlyExpenses,
          greaterThan(beforeMonthly),
        );
      },
    );
  });
}
