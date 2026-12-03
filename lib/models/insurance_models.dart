import 'dart:convert';

/// User-entered existing insurance covers & preferences for the 2-step
/// Insurance Planner. Persisted locally via SharedPreferences.
class InsuranceInputs {
  /// Whether Step 1 Term Life target uses 30x (3.33% SWR) vs 25x (4.0% SWR).
  final bool use30xTarget;

  // Step 2: Existing Personal Covers
  final double existingTermLifeCover;
  final int termPolicyEndAgeOrYear; // e.g. 60 (age) or 2036 (year)

  final double existingHealthBaseCover;
  final double existingSuperTopUpCover;
  final bool hasEmployerHealthCover;

  final double existingPersonalAccidentCover;
  final double existingCriticalIllnessCover;

  final double existingLiquidMedicalBuffer;
  final bool linkDebtBucketToMedicalBuffer;

  /// Annual retail insurance premiums (₹/yr) & optional toggle to fold
  /// monthly equivalent directly into the FIRE monthly expense baseline.
  final double annualRetailInsurancePremium;
  final bool includePremiumsInFireExpenses;

  const InsuranceInputs({
    this.use30xTarget = true,
    this.existingTermLifeCover = 0.0,
    this.termPolicyEndAgeOrYear = 60,
    this.existingHealthBaseCover = 0.0,
    this.existingSuperTopUpCover = 0.0,
    this.hasEmployerHealthCover = true,
    this.existingPersonalAccidentCover = 0.0,
    this.existingCriticalIllnessCover = 0.0,
    this.existingLiquidMedicalBuffer = 0.0,
    this.linkDebtBucketToMedicalBuffer = true,
    this.annualRetailInsurancePremium = 48000.0,
    this.includePremiumsInFireExpenses = false,
  });

  double get existingDisabilityAndCiTotal =>
      existingPersonalAccidentCover + existingCriticalIllnessCover;

  double get monthlyRetailPremiumEquivalent =>
      annualRetailInsurancePremium / 12.0;

  InsuranceInputs copyWith({
    bool? use30xTarget,
    double? existingTermLifeCover,
    int? termPolicyEndAgeOrYear,
    double? existingHealthBaseCover,
    double? existingSuperTopUpCover,
    bool? hasEmployerHealthCover,
    double? existingPersonalAccidentCover,
    double? existingCriticalIllnessCover,
    double? existingLiquidMedicalBuffer,
    bool? linkDebtBucketToMedicalBuffer,
    double? annualRetailInsurancePremium,
    bool? includePremiumsInFireExpenses,
  }) {
    return InsuranceInputs(
      use30xTarget: use30xTarget ?? this.use30xTarget,
      existingTermLifeCover:
          existingTermLifeCover ?? this.existingTermLifeCover,
      termPolicyEndAgeOrYear:
          termPolicyEndAgeOrYear ?? this.termPolicyEndAgeOrYear,
      existingHealthBaseCover:
          existingHealthBaseCover ?? this.existingHealthBaseCover,
      existingSuperTopUpCover:
          existingSuperTopUpCover ?? this.existingSuperTopUpCover,
      hasEmployerHealthCover:
          hasEmployerHealthCover ?? this.hasEmployerHealthCover,
      existingPersonalAccidentCover:
          existingPersonalAccidentCover ?? this.existingPersonalAccidentCover,
      existingCriticalIllnessCover:
          existingCriticalIllnessCover ?? this.existingCriticalIllnessCover,
      existingLiquidMedicalBuffer:
          existingLiquidMedicalBuffer ?? this.existingLiquidMedicalBuffer,
      linkDebtBucketToMedicalBuffer:
          linkDebtBucketToMedicalBuffer ?? this.linkDebtBucketToMedicalBuffer,
      annualRetailInsurancePremium:
          annualRetailInsurancePremium ?? this.annualRetailInsurancePremium,
      includePremiumsInFireExpenses:
          includePremiumsInFireExpenses ?? this.includePremiumsInFireExpenses,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'use30xTarget': use30xTarget,
      'existingTermLifeCover': existingTermLifeCover,
      'termPolicyEndAgeOrYear': termPolicyEndAgeOrYear,
      'existingHealthBaseCover': existingHealthBaseCover,
      'existingSuperTopUpCover': existingSuperTopUpCover,
      'hasEmployerHealthCover': hasEmployerHealthCover,
      'existingPersonalAccidentCover': existingPersonalAccidentCover,
      'existingCriticalIllnessCover': existingCriticalIllnessCover,
      'existingLiquidMedicalBuffer': existingLiquidMedicalBuffer,
      'linkDebtBucketToMedicalBuffer': linkDebtBucketToMedicalBuffer,
      'annualRetailInsurancePremium': annualRetailInsurancePremium,
      'includePremiumsInFireExpenses': includePremiumsInFireExpenses,
    };
  }

  factory InsuranceInputs.fromJson(Map<String, dynamic> json) {
    return InsuranceInputs(
      use30xTarget: (json['use30xTarget'] as bool?) ?? true,
      existingTermLifeCover:
          (json['existingTermLifeCover'] as num?)?.toDouble() ?? 0.0,
      termPolicyEndAgeOrYear:
          (json['termPolicyEndAgeOrYear'] as num?)?.toInt() ?? 60,
      existingHealthBaseCover:
          (json['existingHealthBaseCover'] as num?)?.toDouble() ?? 0.0,
      existingSuperTopUpCover:
          (json['existingSuperTopUpCover'] as num?)?.toDouble() ?? 0.0,
      hasEmployerHealthCover:
          (json['hasEmployerHealthCover'] as bool?) ?? true,
      existingPersonalAccidentCover:
          (json['existingPersonalAccidentCover'] as num?)?.toDouble() ?? 0.0,
      existingCriticalIllnessCover:
          (json['existingCriticalIllnessCover'] as num?)?.toDouble() ?? 0.0,
      existingLiquidMedicalBuffer:
          (json['existingLiquidMedicalBuffer'] as num?)?.toDouble() ?? 0.0,
      linkDebtBucketToMedicalBuffer:
          (json['linkDebtBucketToMedicalBuffer'] as bool?) ?? true,
      annualRetailInsurancePremium:
          (json['annualRetailInsurancePremium'] as num?)?.toDouble() ?? 48000.0,
      includePremiumsInFireExpenses:
          (json['includePremiumsInFireExpenses'] as bool?) ?? false,
    );
  }

  String encode() => jsonEncode(toJson());

  static InsuranceInputs? tryDecode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return InsuranceInputs.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }
}

/// Single row in Step 2: Required Cover vs Existing Cover -> Net Shortfall / Surplus.
class InsuranceGapRow {
  final String id;
  final String label;
  final String subtitle;
  final double requiredCover;
  final double existingCover;

  const InsuranceGapRow({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.requiredCover,
    required this.existingCover,
  });

  /// Positive means surplus (covered); negative means shortfall.
  double get netSurplusOrShortfall => existingCover - requiredCover;

  /// Positive amount still needed (`0` when covered).
  double get shortfallAmount =>
      requiredCover > existingCover ? requiredCover - existingCover : 0.0;

  /// Positive surplus above requirement (`0` when in shortfall).
  double get surplusAmount =>
      existingCover > requiredCover ? existingCover - requiredCover : 0.0;

  bool get hasShortfall => shortfallAmount > 0.0;
}

/// Complete live output of the 2-step Insurance Planner wired to FIRE state.
class InsuranceResults {
  // Live FIRE context echoed for clarity
  final int horizonYears;
  final double targetFireCorpus;
  final double currentInvestableCorpus;
  final double projectedCorpusAtHorizon;
  final double outstandingLoanPrincipal;
  final double ringFencedLifeGoals;
  final double futureMonthlyExpenses;
  final double activeMonthlyEmi;
  final double monthlySipAndEpf;
  final double postFireOverlappingEmiPv;
  final int remainingLoanMonths;

  // Step 1: 4 Required Insurance Covers
  final double requiredTermLifeCover;
  final String termStepDownNote;
  final int recommendedTermHorizonYears;

  final double requiredHealthBaseCover; // ₹15,00,000
  final double requiredHealthSuperTopUpCover; // ₹35,00,000

  final double requiredDisabilityCiCover;
  final double requiredEmiMedicalReserve;

  // Step 2: Effective Existing Covers & Net Gaps / Surpluses
  final double effectiveLiquidMedicalBuffer;
  final List<InsuranceGapRow> gapRows;

  final double termLifeShortfall;
  final double healthBaseShortfall;
  final double healthSuperTopUpShortfall;
  final double disabilityCiShortfall;
  final double emiMedicalReserveShortfall;

  final double annualRetailPremiumBudget;
  final double monthlyRetailPremiumImpact;

  const InsuranceResults({
    required this.horizonYears,
    required this.targetFireCorpus,
    required this.currentInvestableCorpus,
    required this.projectedCorpusAtHorizon,
    required this.outstandingLoanPrincipal,
    required this.ringFencedLifeGoals,
    required this.futureMonthlyExpenses,
    required this.activeMonthlyEmi,
    required this.monthlySipAndEpf,
    required this.postFireOverlappingEmiPv,
    required this.remainingLoanMonths,
    required this.requiredTermLifeCover,
    required this.termStepDownNote,
    required this.recommendedTermHorizonYears,
    required this.requiredHealthBaseCover,
    required this.requiredHealthSuperTopUpCover,
    required this.requiredDisabilityCiCover,
    required this.requiredEmiMedicalReserve,
    required this.effectiveLiquidMedicalBuffer,
    required this.gapRows,
    required this.termLifeShortfall,
    required this.healthBaseShortfall,
    required this.healthSuperTopUpShortfall,
    required this.disabilityCiShortfall,
    required this.emiMedicalReserveShortfall,
    required this.annualRetailPremiumBudget,
    required this.monthlyRetailPremiumImpact,
  });

  double get requiredHealthTotalCover =>
      requiredHealthBaseCover + requiredHealthSuperTopUpCover;

  double get totalHealthShortfall =>
      healthBaseShortfall + healthSuperTopUpShortfall;

  int get shortfallCount => gapRows.where((r) => r.hasShortfall).length;

  bool get isFullyCovered => shortfallCount == 0;
}
