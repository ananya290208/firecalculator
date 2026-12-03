import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/debt_bucket_models.dart';
import '../models/drps_models.dart';
import '../models/fire_inputs.dart';
import '../models/fire_results.dart';
import '../models/insurance_models.dart';
import '../models/liabilities_emi_models.dart';
import '../models/milestone_expense_models.dart';
import '../models/physical_assets_models.dart';

/// Pure calculation & local-persistence service for the 2-step Insurance Planner.
class InsuranceService {
  static const double baseHealthFloaterTarget = 1500000.0; // ₹15,00,000
  static const double superTopUpTarget = 3500000.0; // ₹35,00,000
  static const int disabilityCiMonths = 36;
  static const int medicalLiquidityMonths = 30;
  static const String _storageKey = 'aananya_insurance_planner_v2';

  static const String planningEstimateNote =
      'Planning estimates derived from your FIRE inputs — not live insurer quotes; verify policy terms, waiting periods, and exclusions before purchase.';

  /// Computes Step 1 (Required Cover) and Step 2 (Existing Cover -> Net Gap/Surplus)
  /// directly from live FIRE calculator state.
  InsuranceResults calculate({
    required InsuranceInputs insuranceInputs,
    required FireInputs fireInputs,
    required FireResults fireResults,
    required LiabilitiesEmiInputs emiInputs,
    required LiabilitiesEmiResults emiResults,
    required MilestoneExpensesSummary milestoneSummary,
    DrpsInputs? drpsInputs,
    DebtBucketResults? debtBucketResults,
    PhysicalAssetsResults? physicalAssetsResults,
  }) {
    final int horizonYears = max(1, fireInputs.targetYears.round());
    final double targetFireCorpus = insuranceInputs.use30xTarget
        ? fireResults.fireTarget30x
        : fireResults.fireTarget25x;
    final double currentInvestableCorpus =
        max(0.0, fireInputs.currentMFValue + fireInputs.currentEPFBalance);
    final double projectedCorpus = max(0.0, fireResults.totalProjectedCorpus);

    // Outstanding loan principal: use explicit principal if entered, else derive from active EMIs
    final double outstandingLoanPrincipal =
        emiInputs.outstandingLoanPrincipal > 0
            ? emiInputs.outstandingLoanPrincipal
            : max(0.0, emiInputs.totalMonthlyEmi * emiInputs.remainingEmiMonths);

    // Ring-fenced life goals: prefer explicit DRPS override if set, else milestones total
    final double ringFencedLifeGoals = max(
      0.0,
      drpsInputs?.manualRingFencedGoals ?? milestoneSummary.totalTargetAmount,
    );

    final double futureMonthlyExpenses =
        max(0.0, fireResults.futureMonthlyExpenses);
    final double activeMonthlyEmi = max(0.0, emiInputs.totalMonthlyEmi);
    final double monthlySipAndEpf = max(
      0.0,
      fireInputs.monthlyMFSIP + fireInputs.monthlyEPFContribution,
    );
    final double postFireOverlappingEmiPv =
        max(0.0, emiResults.postRetirementEmiPv);

    // -------------------------------------------------------------------------
    // STEP 1: REQUIRED INSURANCE COVERS (4 EXACT FORMULAS)
    // -------------------------------------------------------------------------

    // 1. Term Life Cover Needed:
    // max(0, Target_FIRE_Corpus - Current_Investable_Corpus) + Total_Outstanding_Loan_Principal + RingFenced_Life_Goals
    final double corpusGapToday =
        max(0.0, targetFireCorpus - currentInvestableCorpus);
    final double requiredTermLifeCover =
        corpusGapToday + outstandingLoanPrincipal + ringFencedLifeGoals;

    final int loanPayoffYears = emiInputs.remainingEmiMonths > 0
        ? (emiInputs.remainingEmiMonths / 12.0).ceil()
        : 0;
    final bool projectedCoversTargetAtHorizon =
        projectedCorpus >= (targetFireCorpus + ringFencedLifeGoals);
    final int stepDownYears = requiredTermLifeCover <= 0
        ? 0
        : max(
            horizonYears,
            projectedCoversTargetAtHorizon ? loanPayoffYears : horizonYears + 2,
          );

    final String termStepDownNote;
    if (requiredTermLifeCover <= 0) {
      termStepDownNote =
          'Self-insured today — current investable corpus already covers your FIRE target, loans & goals.';
    } else if (projectedCoversTargetAtHorizon && loanPayoffYears <= horizonYears) {
      termStepDownNote =
          'Dynamic step-down: cover is only needed until Year $horizonYears when projected corpus + loan payoff closes the gap.';
    } else if (loanPayoffYears > horizonYears) {
      termStepDownNote =
          'Dynamic step-down: maintain cover through Year $stepDownYears until projected corpus & remaining loan tenure ($loanPayoffYears yrs) close the gap.';
    } else {
      termStepDownNote =
          'Dynamic step-down: maintain cover through Year $stepDownYears until projected corpus growth + loan payoff closes the gap.';
    }

    // 2. Health Insurance Needed (Base + Super Top-Up)
    const double requiredHealthBaseCover = baseHealthFloaterTarget;
    const double requiredHealthSuperTopUpCover = superTopUpTarget;

    // 3. Disability & Critical Illness Shield Needed:
    // (Future_Monthly_Expenses + Active_Monthly_EMI + Monthly_MF_SIP + Monthly_EPF) * 36
    final double requiredDisabilityCiCover =
        (futureMonthlyExpenses + activeMonthlyEmi + monthlySipAndEpf) *
            disabilityCiMonths;

    // 4. Post-FIRE EMI & Medical Liquidity Reserve Needed:
    // PV_of_PostFIRE_Overlapping_EMIs + (Future_Monthly_Expenses * 30)
    final double requiredEmiMedicalReserve =
        postFireOverlappingEmiPv +
            (futureMonthlyExpenses * medicalLiquidityMonths);

    // -------------------------------------------------------------------------
    // STEP 2: EXISTING COVERS -> NET GAP / SURPLUS
    // -------------------------------------------------------------------------
    final double linkedBucketAmount = max(
      debtBucketResults?.accumulatedDebtBucket ?? 0.0,
      physicalAssetsResults?.totalCashAndDeposits ?? 0.0,
    );
    final double effectiveLiquidMedicalBuffer =
        insuranceInputs.linkDebtBucketToMedicalBuffer
            ? linkedBucketAmount + insuranceInputs.existingLiquidMedicalBuffer
            : insuranceInputs.existingLiquidMedicalBuffer;

    final gapRows = <InsuranceGapRow>[
      InsuranceGapRow(
        id: 'term_life',
        label: 'Term Life Cover',
        subtitle: insuranceInputs.existingTermLifeCover > 0
            ? 'Ends at ${insuranceInputs.termPolicyEndAgeOrYear}'
            : 'Pure term bridge until corpus closes gap',
        requiredCover: requiredTermLifeCover,
        existingCover: max(0.0, insuranceInputs.existingTermLifeCover),
      ),
      InsuranceGapRow(
        id: 'health_base',
        label: 'Health Base Floater',
        subtitle: insuranceInputs.hasEmployerHealthCover
            ? 'Retail base (employer cover also active)'
            : 'Independent retail family floater',
        requiredCover: requiredHealthBaseCover,
        existingCover: max(0.0, insuranceInputs.existingHealthBaseCover),
      ),
      InsuranceGapRow(
        id: 'health_super_topup',
        label: 'Health Super Top-Up',
        subtitle: 'Aggregate cover matched to ₹15L base deductible',
        requiredCover: requiredHealthSuperTopUpCover,
        existingCover: max(0.0, insuranceInputs.existingSuperTopUpCover),
      ),
      InsuranceGapRow(
        id: 'disability_ci',
        label: 'Disability & Critical Illness (PA + CI)',
        subtitle: '36-month expense, EMI & SIP/EPF protection',
        requiredCover: requiredDisabilityCiCover,
        existingCover: max(0.0, insuranceInputs.existingDisabilityAndCiTotal),
      ),
      InsuranceGapRow(
        id: 'emi_medical_reserve',
        label: 'Post-FIRE EMI & Medical Reserve',
        subtitle: insuranceInputs.linkDebtBucketToMedicalBuffer
            ? 'Linked to 7% debt/arbitrage bucket + manual buffer'
            : 'Manual liquid / debt medical reserve',
        requiredCover: requiredEmiMedicalReserve,
        existingCover: max(0.0, effectiveLiquidMedicalBuffer),
      ),
    ];

    return InsuranceResults(
      horizonYears: horizonYears,
      targetFireCorpus: targetFireCorpus,
      currentInvestableCorpus: currentInvestableCorpus,
      projectedCorpusAtHorizon: projectedCorpus,
      outstandingLoanPrincipal: outstandingLoanPrincipal,
      ringFencedLifeGoals: ringFencedLifeGoals,
      futureMonthlyExpenses: futureMonthlyExpenses,
      activeMonthlyEmi: activeMonthlyEmi,
      monthlySipAndEpf: monthlySipAndEpf,
      postFireOverlappingEmiPv: postFireOverlappingEmiPv,
      remainingLoanMonths: emiInputs.remainingEmiMonths,
      requiredTermLifeCover: requiredTermLifeCover,
      termStepDownNote: termStepDownNote,
      recommendedTermHorizonYears: stepDownYears,
      requiredHealthBaseCover: requiredHealthBaseCover,
      requiredHealthSuperTopUpCover: requiredHealthSuperTopUpCover,
      requiredDisabilityCiCover: requiredDisabilityCiCover,
      requiredEmiMedicalReserve: requiredEmiMedicalReserve,
      effectiveLiquidMedicalBuffer: effectiveLiquidMedicalBuffer,
      gapRows: gapRows,
      termLifeShortfall: gapRows[0].shortfallAmount,
      healthBaseShortfall: gapRows[1].shortfallAmount,
      healthSuperTopUpShortfall: gapRows[2].shortfallAmount,
      disabilityCiShortfall: gapRows[3].shortfallAmount,
      emiMedicalReserveShortfall: gapRows[4].shortfallAmount,
      annualRetailPremiumBudget:
          max(0.0, insuranceInputs.annualRetailInsurancePremium),
      monthlyRetailPremiumImpact:
          max(0.0, insuranceInputs.monthlyRetailPremiumEquivalent),
    );
  }

  /// Persists [inputs] locally via SharedPreferences (Web, iOS, Android, Windows).
  static Future<void> saveInputsLocally(InsuranceInputs inputs) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, inputs.encode());
    } catch (_) {}
  }

  /// Loads persisted [InsuranceInputs] from SharedPreferences, if available.
  static Future<InsuranceInputs?> loadInputsLocally() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return InsuranceInputs.tryDecode(prefs.getString(_storageKey));
    } catch (_) {
      return null;
    }
  }
}
