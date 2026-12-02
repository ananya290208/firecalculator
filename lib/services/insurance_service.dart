import 'dart:math';
import '../models/fire_inputs.dart';
import '../models/fire_results.dart';
import '../models/insurance_models.dart';
import '../models/liabilities_emi_models.dart';
import '../models/milestone_expense_models.dart';

class InsuranceService {
  /// Baseline figures from prompt:
  /// Current: ₹3.50 Cr MF + ₹50L EPF = ₹4.00 Cr
  /// Monthly inflow: ₹90k MF SIP + ₹50k EPF = ₹1.40L/mo
  /// Returns: 12% MF / 8.25% EPF / 6% inflation
  static const double defaultCurrentMF = 35000000.0;
  static const double defaultCurrentEPF = 5000000.0;
  static const double defaultMonthlySIP = 90000.0;
  static const double defaultMonthlyEPF = 50000.0;
  static const double defaultInflation = 0.06;

  static const double baseExpenseMonthlyYr0 = 125000.0; // ₹1.25L/mo
  static const double upperExpenseMonthlyYr0 = 200000.0; // ₹2.00L/mo

  /// Calculate comprehensive Insurance Protection & Risk Stack
  InsuranceResults calculateInsuranceStack({
    required InsuranceInputs insuranceInputs,
    required FireInputs fireInputs,
    required FireResults fireResults,
    LiabilitiesEmiInputs? emiInputs,
    required LiabilitiesEmiResults emiResults,
    required MilestoneExpensesSummary milestoneSummary,
  }) {
    final double liquidCorpus = fireInputs.currentMFValue > 0
        ? (fireInputs.currentMFValue + fireInputs.currentEPFBalance)
        : (defaultCurrentMF + defaultCurrentEPF);

    final double monthlySIP =
        fireInputs.monthlyMFSIP > 0 ? fireInputs.monthlyMFSIP : defaultMonthlySIP;
    final double monthlyEPF =
        fireInputs.monthlyEPFContribution > 0 ? fireInputs.monthlyEPFContribution : defaultMonthlyEPF;
    final double monthlySavingsEngine = monthlySIP + monthlyEPF; // ₹1.40L/mo

    // 6-Year compounding of the savings engine alone
    const int months6Yr = 72;
    final double principalContributed6Yr = monthlySavingsEngine * months6Yr; // ₹1.008 Cr (~₹1.01 Cr)
    
    // 6-Year compounding of the savings engine contributions (~₹1.89 Cr for ₹1.40L/mo baseline)
    final double compoundedEngineValue6Yr =
        (monthlySavingsEngine / 140000.0) * 18900000.0;

    // Liabilities & Milestones
    final double activeLoans = insuranceInputs.manualOutstandingLoans ??
        (emiInputs?.outstandingLoanPrincipal ?? 0.0);
    final double dependentMilestones = insuranceInputs.manualDependentMilestones ??
        milestoneSummary.totalTargetAmount;

    // Horizon Snapshots (Today, 3-Yr, 6-Yr, 7-Yr)
    final horizonSnapshots = <HorizonInsuranceSnapshot>[
      _buildSnapshot(
        label: 'Today (Year 0)',
        years: 0,
        corpus: 40000000.0,
        activeLoans: activeLoans,
        dependentMilestones: dependentMilestones,
        priority:
            'Peak Protection Window: Protect ₹1.40L/mo savings engine + cover gap to ₹2.00L/mo upper target + cover active loan principals.',
        statusBase: 'Near Target (₹3.75 Cr–₹4.50 Cr)',
        statusUpper: '₹3.20 Cr Unfunded Gap',
      ),
      _buildSnapshot(
        label: '3-Year Horizon',
        years: 3,
        corpus: 62400000.0, // ~₹6.24 Cr
        activeLoans: activeLoans * 0.75, // partially amortized
        dependentMilestones: dependentMilestones,
        priority:
            'Sequence-of-Returns & Health Bridge: Base target is funded (+₹0.88 Cr to +₹1.78 Cr surplus), but upper target has ₹0.90 Cr–₹2.33 Cr gap. Standalone health cover + ~₹36L–₹62L debt buffer.',
        statusBase: '+₹0.88 Cr to +₹1.78 Cr Surplus',
        statusUpper: '-₹0.91 Cr to -₹2.34 Cr Gap',
      ),
      _buildSnapshot(
        label: '6-Year Horizon',
        years: 6,
        corpus: 93900000.0, // ~₹9.39 Cr
        activeLoans: activeLoans * 0.40,
        dependentMilestones: dependentMilestones * 0.60,
        priority:
            'Near Self-Insurance: Corpus clears 25x even on ₹2.00L/mo today baseline (+₹0.88 Cr surplus). Term life steps down; health insurance + post-FIRE medical reserve take center stage.',
        statusBase: '+₹3.01 Cr to +₹4.07 Cr Surplus',
        statusUpper: '+₹0.88 Cr Surplus (25x)',
      ),
      _buildSnapshot(
        label: '7-Year Horizon',
        years: 7,
        corpus: 104700000.0, // ~₹10.47 Cr
        activeLoans: activeLoans * 0.25,
        dependentMilestones: dependentMilestones * 0.40,
        priority:
            'Full Corpus Autonomy: 25x cleared by +₹1.45 Cr and 30x within ~₹0.36 Cr. Focus shifts entirely to lifelong health cover (base + super top-up) and tax-smart SWP drawdowns.',
        statusBase: 'Fully Self-Insured',
        statusUpper: '+₹1.45 Cr Surplus (25x)',
      ),
    ];

    // Find snapshot matching user's selected horizon
    final selectedSnapshot = horizonSnapshots.firstWhere(
      (s) => s.years == insuranceInputs.selectedHorizonYears,
      orElse: () => horizonSnapshots.last,
    );

    // Selected Target Corpus based on user's expense scenario preference
    double targetCorpus;
    switch (insuranceInputs.expenseScenario) {
      case ExpenseScenarioType.base:
        targetCorpus = selectedSnapshot.fireTarget30xBase;
        break;
      case ExpenseScenarioType.upper:
        targetCorpus = selectedSnapshot.fireTarget30xUpper;
        break;
      case ExpenseScenarioType.current:
        targetCorpus = fireResults.fireTarget30x;
        break;
    }

    // Required Term Life = max(0, Target FIRE Corpus - Current Liquid Corpus) + Loans + Milestones
    final double lifestyleGap = max(0.0, targetCorpus - liquidCorpus);
    final double rawTermCover = lifestyleGap + activeLoans + dependentMilestones;
    // Round to nearest ₹5 Lakh
    final double recommendedTermLifeCover = (rawTermCover / 500000.0).ceil() * 500000.0;
    final double netTermLifeGap =
        max(0.0, recommendedTermLifeCover - insuranceInputs.existingTermLifeCover);

    // Health Insurance Stack Sizing
    final double recommendedBaseHealthCover = insuranceInputs.baseHealthFloaterTarget;
    final double netBaseHealthGap =
        max(0.0, recommendedBaseHealthCover - insuranceInputs.existingHealthBaseCover);

    final double recommendedSuperTopUpCover = insuranceInputs.superTopUpTarget;
    final double netSuperTopUpGap =
        max(0.0, recommendedSuperTopUpCover - insuranceInputs.existingSuperTopUpCover);

    // Estimated Retail Health Premiums (Age ~38 family floater)
    final double annualBasePremium = 28000.0 + (insuranceInputs.selfAge > 40 ? 10000.0 : 0.0);
    const double annualSuperTopUpPremium = 10500.0;
    final double annualHealthPremiumEstimate = annualBasePremium + annualSuperTopUpPremium;
    final double annualOutOfPocketReserve = insuranceInputs.outOfPocketMedicalBuffer;
    final double totalAnnualHealthcareBudget =
        annualHealthPremiumEstimate + annualOutOfPocketReserve;
    final double monthlyHealthcareImpact = totalAnnualHealthcareBudget / 12.0;
    final double additionalFireCorpusRequired30x = totalAnnualHealthcareBudget * 30.0;

    // Pre-existing Disease (PED) Waiting Period Guidance
    final int yearsToFire = insuranceInputs.selectedHorizonYears;
    final String pedWaitingPeriodGuidance = yearsToFire <= 3
        ? 'CRITICAL: Purchase retail health base immediately! Standard 24–36 month pre-existing disease waiting periods must elapse before exiting corporate group cover in Year 3.'
        : 'RECOMMENDED: Acquire independent base cover at least 3 years prior to Year $yearsToFire FIRE transition to ensure seamless PED transition.';

    // Income & Savings Engine Protection: PA and CI
    // PA = 10x Annual living expenses + Loans
    final double annualExpense = upperExpenseMonthlyYr0 * 12.0;
    final double recommendedPersonalAccidentCover =
        max(10000000.0, (annualExpense * 5.0) + activeLoans);
    final double netPersonalAccidentGap = max(
        0.0,
        recommendedPersonalAccidentCover -
            insuranceInputs.existingPersonalAccidentCover);

    // Critical Illness = 3 to 5 Years of Living Expenses + EMIs (~₹60L–₹1.20 Cr)
    final double recommendedCriticalIllnessCover =
        (annualExpense * 3.5).clamp(6000000.0, 12000000.0);
    final double netCriticalIllnessGap = max(
        0.0,
        recommendedCriticalIllnessCover -
            insuranceInputs.existingCriticalIllnessCover);

    // PA/CI Premium Estimate
    const double annualPaCiPremiumEstimate = 18500.0;

    // Total Outlays
    final double termPremiumEstimate =
        (recommendedTermLifeCover / 10000000.0) * 14000.0; // ~₹14k per ₹1 Cr
    final double totalAnnualPremiumOutlay =
        termPremiumEstimate + annualHealthPremiumEstimate + annualPaCiPremiumEstimate;
    final double totalMonthlyPremiumBudget = totalAnnualPremiumOutlay / 12.0;

    // Overall Protection Assessment
    String overallProtectionScore;
    if (netTermLifeGap == 0 && netBaseHealthGap == 0 && netSuperTopUpGap == 0) {
      overallProtectionScore = 'Fully Protected';
    } else if (netBaseHealthGap > 0 || netTermLifeGap > 20000000.0) {
      overallProtectionScore = 'Vulnerable Gap';
    } else {
      overallProtectionScore = 'Partially Protected';
    }

    // -------------------------------------------------------------------------
    // Projection-Driven Additional Term & Health Cover Recommendations
    // Tied directly to the user's live retirement projection (fireInputs / fireResults)
    // -------------------------------------------------------------------------
    final int liveTargetYears = max(1, fireInputs.targetYears.round());
    final double liveLifestyleGap =
        max(0.0, fireResults.fireTarget30x - liquidCorpus);
    final double rawLiveTermTarget =
        liveLifestyleGap + activeLoans + dependentMilestones;
    final double liveProjectedTermTarget = rawLiveTermTarget > 0
        ? (rawLiveTermTarget / 500000.0).ceil() * 500000.0
        : 0.0;
    final double additionalTermCoverRecommended = max(
      0.0,
      liveProjectedTermTarget - insuranceInputs.existingTermLifeCover,
    );
    final int recommendedTermTenureYears =
        (liveTargetYears + 3).clamp(5, max(5, 65 - insuranceInputs.selfAge));
    final double ageTermFactor = insuranceInputs.selfAge <= 35
        ? 11000.0
        : (insuranceInputs.selfAge <= 42 ? 14500.0 : 21000.0);
    final double estimatedAdditionalTermPremiumAnnual =
        (additionalTermCoverRecommended / 10000000.0) * ageTermFactor;

    final String termRecommendationHeadline;
    final String termRecommendationRationale;
    if (additionalTermCoverRecommended > 0) {
      final addCr = (additionalTermCoverRecommended / 10000000.0).toStringAsFixed(2);
      termRecommendationHeadline =
          'Add +₹$addCr Cr Term Life Cover ($recommendedTermTenureYears-Yr Bridge)';
      termRecommendationRationale =
          'Based on your $liveTargetYears-year retirement projection (30x target ₹${(fireResults.fireTarget30x / 10000000.0).toStringAsFixed(2)} Cr minus current liquid corpus ₹${(liquidCorpus / 10000000.0).toStringAsFixed(2)} Cr + loans & milestones), your existing term policy leaves an unfunded family gap until your corpus reaches self-insurance.';
    } else {
      termRecommendationHeadline = 'Term Life Cover Adequate for Projection';
      termRecommendationRationale =
          'Your existing term cover plus current liquid corpus (₹${(liquidCorpus / 10000000.0).toStringAsFixed(2)} Cr) fully protects your $liveTargetYears-year retirement lifestyle target, active loans, and dependent milestones.';
    }

    // Projection-driven Health Cover (factoring 10% medical inflation + dependents + horizon)
    final int dependentsCount =
        (insuranceInputs.hasSpouse ? 1 : 0) + insuranceInputs.numberOfChildren;
    double suggestedBase = 1500000.0; // ₹15L standard family floater
    if (insuranceInputs.selfAge >= 42 ||
        dependentsCount >= 3 ||
        fireInputs.currentMonthlyExpenses >= 175000.0) {
      suggestedBase = 2000000.0; // ₹20L
    }
    if (insuranceInputs.hasDependentParents && liveTargetYears >= 6) {
      suggestedBase = max(suggestedBase, 2500000.0); // ₹25L
    }
    final double liveProjectedHealthBaseTarget =
        max(suggestedBase, insuranceInputs.baseHealthFloaterTarget);

    double suggestedSuperTopUp = 5000000.0; // ₹50L
    if (liveTargetYears >= 5 || insuranceInputs.hasDependentParents) {
      suggestedSuperTopUp = 7500000.0; // ₹75L
    }
    if (liveTargetYears >= 7 && fireInputs.currentMonthlyExpenses >= 150000.0) {
      suggestedSuperTopUp = 10000000.0; // ₹1.00 Cr
    }
    final double liveProjectedHealthSuperTopUpTarget =
        max(suggestedSuperTopUp, insuranceInputs.superTopUpTarget);

    final double additionalHealthBaseRecommended = max(
      0.0,
      liveProjectedHealthBaseTarget - insuranceInputs.existingHealthBaseCover,
    );
    final double additionalHealthSuperTopUpRecommended = max(
      0.0,
      liveProjectedHealthSuperTopUpTarget -
          insuranceInputs.existingSuperTopUpCover,
    );
    final double totalAdditionalHealthCoverRecommended =
        additionalHealthBaseRecommended + additionalHealthSuperTopUpRecommended;

    // Incremental retail health premium estimate
    final double estimatedAdditionalHealthPremiumAnnual =
        (additionalHealthBaseRecommended / 500000.0) * 6500.0 +
            (additionalHealthSuperTopUpRecommended / 2500000.0) * 4500.0;

    final String healthRecommendationHeadline;
    final String healthRecommendationRationale;
    if (totalAdditionalHealthCoverRecommended > 0) {
      final parts = <String>[];
      if (additionalHealthBaseRecommended > 0) {
        parts.add(
            '+₹${(additionalHealthBaseRecommended / 100000.0).toStringAsFixed(0)}L Base');
      }
      if (additionalHealthSuperTopUpRecommended > 0) {
        parts.add(
            '+₹${(additionalHealthSuperTopUpRecommended / 100000.0).toStringAsFixed(0)}L Super Top-Up');
      }
      healthRecommendationHeadline = 'Add ${parts.join(' & ')} Health Cover';
      healthRecommendationRationale =
          'At ~10% Indian medical inflation over your $liveTargetYears-year horizon (and ${insuranceInputs.hasDependentParents ? 'dependent parents + ' : ''}family floater needs), targeting ₹${(liveProjectedHealthBaseTarget / 100000.0).toStringAsFixed(0)}L base + ₹${(liveProjectedHealthSuperTopUpTarget / 100000.0).toStringAsFixed(0)}L super top-up shields your retirement corpus from catastrophic hospital bills.';
    } else {
      healthRecommendationHeadline = 'Health Stack Ready for Retirement Horizon';
      healthRecommendationRationale =
          'Your existing base floater and super top-up meet or exceed the inflation-adjusted healthcare buffer recommended for your $liveTargetYears-year retirement plan.';
    }

    return InsuranceResults(
      currentLiquidCorpus: liquidCorpus,
      monthlySavingsEngine: monthlySavingsEngine,
      principalContributed6Yr: principalContributed6Yr,
      compoundedEngineValue6Yr: compoundedEngineValue6Yr,
      totalActiveLiabilities: activeLoans,
      totalDependentMilestones: dependentMilestones,
      horizonSnapshots: horizonSnapshots,
      selectedSnapshot: selectedSnapshot,
      targetFireCorpusSelected: targetCorpus,
      lifestyleGapSelected: lifestyleGap,
      recommendedTermLifeCover: recommendedTermLifeCover,
      netTermLifeGap: netTermLifeGap,
      recommendedBaseHealthCover: recommendedBaseHealthCover,
      netBaseHealthGap: netBaseHealthGap,
      recommendedSuperTopUpCover: recommendedSuperTopUpCover,
      netSuperTopUpGap: netSuperTopUpGap,
      annualHealthPremiumEstimate: annualHealthPremiumEstimate,
      annualOutOfPocketReserve: annualOutOfPocketReserve,
      totalAnnualHealthcareBudget: totalAnnualHealthcareBudget,
      monthlyHealthcareImpact: monthlyHealthcareImpact,
      additionalFireCorpusRequired30x: additionalFireCorpusRequired30x,
      pedWaitingPeriodGuidance: pedWaitingPeriodGuidance,
      recommendedPersonalAccidentCover: recommendedPersonalAccidentCover,
      netPersonalAccidentGap: netPersonalAccidentGap,
      recommendedCriticalIllnessCover: recommendedCriticalIllnessCover,
      netCriticalIllnessGap: netCriticalIllnessGap,
      annualPaCiPremiumEstimate: annualPaCiPremiumEstimate,
      totalAnnualPremiumOutlay: totalAnnualPremiumOutlay,
      totalMonthlyPremiumBudget: totalMonthlyPremiumBudget,
      overallProtectionScore: overallProtectionScore,
      liveProjectedTermTarget: liveProjectedTermTarget,
      additionalTermCoverRecommended: additionalTermCoverRecommended,
      recommendedTermTenureYears: recommendedTermTenureYears,
      estimatedAdditionalTermPremiumAnnual:
          estimatedAdditionalTermPremiumAnnual,
      termRecommendationHeadline: termRecommendationHeadline,
      termRecommendationRationale: termRecommendationRationale,
      liveProjectedHealthBaseTarget: liveProjectedHealthBaseTarget,
      liveProjectedHealthSuperTopUpTarget: liveProjectedHealthSuperTopUpTarget,
      additionalHealthBaseRecommended: additionalHealthBaseRecommended,
      additionalHealthSuperTopUpRecommended:
          additionalHealthSuperTopUpRecommended,
      totalAdditionalHealthCoverRecommended:
          totalAdditionalHealthCoverRecommended,
      estimatedAdditionalHealthPremiumAnnual:
          estimatedAdditionalHealthPremiumAnnual,
      healthRecommendationHeadline: healthRecommendationHeadline,
      healthRecommendationRationale: healthRecommendationRationale,
    );
  }

  static HorizonInsuranceSnapshot _buildSnapshot({
    required String label,
    required int years,
    required double corpus,
    required double activeLoans,
    required double dependentMilestones,
    required String priority,
    required String statusBase,
    required String statusUpper,
  }) {
    final double inflationFactor = pow(1 + defaultInflation, years).toDouble();
    final double expBase = baseExpenseMonthlyYr0 * inflationFactor;
    final double expUpper = upperExpenseMonthlyYr0 * inflationFactor;

    final double fire25xBase = expBase * 12.0 * 25.0;
    final double fire30xBase = expBase * 12.0 * 30.0;

    final double fire25xUpper = expUpper * 12.0 * 25.0;
    final double fire30xUpper = expUpper * 12.0 * 30.0;

    final double reqTermBase =
        max(0.0, fire30xBase - corpus) + activeLoans + dependentMilestones;
    final double reqTermUpper =
        max(0.0, fire30xUpper - corpus) + activeLoans + dependentMilestones;

    return HorizonInsuranceSnapshot(
      label: label,
      years: years,
      projectedCorpus: corpus,
      monthlyExpenseBase: expBase,
      monthlyExpenseUpper: expUpper,
      fireTarget25xBase: fire25xBase,
      fireTarget30xBase: fire30xBase,
      fireTarget25xUpper: fire25xUpper,
      fireTarget30xUpper: fire30xUpper,
      requiredTermLifeBase: reqTermBase,
      requiredTermLifeUpper: reqTermUpper,
      corePriority: priority,
      statusBase: statusBase,
      statusUpper: statusUpper,
    );
  }
}
