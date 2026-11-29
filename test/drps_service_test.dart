import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fire_calculator/controllers/fire_calculator_controller.dart';
import 'package:fire_calculator/models/drps_models.dart';
import 'package:fire_calculator/models/fire_inputs.dart';
import 'package:fire_calculator/models/fire_results.dart';
import 'package:fire_calculator/models/liabilities_emi_models.dart';
import 'package:fire_calculator/models/milestone_expense_models.dart';
import 'package:fire_calculator/models/physical_assets_models.dart';
import 'package:fire_calculator/services/drps_service.dart';
import 'package:fire_calculator/services/fire_calculator_service.dart';
import 'package:fire_calculator/services/history_service.dart';
import 'package:fire_calculator/services/liabilities_emi_service.dart';
import 'package:fire_calculator/services/physical_assets_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DRPS (Desi Retirement Preparedness Score) Service Tests', () {
    late FireInputs baseFireInputs;
    late FireResults baseFireResults;
    late LiabilitiesEmiResults baseEmiResults;
    late PhysicalAssetsResults basePhysicalResults;
    late MilestoneExpensesSummary baseMilestoneSummary;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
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
      baseEmiResults = LiabilitiesEmiService.calculate(
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiInputs: const LiabilitiesEmiInputs(),
      );
      basePhysicalResults = PhysicalAssetsService.calculate(
        inputs: const PhysicalAssetsInputs(),
        targetYears: 6.0,
      );
      baseMilestoneSummary = const MilestoneExpensesSummary();
    });

    test('1. Perfect 100-point score reaches Fortress tier', () {
      // Annual expenses: 125,000 * 1.06^6 * 12 ~= 21,27,787
      // 30x = 6.38 Cr
      // Projected corpus at Yr 6 is ~9.39 Cr -> easily > 30x (+30 pts)
      // 3-Year debt buffer target = ~63.8L -> set manual debt buffer to 70L (+20 pts)
      // All healthcare, debt, longevity, and estate toggles enabled (+50 pts) -> 100 pts
      const drpsInputs = DrpsInputs(
        manualRingFencedGoals: 0,
        manualDebtBucketBalance: 7000000, // 70L
        hasIndependentHealthCover: true,
        hasSuperTopUp25L: true,
        hasDedicatedMedicalBuffer: true,
        hasRingFencedMilestones: true,
        hasSpousalLongevityModeled: true,
        hasUpdatedNominationsAndWill: true,
        hasPostFirePurposePlan: true,
      );

      final results = DrpsService.calculate(
        drpsInputs: drpsInputs,
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );

      expect(results.pillar1Score, 30.0);
      expect(results.pillar2Score, 20.0);
      expect(results.pillar3Score, 20.0);
      expect(results.pillar4Score, 10.0);
      expect(results.pillar5Score, 10.0);
      expect(results.pillar6Score, 10.0);
      expect(results.totalScore, 100.0);
      expect(results.tier, DrpsTier.fortress);
      expect(results.topRecommendations.isEmpty, true);
    });

    test('2. Pillar 1: Net Unencumbered Corpus SWR scoring tiers', () {
      final double annualExp = baseFireResults.futureAnnualExpenses;

      // Case A: Net Corpus >= 30x -> 30 pts
      var rA = DrpsService.calculate(
        drpsInputs: const DrpsInputs(manualRingFencedGoals: 0),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(rA.pillar1Score, 30.0);

      // Case B: Ring-fence corpus so Net is between 25x and 30x -> 22 pts
      // Let's set manual ring-fenced so netCorpus = 27x annualExp
      final double ringFenceFor27x = baseFireResults.totalProjectedCorpus - (27.0 * annualExp);
      var rB = DrpsService.calculate(
        drpsInputs: DrpsInputs(manualRingFencedGoals: ringFenceFor27x),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(rB.pillar1Score, 22.0);

      // Case C: Ring-fence corpus so Net is between 20x and 25x -> 12 pts
      final double ringFenceFor22x = baseFireResults.totalProjectedCorpus - (22.0 * annualExp);
      var rC = DrpsService.calculate(
        drpsInputs: DrpsInputs(manualRingFencedGoals: ringFenceFor22x),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(rC.pillar1Score, 12.0);

      // Case D: Ring-fence corpus so Net is 10x (< 20x) -> proportional (6.0 pts)
      final double ringFenceFor10x = baseFireResults.totalProjectedCorpus - (10.0 * annualExp);
      var rD = DrpsService.calculate(
        drpsInputs: DrpsInputs(manualRingFencedGoals: ringFenceFor10x),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(rD.pillar1Score, 6.0);
    });

    test('3. Pillar 2: Sequence-of-Returns Debt Bucket duration scoring', () {
      final double annualExp = baseFireResults.futureAnnualExpenses;

      // Case A: >= 3.0 yrs -> 20 pts
      var rA = DrpsService.calculate(
        drpsInputs: DrpsInputs(manualDebtBucketBalance: annualExp * 3.2),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(rA.pillar2Score, 20.0);
      expect(rA.yearsCovered, 3.2);
      expect(rA.debtBucketShortfall, 0.0);

      // Case B: 1.5 <= yrs < 3.0 -> 12 pts
      var rB = DrpsService.calculate(
        drpsInputs: DrpsInputs(manualDebtBucketBalance: annualExp * 2.0),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(rB.pillar2Score, 12.0);
      expect(rB.debtBucketShortfall, closeTo(annualExp * 1.0, 1.0));

      // Case C: 0 < yrs < 1.5 -> 5 pts
      var rC = DrpsService.calculate(
        drpsInputs: DrpsInputs(manualDebtBucketBalance: annualExp * 0.8),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(rC.pillar2Score, 5.0);

      // Case D: 0 yrs -> 0 pts
      var rD = DrpsService.calculate(
        drpsInputs: const DrpsInputs(manualDebtBucketBalance: 0),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(rD.pillar2Score, 0.0);
    });

    test('4. Pillar 3: Three-layer healthcare defense combinations', () {
      // Only base floater (+8)
      var r1 = DrpsService.calculate(
        drpsInputs: const DrpsInputs(
          hasIndependentHealthCover: true,
          hasSuperTopUp25L: false,
          hasDedicatedMedicalBuffer: false,
        ),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(r1.pillar3Score, 8.0);

      // Floater (+8) and Super Top-Up (+6) -> 14.0
      var r2 = DrpsService.calculate(
        drpsInputs: const DrpsInputs(
          hasIndependentHealthCover: true,
          hasSuperTopUp25L: true,
          hasDedicatedMedicalBuffer: false,
        ),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(r2.pillar3Score, 14.0);

      // All three (+8 +6 +6) -> 20.0
      var r3 = DrpsService.calculate(
        drpsInputs: const DrpsInputs(
          hasIndependentHealthCover: true,
          hasSuperTopUp25L: true,
          hasDedicatedMedicalBuffer: true,
        ),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(r3.pillar3Score, 20.0);
    });

    test('5. Pillar 4: Post-FIRE EMI overhang detection', () {
      // Zero post-FIRE EMIs -> Auto-award 5 pts + 5 pts milestone toggle = 10 pts
      var rZeroEmi = DrpsService.calculate(
        drpsInputs: const DrpsInputs(hasRingFencedMilestones: true),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(rZeroEmi.pillar4Score, 10.0);
      expect(rZeroEmi.hasZeroPostFireEmis, true);

      // Active post-FIRE loan (96 months total, 72 months to retirement -> 24 months overhang)
      final emiOverhang = LiabilitiesEmiService.calculate(
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiInputs: const LiabilitiesEmiInputs(
          homeLoanEmi: 45000,
          remainingEmiMonths: 96,
        ),
      );

      var rWithEmi = DrpsService.calculate(
        drpsInputs: const DrpsInputs(hasRingFencedMilestones: true),
        fireInputs: baseFireInputs,
        fireResults: baseFireResults,
        emiResults: emiOverhang,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );
      expect(rWithEmi.pillar4Score, 5.0); // 0 for debt overhang, 5 for milestones
      expect(rWithEmi.hasZeroPostFireEmis, false);
      expect(rWithEmi.postFireEmiMonths, 24);
    });

    test('6. Dynamic recommendations surface top 3 prioritized action items', () {
      // Unprepared scenario: no independent health, zero debt bucket, low inflation
      const lowInflationInputs = FireInputs(
        currentMonthlyExpenses: 125000.0,
        expectedInflationRate: 0.04, // 4% < 6%
        targetYears: 3.0,
      );
      final lowInfResults = FireCalculatorService.calculate(lowInflationInputs);

      final results = DrpsService.calculate(
        drpsInputs: const DrpsInputs(
          manualRingFencedGoals: 0,
          manualDebtBucketBalance: 0,
          hasIndependentHealthCover: false,
          hasSuperTopUp25L: false,
          hasDedicatedMedicalBuffer: false,
          hasRingFencedMilestones: false,
          hasSpousalLongevityModeled: false,
          hasUpdatedNominationsAndWill: false,
          hasPostFirePurposePlan: false,
        ),
        fireInputs: lowInflationInputs,
        fireResults: lowInfResults,
        emiResults: baseEmiResults,
        physicalResults: basePhysicalResults,
        milestoneSummary: baseMilestoneSummary,
      );

      expect(results.topRecommendations.length, 3);
      // P1 Priority recommendations must appear first
      expect(results.topRecommendations.first.priority, 1);
      expect(results.topRecommendations.any((rec) => rec.title.contains('Health Floater')), true);
    });

    test('7. Controller reactivity: updateDrpsField triggers recalculation and notification', () async {
      final historyService = HistoryService();
      await historyService.loadHistory();
      final controller = FireCalculatorController(historyService: historyService);

      bool notified = false;
      controller.addListener(() {
        notified = true;
      });

      expect(controller.drpsResults, isNotNull);
      final initialScore = controller.drpsResults.totalScore;

      // Toggle nominations to true -> should add 5 points
      controller.updateDrpsField(hasUpdatedNominationsAndWill: true);

      expect(notified, true);
      expect(controller.drpsResults.pillar6Score, 10.0);
      expect(controller.drpsResults.totalScore, initialScore + 5.0);
    });
  });
}
