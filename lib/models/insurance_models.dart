enum ExpenseScenarioType {
  base, // ₹1.25 Lakh / mo baseline
  upper, // ₹2.00 Lakh / mo upper target
  current, // Live monthlyExpenses from controller
}

class InsuranceInputs {
  final int selfAge;
  final int spouseAge;
  final bool hasSpouse;
  final int numberOfChildren;
  final bool hasDependentParents;
  final int selectedHorizonYears; // 3, 6, 7 (or custom)
  final ExpenseScenarioType expenseScenario;

  // Existing Insurance Policies
  final double existingTermLifeCover;
  final double existingHealthBaseCover;
  final double existingSuperTopUpCover;
  final double existingCriticalIllnessCover;
  final double existingPersonalAccidentCover;

  // Overrides / Customizations (null = auto-linked from liabilities & milestones)
  final double? manualOutstandingLoans;
  final double? manualDependentMilestones;
  final double outOfPocketMedicalBuffer; // default ₹1.5L/year
  final double baseHealthFloaterTarget; // default ₹15 Lakh
  final double superTopUpTarget; // default ₹50 Lakh

  const InsuranceInputs({
    this.selfAge = 38,
    this.spouseAge = 35,
    this.hasSpouse = true,
    this.numberOfChildren = 1,
    this.hasDependentParents = true,
    this.selectedHorizonYears = 7,
    this.expenseScenario = ExpenseScenarioType.upper,
    this.existingTermLifeCover = 20000000.0, // ₹2.00 Cr
    this.existingHealthBaseCover = 1000000.0, // ₹10 Lakh
    this.existingSuperTopUpCover = 2500000.0, // ₹25 Lakh
    this.existingCriticalIllnessCover = 2500000.0, // ₹25 Lakh
    this.existingPersonalAccidentCover = 5000000.0, // ₹50 Lakh
    this.manualOutstandingLoans,
    this.manualDependentMilestones,
    this.outOfPocketMedicalBuffer = 150000.0, // ₹1.5 Lakh/year
    this.baseHealthFloaterTarget = 1500000.0, // ₹15 Lakh
    this.superTopUpTarget = 5000000.0, // ₹50 Lakh
  });

  InsuranceInputs copyWith({
    int? selfAge,
    int? spouseAge,
    bool? hasSpouse,
    int? numberOfChildren,
    bool? hasDependentParents,
    int? selectedHorizonYears,
    ExpenseScenarioType? expenseScenario,
    double? existingTermLifeCover,
    double? existingHealthBaseCover,
    double? existingSuperTopUpCover,
    double? existingCriticalIllnessCover,
    double? existingPersonalAccidentCover,
    double? manualOutstandingLoans,
    double? manualDependentMilestones,
    double? outOfPocketMedicalBuffer,
    double? baseHealthFloaterTarget,
    double? superTopUpTarget,
  }) {
    return InsuranceInputs(
      selfAge: selfAge ?? this.selfAge,
      spouseAge: spouseAge ?? this.spouseAge,
      hasSpouse: hasSpouse ?? this.hasSpouse,
      numberOfChildren: numberOfChildren ?? this.numberOfChildren,
      hasDependentParents: hasDependentParents ?? this.hasDependentParents,
      selectedHorizonYears: selectedHorizonYears ?? this.selectedHorizonYears,
      expenseScenario: expenseScenario ?? this.expenseScenario,
      existingTermLifeCover: existingTermLifeCover ?? this.existingTermLifeCover,
      existingHealthBaseCover: existingHealthBaseCover ?? this.existingHealthBaseCover,
      existingSuperTopUpCover: existingSuperTopUpCover ?? this.existingSuperTopUpCover,
      existingCriticalIllnessCover:
          existingCriticalIllnessCover ?? this.existingCriticalIllnessCover,
      existingPersonalAccidentCover:
          existingPersonalAccidentCover ?? this.existingPersonalAccidentCover,
      manualOutstandingLoans: manualOutstandingLoans ?? this.manualOutstandingLoans,
      manualDependentMilestones:
          manualDependentMilestones ?? this.manualDependentMilestones,
      outOfPocketMedicalBuffer:
          outOfPocketMedicalBuffer ?? this.outOfPocketMedicalBuffer,
      baseHealthFloaterTarget:
          baseHealthFloaterTarget ?? this.baseHealthFloaterTarget,
      superTopUpTarget: superTopUpTarget ?? this.superTopUpTarget,
    );
  }
}

class HorizonInsuranceSnapshot {
  final String label;
  final int years;
  final double projectedCorpus;
  final double monthlyExpenseBase;
  final double monthlyExpenseUpper;
  final double fireTarget25xBase;
  final double fireTarget30xBase;
  final double fireTarget25xUpper;
  final double fireTarget30xUpper;
  final double requiredTermLifeBase;
  final double requiredTermLifeUpper;
  final String corePriority;
  final String statusBase;
  final String statusUpper;

  const HorizonInsuranceSnapshot({
    required this.label,
    required this.years,
    required this.projectedCorpus,
    required this.monthlyExpenseBase,
    required this.monthlyExpenseUpper,
    required this.fireTarget25xBase,
    required this.fireTarget30xBase,
    required this.fireTarget25xUpper,
    required this.fireTarget30xUpper,
    required this.requiredTermLifeBase,
    required this.requiredTermLifeUpper,
    required this.corePriority,
    required this.statusBase,
    required this.statusUpper,
  });
}

class InsuranceResults {
  final double currentLiquidCorpus;
  final double monthlySavingsEngine;
  final double principalContributed6Yr;
  final double compoundedEngineValue6Yr;
  final double totalActiveLiabilities;
  final double totalDependentMilestones;

  // Horizon snapshots (Today, 3-Yr, 6-Yr, 7-Yr)
  final List<HorizonInsuranceSnapshot> horizonSnapshots;
  final HorizonInsuranceSnapshot selectedSnapshot;

  // Sizing recommendations
  final double targetFireCorpusSelected;
  final double lifestyleGapSelected;
  final double recommendedTermLifeCover;
  final double netTermLifeGap;

  // Health Insurance Stack
  final double recommendedBaseHealthCover;
  final double netBaseHealthGap;
  final double recommendedSuperTopUpCover;
  final double netSuperTopUpGap;
  final double annualHealthPremiumEstimate;
  final double annualOutOfPocketReserve;
  final double totalAnnualHealthcareBudget;
  final double monthlyHealthcareImpact;
  final double additionalFireCorpusRequired30x;
  final String pedWaitingPeriodGuidance;

  // Income & Savings Engine Protection (PA & CI)
  final double recommendedPersonalAccidentCover;
  final double netPersonalAccidentGap;
  final double recommendedCriticalIllnessCover;
  final double netCriticalIllnessGap;
  final double annualPaCiPremiumEstimate;

  // Total summary
  final double totalAnnualPremiumOutlay;
  final double totalMonthlyPremiumBudget;
  final String overallProtectionScore; // 'Adequate', 'Partially Covered', 'Critical Under-Insurance'

  // Projection-Driven Additional Cover Recommendations (tied directly to live FIRE inputs)
  final double liveProjectedTermTarget;
  final double additionalTermCoverRecommended;
  final int recommendedTermTenureYears;
  final double estimatedAdditionalTermPremiumAnnual;
  final String termRecommendationHeadline;
  final String termRecommendationRationale;

  final double liveProjectedHealthBaseTarget;
  final double liveProjectedHealthSuperTopUpTarget;
  final double additionalHealthBaseRecommended;
  final double additionalHealthSuperTopUpRecommended;
  final double totalAdditionalHealthCoverRecommended;
  final double estimatedAdditionalHealthPremiumAnnual;
  final String healthRecommendationHeadline;
  final String healthRecommendationRationale;

  const InsuranceResults({
    required this.currentLiquidCorpus,
    required this.monthlySavingsEngine,
    required this.principalContributed6Yr,
    required this.compoundedEngineValue6Yr,
    required this.totalActiveLiabilities,
    required this.totalDependentMilestones,
    required this.horizonSnapshots,
    required this.selectedSnapshot,
    required this.targetFireCorpusSelected,
    required this.lifestyleGapSelected,
    required this.recommendedTermLifeCover,
    required this.netTermLifeGap,
    required this.recommendedBaseHealthCover,
    required this.netBaseHealthGap,
    required this.recommendedSuperTopUpCover,
    required this.netSuperTopUpGap,
    required this.annualHealthPremiumEstimate,
    required this.annualOutOfPocketReserve,
    required this.totalAnnualHealthcareBudget,
    required this.monthlyHealthcareImpact,
    required this.additionalFireCorpusRequired30x,
    required this.pedWaitingPeriodGuidance,
    required this.recommendedPersonalAccidentCover,
    required this.netPersonalAccidentGap,
    required this.recommendedCriticalIllnessCover,
    required this.netCriticalIllnessGap,
    required this.annualPaCiPremiumEstimate,
    required this.totalAnnualPremiumOutlay,
    required this.totalMonthlyPremiumBudget,
    required this.overallProtectionScore,
    this.liveProjectedTermTarget = 0.0,
    this.additionalTermCoverRecommended = 0.0,
    this.recommendedTermTenureYears = 10,
    this.estimatedAdditionalTermPremiumAnnual = 0.0,
    this.termRecommendationHeadline = '',
    this.termRecommendationRationale = '',
    this.liveProjectedHealthBaseTarget = 1500000.0,
    this.liveProjectedHealthSuperTopUpTarget = 5000000.0,
    this.additionalHealthBaseRecommended = 0.0,
    this.additionalHealthSuperTopUpRecommended = 0.0,
    this.totalAdditionalHealthCoverRecommended = 0.0,
    this.estimatedAdditionalHealthPremiumAnnual = 0.0,
    this.healthRecommendationHeadline = '',
    this.healthRecommendationRationale = '',
  });
}
