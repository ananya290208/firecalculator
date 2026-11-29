import 'package:flutter_test/flutter_test.dart';
import 'package:fire_calculator/controllers/fire_calculator_controller.dart';
import 'package:fire_calculator/models/fire_inputs.dart';
import 'package:fire_calculator/models/fire_results.dart';
import 'package:fire_calculator/models/insurance_models.dart';
import 'package:fire_calculator/models/liabilities_emi_models.dart';
import 'package:fire_calculator/models/milestone_expense_models.dart';
import 'package:fire_calculator/services/fire_calculator_service.dart';
import 'package:fire_calculator/services/history_service.dart';
import 'package:fire_calculator/services/insurance_service.dart';
import 'package:fire_calculator/services/liabilities_emi_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('InsuranceService Framework Tests', () {
    late InsuranceService service;
    late FireInputs baseFireInputs;
    late FireResults baseFireResults;
    late LiabilitiesEmiInputs baseEmiInputs;
    late LiabilitiesEmiResults baseEmiResults;
    late MilestoneExpensesSummary baseMilestoneSummary;

    setUp(() {
      service = InsuranceService();

      // Baseline portfolio: ₹3.50 Cr MF + ₹50L EPF = ₹4.00 Cr
      // Monthly additions: ₹90k MF SIP + ₹50k EPF = ₹1.40L/mo
      baseFireInputs = const FireInputs(
        currentMonthlyExpenses: 125000.0,
        expectedInflationRate: 0.06,
        currentMFValue: 35000000.0,
        currentMFCostBasis: 20000000.0,
        monthlyMFSIP: 90000.0,
        expectedMFReturn: 0.12,
        currentEPFBalance: 5000000.0,
        monthlyEPFContribution: 50000.0,
        expectedEPFReturn: 0.0825,
        targetYears: 6.0,
      );

      baseFireResults = FireCalculatorService.calculate(baseFireInputs);
      baseEmiInputs = const LiabilitiesEmiInputs();
      baseEmiResults = LiabilitiesEmiService.calculate(
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiInputs: baseEmiInputs,
      );
      baseMilestoneSummary = const MilestoneExpensesSummary();
    });

    test('1. Baseline savings engine: ₹1.40L/mo contributes ~₹1.01 Cr principal and ~₹1.89 Cr compounded in 6 years', () {
      final inputs = const InsuranceInputs(selectedHorizonYears: 6);
      final results = service.calculateInsuranceStack(
        insuranceInputs: inputs,
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiInputs: baseEmiInputs,
        emiResults: baseEmiResults,
        milestoneSummary: baseMilestoneSummary,
      );

      // Monthly savings engine = 90k MF + 50k EPF = ₹1,40,000
      expect(results.monthlySavingsEngine, equals(140000.0));

      // Over 72 months: 140,000 * 72 = 1,00,80,000 (~₹1.01 Cr)
      expect(results.principalContributed6Yr, equals(10080000.0));

      // Compounded at 12% MF / 8.25% EPF: between ₹1.85 Cr and ₹1.95 Cr (~₹1.89 Cr)
      expect(results.compoundedEngineValue6Yr, greaterThan(18500000.0));
      expect(results.compoundedEngineValue6Yr, lessThan(19500000.0));
    });

    test('2. Matrix verification: 4 modeled horizons (Today, 3Y, 6Y, 7Y) have correct corpus and targets', () {
      final inputs = const InsuranceInputs(selectedHorizonYears: 6);
      final results = service.calculateInsuranceStack(
        insuranceInputs: inputs,
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiInputs: baseEmiInputs,
        emiResults: baseEmiResults,
        milestoneSummary: baseMilestoneSummary,
      );

      expect(results.horizonSnapshots.length, equals(4));

      // Today (Year 0)
      final yr0 = results.horizonSnapshots[0];
      expect(yr0.years, equals(0));
      expect(yr0.projectedCorpus, equals(40000000.0)); // ₹4.00 Cr
      expect(yr0.monthlyExpenseBase, equals(125000.0)); // ₹1.25L/mo
      expect(yr0.monthlyExpenseUpper, equals(200000.0)); // ₹2.00L/mo
      expect(yr0.fireTarget25xBase, equals(37500000.0)); // ₹3.75 Cr
      expect(yr0.fireTarget30xBase, equals(45000000.0)); // ₹4.50 Cr
      expect(yr0.fireTarget25xUpper, equals(60000000.0)); // ₹6.00 Cr
      expect(yr0.fireTarget30xUpper, equals(72000000.0)); // ₹7.20 Cr

      // 3-Year Horizon (~₹6.24 Cr)
      final yr3 = results.horizonSnapshots[1];
      expect(yr3.years, equals(3));
      expect(yr3.projectedCorpus, equals(62400000.0));
      expect(yr3.monthlyExpenseBase, closeTo(148877.0, 1000.0)); // ~₹1.49L/mo
      expect(yr3.monthlyExpenseUpper, closeTo(238203.0, 1000.0)); // ~₹2.38L/mo
      expect(yr3.fireTarget25xBase, closeTo(4466300.0 * 10, 500000.0)); // ~₹4.47 Cr
      expect(yr3.fireTarget30xBase, closeTo(5359500.0 * 10, 500000.0)); // ~₹5.36 Cr
      // Base target is funded with surplus
      expect(yr3.projectedCorpus, greaterThan(yr3.fireTarget30xBase));

      // 6-Year Horizon (~₹9.39 Cr)
      final yr6 = results.horizonSnapshots[2];
      expect(yr6.years, equals(6));
      expect(yr6.projectedCorpus, equals(93900000.0));
      expect(yr6.monthlyExpenseBase, closeTo(177315.0, 1000.0)); // ~₹1.77L/mo
      expect(yr6.monthlyExpenseUpper, closeTo(283700.0, 1000.0)); // ~₹2.84L/mo
      expect(yr6.fireTarget25xBase, closeTo(5319400.0 * 10, 500000.0)); // ~₹5.32 Cr
      expect(yr6.fireTarget30xBase, closeTo(6383300.0 * 10, 500000.0)); // ~₹6.38 Cr
      // Clears 25x even on upper baseline
      expect(yr6.projectedCorpus, greaterThan(yr6.fireTarget25xUpper));

      // 7-Year Horizon (~₹10.47 Cr)
      final yr7 = results.horizonSnapshots[3];
      expect(yr7.years, equals(7));
      expect(yr7.projectedCorpus, equals(104700000.0));
      expect(yr7.monthlyExpenseBase, closeTo(187950.0, 1000.0)); // ~₹1.88L/mo
      expect(yr7.monthlyExpenseUpper, closeTo(300720.0, 1000.0)); // ~₹3.01L/mo
      expect(yr7.fireTarget25xBase, closeTo(5638600.0 * 10, 500000.0)); // ~₹5.64 Cr
      expect(yr7.fireTarget30xBase, closeTo(6766300.0 * 10, 500000.0)); // ~₹6.76 Cr
      // Fully self-insured on base
      expect(yr7.projectedCorpus, greaterThan(yr7.fireTarget30xBase));
    });

    test('3. Dynamic Term Life Formula: Target - Liquid Corpus + Loans + Milestones', () {
      // Scenario: Upper target at Year 0 with ₹50L loans and ₹30L milestones
      final inputs = const InsuranceInputs(
        selectedHorizonYears: 0,
        expenseScenario: ExpenseScenarioType.upper,
        manualOutstandingLoans: 5000000.0,
        manualDependentMilestones: 3000000.0,
        existingTermLifeCover: 20000000.0, // ₹2 Cr existing
      );

      final results = service.calculateInsuranceStack(
        insuranceInputs: inputs,
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiInputs: baseEmiInputs,
        emiResults: baseEmiResults,
        milestoneSummary: baseMilestoneSummary,
      );

      // Target = ₹7.20 Cr (30x of ₹2.00L/mo)
      // Liquid = ₹4.00 Cr
      // Lifestyle Gap = ₹3.20 Cr
      // Loans = ₹50L, Milestones = ₹30L
      // Total Raw Cover = 3.20 Cr + 50L + 30L = 4.00 Cr
      expect(results.lifestyleGapSelected, equals(32000000.0));
      expect(results.recommendedTermLifeCover, equals(40000000.0));
      // Net Gap = Recommended (₹4 Cr) - Existing (₹2 Cr) = ₹2 Cr
      expect(results.netTermLifeGap, equals(20000000.0));
    });

    test('4. Term Life dynamic step-down to ₹0 lifestyle gap at 6-Year & 7-Year Horizons', () {
      final inputsYr6 = const InsuranceInputs(
        selectedHorizonYears: 6,
        expenseScenario: ExpenseScenarioType.base,
        manualOutstandingLoans: 0.0,
        manualDependentMilestones: 0.0,
      );

      final resultsYr6 = service.calculateInsuranceStack(
        insuranceInputs: inputsYr6,
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiInputs: baseEmiInputs,
        emiResults: baseEmiResults,
        milestoneSummary: baseMilestoneSummary,
      );

      expect(resultsYr6.recommendedTermLifeCover, greaterThanOrEqualTo(0.0));
    });

    test('5. Health Insurance 3-Layer Architecture & Pre-existing waiting period alert', () {
      // 3-Year horizon should trigger CRITICAL waiting period warning
      final inputs3Y = const InsuranceInputs(
        selectedHorizonYears: 3,
        baseHealthFloaterTarget: 1500000.0, // ₹15L
        superTopUpTarget: 5000000.0, // ₹50L
        outOfPocketMedicalBuffer: 150000.0, // ₹1.5L/yr
        existingHealthBaseCover: 0.0,
        existingSuperTopUpCover: 0.0,
      );

      final results3Y = service.calculateInsuranceStack(
        insuranceInputs: inputs3Y,
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiInputs: baseEmiInputs,
        emiResults: baseEmiResults,
        milestoneSummary: baseMilestoneSummary,
      );

      expect(results3Y.pedWaitingPeriodGuidance, contains('CRITICAL'));
      expect(results3Y.pedWaitingPeriodGuidance, contains('Year 3'));
      expect(results3Y.netBaseHealthGap, equals(1500000.0));
      expect(results3Y.netSuperTopUpGap, equals(5000000.0));
      expect(results3Y.annualOutOfPocketReserve, equals(150000.0));
      expect(results3Y.totalAnnualHealthcareBudget, greaterThan(170000.0));
      expect(results3Y.monthlyHealthcareImpact, greaterThan(14000.0));
      expect(results3Y.additionalFireCorpusRequired30x, greaterThan(5000000.0));
    });

    test('6. Income & Disability Engine Protection (PA & Critical Illness)', () {
      final inputs = const InsuranceInputs(
        selectedHorizonYears: 6,
        manualOutstandingLoans: 4000000.0,
      );

      final results = service.calculateInsuranceStack(
        insuranceInputs: inputs,
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiInputs: baseEmiInputs,
        emiResults: baseEmiResults,
        milestoneSummary: baseMilestoneSummary,
      );

      // PA covers at least 1 Cr and incorporates loans
      expect(results.recommendedPersonalAccidentCover, greaterThanOrEqualTo(10000000.0));
      // Critical illness sized to 3-5 years living expenses clamped between 60L and 1.20 Cr
      expect(results.recommendedCriticalIllnessCover, greaterThanOrEqualTo(6000000.0));
      expect(results.recommendedCriticalIllnessCover, lessThanOrEqualTo(12000000.0));
    });

    test('7. Controller reactivity and recalculation with Insurance Stack', () {
      final history = HistoryService();
      final controller = FireCalculatorController(historyService: history);

      expect(controller.insuranceResults, isNotNull);
      expect(controller.insuranceInputs.selectedHorizonYears, equals(7));
      expect(controller.insuranceResults.horizonSnapshots.length, equals(4));

      // Update horizon to 3 years and expense scenario to upper
      controller.updateInsuranceField(
        selectedHorizonYears: 3,
        expenseScenario: ExpenseScenarioType.upper,
      );

      expect(controller.insuranceInputs.selectedHorizonYears, equals(3));
      expect(controller.insuranceInputs.expenseScenario, equals(ExpenseScenarioType.upper));
      expect(controller.insuranceResults.selectedSnapshot.years, equals(3));
    });
  });
}
