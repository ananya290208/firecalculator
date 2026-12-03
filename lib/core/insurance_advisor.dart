import 'dart:convert';
import 'dart:math';

/// Pure-Dart FIRE-linked Insurance Needs & Plan Archetype Advisor.
///
/// Intentionally contains ZERO Flutter UI imports so both the `aananya.in`
/// web overview and the cross-platform FIRE app (iOS, Android, Web, Windows)
/// share one deterministic calculation and scoring engine.

enum InsuranceLine {
  termLife,
  healthBase,
  healthSuperTopUp,
  disabilityCriticalIllness,
  assetLiabilityBuffer,
}

extension InsuranceLineMeta on InsuranceLine {
  String get displayName {
    switch (this) {
      case InsuranceLine.termLife:
        return 'Term Life Bridge';
      case InsuranceLine.healthBase:
        return 'Independent Base Health';
      case InsuranceLine.healthSuperTopUp:
        return 'Aggregate Super Top-Up';
      case InsuranceLine.disabilityCriticalIllness:
        return 'Income, SIP & EMI Shield';
      case InsuranceLine.assetLiabilityBuffer:
        return 'Medical & Liquidity Buffer';
    }
  }

  String get shortLabel {
    switch (this) {
      case InsuranceLine.termLife:
        return 'Term Life';
      case InsuranceLine.healthBase:
        return 'Base Health';
      case InsuranceLine.healthSuperTopUp:
        return 'Super Top-Up';
      case InsuranceLine.disabilityCriticalIllness:
        return 'PA + CI';
      case InsuranceLine.assetLiabilityBuffer:
        return 'Liquid Buffer';
    }
  }

  String get storageKey => name;

  static InsuranceLine fromStorageKey(String? raw) {
    return InsuranceLine.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => InsuranceLine.termLife,
    );
  }
}

/// Deterministic, FIRE-linked protection need targets in Indian Rupees (₹).
class InsuranceNeedAssessment {
  final int horizonYears;
  final double inflationRate;
  final double currentCorpusRupees;
  final double targetFireCorpusRupees;
  final double outstandingLoansRupees;
  final double monthlyExpensesRupees;
  final double monthlySipCommitmentsRupees;
  final double monthlyEmiCommitmentsRupees;

  /// Pure term cover bridging the wealth accumulation gap plus debt obligations:
  /// `max(0, targetFireCorpusRupees - currentCorpusRupees) + outstandingLoansRupees`
  final double termLifeGapRupees;

  /// Standalone retail family floater target (default ₹15,00,000).
  final double healthBaseTargetRupees;

  /// Aggregate annual deductible super top-up target (default ₹35,00,000).
  final double superTopUpTargetRupees;

  /// Income/SIP/EMI protection covering ~36 months of living + SIP + EMI commitments.
  final double incomeProtectionTargetRupees;

  /// Liquid / debt / arbitrage medical & shock buffer (~30 months of living expenses).
  final double medicalLiquidityBufferRupees;

  const InsuranceNeedAssessment({
    required this.horizonYears,
    required this.inflationRate,
    required this.currentCorpusRupees,
    required this.targetFireCorpusRupees,
    required this.outstandingLoansRupees,
    required this.monthlyExpensesRupees,
    required this.monthlySipCommitmentsRupees,
    required this.monthlyEmiCommitmentsRupees,
    required this.termLifeGapRupees,
    required this.healthBaseTargetRupees,
    required this.superTopUpTargetRupees,
    required this.incomeProtectionTargetRupees,
    required this.medicalLiquidityBufferRupees,
  });

  double get annualFireExpenseBudgetRupees =>
      max(0.0, monthlyExpensesRupees) * 12.0;

  double get totalHealthStackTargetRupees =>
      healthBaseTargetRupees + superTopUpTargetRupees;

  double get monthlyTotalCommitmentsRupees =>
      max(0.0, monthlyExpensesRupees) +
      max(0.0, monthlySipCommitmentsRupees) +
      max(0.0, monthlyEmiCommitmentsRupees);

  bool get isTermSelfInsured => termLifeGapRupees <= 0.0;

  double targetForLine(InsuranceLine line) {
    switch (line) {
      case InsuranceLine.termLife:
        return termLifeGapRupees;
      case InsuranceLine.healthBase:
        return healthBaseTargetRupees;
      case InsuranceLine.healthSuperTopUp:
        return superTopUpTargetRupees;
      case InsuranceLine.disabilityCriticalIllness:
        return incomeProtectionTargetRupees;
      case InsuranceLine.assetLiabilityBuffer:
        return medicalLiquidityBufferRupees;
    }
  }
}

/// Structured archetype blueprint for each insurance line.
class InsurancePlanTemplate {
  final InsuranceLine line;
  final String title;
  final String archetypeBadge;
  final String timingGuidance;
  final double targetCoverRupees;
  final String rationale;
  final List<String> mustHaveFeatures;
  final List<String> avoidRedFlags;

  const InsurancePlanTemplate({
    required this.line,
    required this.title,
    required this.archetypeBadge,
    required this.timingGuidance,
    required this.targetCoverRupees,
    required this.rationale,
    required this.mustHaveFeatures,
    required this.avoidRedFlags,
  });
}

/// User-entered insurance quote or existing policy entry for local evaluation.
/// Never scraped from external sites; strictly user-supplied figures.
class UserInsuranceQuote {
  final String id;
  final InsuranceLine line;
  final String planLabel;
  final double sumInsuredRupees;
  final double annualPremiumRupees;
  final double deductibleRupees;
  final bool hasRoomRentCap;
  final int waitingPeriodMonths;
  final bool hasCoPay;
  final String notes;
  final String updatedAtIso;

  const UserInsuranceQuote({
    required this.id,
    required this.line,
    required this.planLabel,
    required this.sumInsuredRupees,
    required this.annualPremiumRupees,
    this.deductibleRupees = 0.0,
    this.hasRoomRentCap = false,
    this.waitingPeriodMonths = 24,
    this.hasCoPay = false,
    this.notes = '',
    this.updatedAtIso = '',
  });

  UserInsuranceQuote copyWith({
    String? id,
    InsuranceLine? line,
    String? planLabel,
    double? sumInsuredRupees,
    double? annualPremiumRupees,
    double? deductibleRupees,
    bool? hasRoomRentCap,
    int? waitingPeriodMonths,
    bool? hasCoPay,
    String? notes,
    String? updatedAtIso,
  }) {
    return UserInsuranceQuote(
      id: id ?? this.id,
      line: line ?? this.line,
      planLabel: planLabel ?? this.planLabel,
      sumInsuredRupees: sumInsuredRupees ?? this.sumInsuredRupees,
      annualPremiumRupees: annualPremiumRupees ?? this.annualPremiumRupees,
      deductibleRupees: deductibleRupees ?? this.deductibleRupees,
      hasRoomRentCap: hasRoomRentCap ?? this.hasRoomRentCap,
      waitingPeriodMonths: waitingPeriodMonths ?? this.waitingPeriodMonths,
      hasCoPay: hasCoPay ?? this.hasCoPay,
      notes: notes ?? this.notes,
      updatedAtIso: updatedAtIso ?? this.updatedAtIso,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'line': line.storageKey,
      'planLabel': planLabel,
      'sumInsuredRupees': sumInsuredRupees,
      'annualPremiumRupees': annualPremiumRupees,
      'deductibleRupees': deductibleRupees,
      'hasRoomRentCap': hasRoomRentCap,
      'waitingPeriodMonths': waitingPeriodMonths,
      'hasCoPay': hasCoPay,
      'notes': notes,
      'updatedAtIso': updatedAtIso,
    };
  }

  factory UserInsuranceQuote.fromJson(Map<String, dynamic> json) {
    return UserInsuranceQuote(
      id: (json['id'] as String?) ?? '',
      line: InsuranceLineMeta.fromStorageKey(json['line'] as String?),
      planLabel: (json['planLabel'] as String?) ?? 'Untitled Quote',
      sumInsuredRupees: (json['sumInsuredRupees'] as num?)?.toDouble() ?? 0.0,
      annualPremiumRupees:
          (json['annualPremiumRupees'] as num?)?.toDouble() ?? 0.0,
      deductibleRupees: (json['deductibleRupees'] as num?)?.toDouble() ?? 0.0,
      hasRoomRentCap: (json['hasRoomRentCap'] as bool?) ?? false,
      waitingPeriodMonths: (json['waitingPeriodMonths'] as num?)?.toInt() ?? 24,
      hasCoPay: (json['hasCoPay'] as bool?) ?? false,
      notes: (json['notes'] as String?) ?? '',
      updatedAtIso: (json['updatedAtIso'] as String?) ?? '',
    );
  }

  static String encodeList(List<UserInsuranceQuote> quotes) {
    return jsonEncode(quotes.map((q) => q.toJson()).toList());
  }

  static List<UserInsuranceQuote> decodeList(String raw) {
    if (raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(UserInsuranceQuote.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

/// Deterministic 0–100 local evaluation score for a user-entered quote.
class QuoteScoreResult {
  final int totalScore;
  final String verdict;
  final double targetCoverRupees;
  final double coverFitRatio;
  final int coverFitScore; // max 40
  final bool deductibleAligned;
  final int deductibleScore; // max 20
  final int flagScore; // max 25
  final double annualBudgetImpactPct;
  final int budgetScore; // max 15
  final List<String> positives;
  final List<String> warnings;

  const QuoteScoreResult({
    required this.totalScore,
    required this.verdict,
    required this.targetCoverRupees,
    required this.coverFitRatio,
    required this.coverFitScore,
    required this.deductibleAligned,
    required this.deductibleScore,
    required this.flagScore,
    required this.annualBudgetImpactPct,
    required this.budgetScore,
    required this.positives,
    required this.warnings,
  });
}

/// Snapshot illustrating how a specific FIRE horizon (e.g. 3, 6, or 7 years)
/// shapes the 5 insurance protection archetypes on `aananya.in`.
class HorizonInsuranceSnapshot {
  final int horizonYears;
  final double projectedCorpusRupees;
  final double futureMonthlyExpensesRupees;
  final InsuranceNeedAssessment assessment;

  const HorizonInsuranceSnapshot({
    required this.horizonYears,
    required this.projectedCorpusRupees,
    required this.futureMonthlyExpensesRupees,
    required this.assessment,
  });
}

class InsuranceAdvisorService {
  InsuranceAdvisorService._();

  static const double defaultHealthBaseTargetRupees = 1500000.0; // ₹15L
  static const double defaultSuperTopUpTargetRupees = 3500000.0; // ₹35L
  static const int defaultIncomeProtectionMonths = 36;
  static const int defaultMedicalLiquidityMonths = 30;

  static const String educationalDisclaimer =
      'Educational Planning Notice: Sample benchmarks and user-entered quote '
      'figures are illustrative only. Policy wording, waiting periods, '
      'sub-limits, exclusions, claim settlement terms, and tax rules must be '
      'verified directly with the insurer or a licensed IRDAI advisor before '
      'purchasing or modifying any cover.';

  /// Computes deterministic FIRE-linked protection needs across all 5 lines.
  static InsuranceNeedAssessment assessNeeds({
    required double targetFireCorpusRupees,
    required double currentCorpusRupees,
    required double outstandingLoansRupees,
    required double monthlyExpensesRupees,
    double monthlySipCommitmentsRupees = 0.0,
    double monthlyEmiCommitmentsRupees = 0.0,
    int horizonYears = 6,
    double inflationRate = 0.06,
    double healthBaseTargetRupees = defaultHealthBaseTargetRupees,
    double superTopUpTargetRupees = defaultSuperTopUpTargetRupees,
    int incomeProtectionMonths = defaultIncomeProtectionMonths,
    int medicalLiquidityMonths = defaultMedicalLiquidityMonths,
  }) {
    final safeTarget = max(0.0, targetFireCorpusRupees);
    final safeCurrent = max(0.0, currentCorpusRupees);
    final safeLoans = max(0.0, outstandingLoansRupees);
    final safeExpenses = max(0.0, monthlyExpensesRupees);
    final safeSip = max(0.0, monthlySipCommitmentsRupees);
    final safeEmi = max(0.0, monthlyEmiCommitmentsRupees);

    final double termLifeGapRupees =
        max(0.0, safeTarget - safeCurrent) + safeLoans;

    final double incomeProtectionTargetRupees =
        max(0, incomeProtectionMonths) * (safeExpenses + safeSip + safeEmi);

    final double medicalLiquidityBufferRupees =
        max(0, medicalLiquidityMonths) * safeExpenses;

    return InsuranceNeedAssessment(
      horizonYears: max(1, horizonYears),
      inflationRate: max(0.0, inflationRate),
      currentCorpusRupees: safeCurrent,
      targetFireCorpusRupees: safeTarget,
      outstandingLoansRupees: safeLoans,
      monthlyExpensesRupees: safeExpenses,
      monthlySipCommitmentsRupees: safeSip,
      monthlyEmiCommitmentsRupees: safeEmi,
      termLifeGapRupees: termLifeGapRupees,
      healthBaseTargetRupees: max(0.0, healthBaseTargetRupees),
      superTopUpTargetRupees: max(0.0, superTopUpTargetRupees),
      incomeProtectionTargetRupees: incomeProtectionTargetRupees,
      medicalLiquidityBufferRupees: medicalLiquidityBufferRupees,
    );
  }

  /// Builds the 5 structured insurance plan archetypes synchronized to [need].
  static List<InsurancePlanTemplate> buildPlanArchetypes(
    InsuranceNeedAssessment need,
  ) {
    final int yrs = need.horizonYears;
    final bool selfInsured = need.isTermSelfInsured;

    return [
      InsurancePlanTemplate(
        line: InsuranceLine.termLife,
        title: 'Dynamic Term Life Step-Down',
        archetypeBadge: selfInsured ? 'CORPUS SELF-INSURED' : 'BRIDGE TO FIRE',
        timingGuidance: selfInsured
            ? 'Review / step down redundant term cover'
            : 'Active through Year $yrs (+2 yr safety buffer)',
        targetCoverRupees: need.termLifeGapRupees,
        rationale: selfInsured
            ? 'Your current investable corpus already clears your FIRE target and loan obligations. Keep only minimal cover if specific family commitments remain un-earmarked.'
            : 'Bridges the exact gap between your current liquid corpus and your target FIRE corpus, plus outstanding loans, then steps down as MF + EPF compounding makes your household self-insured.',
        mustHaveFeatures: const [
          'Pure level term plan (or laddered tranches) matching your FIRE runway — no investment mixing',
          'Single lump-sum payout option with clear MWP Act endorsement where applicable',
          'Regular pay mode (avoid paying 5-year limited pay if you plan to drop cover upon reaching FIRE)',
          'Full medical, lifestyle, and occupation disclosures documented upfront',
        ],
        avoidRedFlags: const [
          'Return-of-Premium (TROP), ULIPs, or endowment combos that lock high premiums',
          'Over-insuring to age 85–100 when corpus becomes self-sustaining much earlier',
          'Expensive bundled riders that duplicate standalone accident or health cover',
        ],
      ),
      InsurancePlanTemplate(
        line: InsuranceLine.healthBase,
        title: 'Early Independent Base Health Floater',
        archetypeBadge: 'RETAIL FOUNDATION',
        timingGuidance: 'Acquire 3+ years before exiting corporate cover',
        targetCoverRupees: need.healthBaseTargetRupees,
        rationale:
            'Corporate group mediclaim ends the day you resign or retire early. Establishing a standalone retail family floater early ensures 24–36 month pre-existing disease (PED) waiting clocks finish while still employed.',
        mustHaveFeatures: const [
          'Zero room-rent capping and zero proportionate deduction clauses',
          'No mandatory disease-wise sub-limits or compulsory co-payment',
          'Automatic sum-insured restoration & consumables/non-payable add-on',
          'Lifelong renewability with strong cashless network in your retirement city',
        ],
        avoidRedFlags: const [
          'Relying solely on employer group insurance until the final year before FIRE',
          'Policies with 1%–2% room-rent caps that trigger proportionate bill cuts',
          'Combining senior parents into the same floater (premiums price off oldest member)',
        ],
      ),
      InsurancePlanTemplate(
        line: InsuranceLine.healthSuperTopUp,
        title: 'Aggregate Annual Super Top-Up',
        archetypeBadge: 'CATASTROPHIC SHIELD',
        timingGuidance: 'Match deductible cleanly to Base Health cover',
        targetCoverRupees: need.superTopUpTargetRupees,
        rationale:
            'Layers high-limit protection above your base retail floater at a fraction of base-policy cost, shielding long-term equity compounding from severe metro tertiary hospitalization.',
        mustHaveFeatures: const [
          'True Aggregate Super Top-Up (counts cumulative medical bills across the full policy year)',
          'Deductible aligned directly to your standalone base floater sum insured',
          'Same insurer or seamless cashless coordination with zero room-rent caps',
          'No co-pay or sub-limit traps on high-cost procedures',
        ],
        avoidRedFlags: const [
          'Per-claim regular Top-Up plans (which fail when multiple medium hospitalizations occur in one year)',
          'Deductible set higher than your base health floater, leaving an uncovered out-of-pocket gap',
          'Waiting periods longer than 36 months without portability continuity',
        ],
      ),
      InsurancePlanTemplate(
        line: InsuranceLine.disabilityCriticalIllness,
        title: 'Income, SIP & EMI Continuity Shield',
        archetypeBadge: 'CASHFLOW PROTECTION',
        timingGuidance: 'Critical during active accumulation years (Years 1–$yrs)',
        targetCoverRupees: need.incomeProtectionTargetRupees,
        rationale:
            'Protects ~36 months of household living expenses, ongoing MF SIPs, EPF inflows, and loan EMIs if a major illness or accident temporarily halts earning capacity before you hit financial independence.',
        mustHaveFeatures: const [
          'Standalone Personal Accident cover with Permanent Total/Partial Disability & Temporary Total Disability weekly benefit',
          'Lump-sum Critical Illness policy covering major cardiac, cancer, stroke, and organ conditions',
          'Benefit paid on diagnosis/disability (independent of actual hospital reimbursement bills)',
          'Clear survival period definition (ideally 14–30 days) and transparent illness definitions',
        ],
        avoidRedFlags: const [
          'Relying only on hospitalization indemnity insurance — it does not pay EMIs, groceries, or SIPs during recovery',
          'Restrictive accidental-death-only policies that omit permanent/temporary disability payouts',
          'Longer than 90-day initial waiting periods or hidden multi-tier severity reductions',
        ],
      ),
      InsurancePlanTemplate(
        line: InsuranceLine.assetLiabilityBuffer,
        title: 'Liquid / Debt Medical & Shock Buffer',
        archetypeBadge: 'SELF-FUNDED LAYER',
        timingGuidance: 'Build steadily before Year $yrs transition',
        targetCoverRupees: need.medicalLiquidityBufferRupees,
        rationale:
            'Maintains ~30 months of living expenses in low-volatility liquid, arbitrage, or short-duration debt instruments to absorb deductibles, OPD/dental bills, claim rejections, and early-retirement sequence-of-returns shocks without forced equity sales.',
        mustHaveFeatures: const [
          'Segregated in liquid funds, arbitrage funds, sweep FDs, or ultra-short debt — never equity',
          'Instant T+1 redemption liquidity accessible by both spouses/joint holders',
          'Sized to absorb insurance deductibles, non-payable hospital consumables, and rising post-FIRE premiums',
          'Annual top-up aligned to inflation so real purchasing power stays intact',
        ],
        avoidRedFlags: const [
          'Holding emergency/medical reserves in volatile mid-cap/small-cap mutual funds or illiquid property',
          'Forgetting to budget escalating senior-age health renewal premiums inside FIRE expenses',
          'Single-holder accounts without joint survivor mandate or updated nominations',
        ],
      ),
    ];
  }

  /// Scores a user-entered [quote] locally (0–100) against the live FIRE [need].
  static QuoteScoreResult scoreQuote({
    required UserInsuranceQuote quote,
    required InsuranceNeedAssessment need,
  }) {
    final double target = need.targetForLine(quote.line);
    final positives = <String>[];
    final warnings = <String>[];

    // 1. Target Cover Fit (Max 40 pts)
    double coverRatio = 1.0;
    int coverFitScore = 40;
    if (target <= 0.0) {
      // e.g. Term Life when already self-insured
      coverRatio = quote.sumInsuredRupees > 0 ? 1.0 : 1.0;
      if (quote.line == InsuranceLine.termLife && quote.annualPremiumRupees > 0) {
        coverFitScore = 30;
        warnings.add(
          'Your corpus already covers your FIRE target + loans; verify whether paid term cover is still needed.',
        );
      } else {
        coverFitScore = 40;
        positives.add('Target requirement is already met by your current corpus.');
      }
    } else {
      coverRatio = quote.sumInsuredRupees / target;
      if (coverRatio >= 0.95) {
        coverFitScore = 40;
        positives.add(
          'Sum insured meets ${(coverRatio * 100).round()}% of your FIRE-linked target.',
        );
      } else if (coverRatio >= 0.75) {
        coverFitScore = 30;
        warnings.add(
          'Covers ${(coverRatio * 100).round()}% of target — consider closing the remaining cover gap.',
        );
      } else if (coverRatio >= 0.50) {
        coverFitScore = 18;
        warnings.add(
          'Only ${(coverRatio * 100).round()}% of target cover — meaningful protection shortfall.',
        );
      } else {
        coverFitScore = (coverRatio * 36.0).round().clamp(0, 17);
        warnings.add(
          'Substantial under-insurance (${(coverRatio * 100).round()}% of target).',
        );
      }
    }

    // 2. Deductible Alignment (Max 20 pts)
    bool deductibleAligned = true;
    int deductibleScore = 20;
    if (quote.line == InsuranceLine.healthSuperTopUp) {
      final double baseTarget = need.healthBaseTargetRupees;
      if (quote.deductibleRupees <= 0) {
        deductibleAligned = false;
        deductibleScore = 8;
        warnings.add(
          'Enter the Super Top-Up aggregate deductible to verify alignment with your Base Health floater.',
        );
      } else if (quote.deductibleRupees <= baseTarget * 1.05 &&
          quote.deductibleRupees >= baseTarget * 0.5) {
        deductibleAligned = true;
        deductibleScore = 20;
        positives.add(
          'Aggregate deductible aligns cleanly with your Base Health floater threshold.',
        );
      } else if (quote.deductibleRupees > baseTarget * 1.05) {
        deductibleAligned = false;
        deductibleScore = 6;
        warnings.add(
          'Deductible exceeds your Base Health target — creates an uncovered out-of-pocket gap.',
        );
      } else {
        deductibleAligned = true;
        deductibleScore = 16;
        positives.add(
          'Low deductible overlaps with Base Health (safe, though slightly higher premium).',
        );
      }
    } else if (quote.line == InsuranceLine.healthBase &&
        quote.deductibleRupees > 0) {
      deductibleAligned = false;
      deductibleScore = 12;
      warnings.add(
        'Base health policy carries a deductible — ensure your liquid medical buffer absorbs it.',
      );
    } else {
      positives.add('No deductible mismatch for this protection line.');
    }

    // 3. Policy Quality & Red Flags (Max 25 pts)
    int flagScore = 25;
    final bool isHealthLine = quote.line == InsuranceLine.healthBase ||
        quote.line == InsuranceLine.healthSuperTopUp;
    if (isHealthLine) {
      if (quote.hasRoomRentCap) {
        flagScore -= 12;
        warnings.add(
          'Room-rent cap flagged — can trigger proportionate deductions across the entire hospital bill.',
        );
      } else {
        positives.add('Zero room-rent cap confirmed.');
      }

      if (quote.hasCoPay) {
        flagScore -= 7;
        warnings.add(
          'Co-payment clause flagged — forces out-of-pocket sharing on every claim.',
        );
      }

      if (quote.waitingPeriodMonths > 36) {
        flagScore -= 6;
        warnings.add(
          'Waiting period (${quote.waitingPeriodMonths} months) exceeds the standard 36-month window.',
        );
      } else if (quote.waitingPeriodMonths <= 24) {
        positives.add(
          'Short waiting period (${quote.waitingPeriodMonths} months) finishes well before FIRE.',
        );
      }
    } else {
      if (quote.hasCoPay) {
        flagScore -= 6;
        warnings.add('Co-pay/sharing clause flagged — review payout terms carefully.');
      }
      if (quote.line == InsuranceLine.disabilityCriticalIllness &&
          quote.waitingPeriodMonths > 6) {
        // Initial waiting period > 90–180 days is unusual for PA/CI
        flagScore -= 4;
        warnings.add(
          'Verify initial waiting / survival period (${quote.waitingPeriodMonths} months entered).',
        );
      }
    }
    flagScore = flagScore.clamp(0, 25);

    // 4. Annual FIRE Expense Budget Impact (Max 15 pts)
    final double annualBudget = need.annualFireExpenseBudgetRupees;
    final double budgetPct = annualBudget > 0
        ? (quote.annualPremiumRupees / annualBudget) * 100.0
        : 0.0;

    int budgetScore = 15;
    if (quote.line == InsuranceLine.assetLiabilityBuffer) {
      // Liquid buffer is a reserve, not a recurring premium
      budgetScore = 15;
    } else if (budgetPct <= 2.5) {
      budgetScore = 15;
      positives.add(
        'Efficient annual outlay (${budgetPct.toStringAsFixed(1)}% of annual living expenses).',
      );
    } else if (budgetPct <= 5.0) {
      budgetScore = 11;
      positives.add(
        'Manageable budget impact (${budgetPct.toStringAsFixed(1)}% of annual living expenses).',
      );
    } else if (budgetPct <= 8.0) {
      budgetScore = 6;
      warnings.add(
        'Elevated premium (${budgetPct.toStringAsFixed(1)}% of annual living expenses) — compare pure/unbundled alternatives.',
      );
    } else {
      budgetScore = 2;
      warnings.add(
        'High FIRE budget drag (${budgetPct.toStringAsFixed(1)}% of annual living expenses) — verify no bundled investment/return-of-premium features.',
      );
    }

    final int total =
        (coverFitScore + deductibleScore + flagScore + budgetScore)
            .clamp(0, 100);

    final String verdict = total >= 80
        ? 'Strong Fit'
        : (total >= 60 ? 'Moderate Fit' : 'Review Flags');

    return QuoteScoreResult(
      totalScore: total,
      verdict: verdict,
      targetCoverRupees: target,
      coverFitRatio: coverRatio,
      coverFitScore: coverFitScore,
      deductibleAligned: deductibleAligned,
      deductibleScore: deductibleScore,
      flagScore: flagScore,
      annualBudgetImpactPct: double.parse(budgetPct.toStringAsFixed(2)),
      budgetScore: budgetScore,
      positives: positives,
      warnings: warnings,
    );
  }

  /// Generates deterministic 3 / 6 / 7-year FIRE horizon snapshots for `aananya.in`
  /// illustrating how MF/EPF compounding, 6% inflation, and SIP/EMI commitments
  /// drive the 5 insurance archetypes.
  static List<HorizonInsuranceSnapshot> buildHorizonSnapshots({
    List<int> horizons = const [3, 6, 7],
    double currentMonthlyExpenses = 125000.0,
    double inflationRate = 0.06,
    double currentMfValue = 35000000.0,
    double monthlyMfSip = 90000.0,
    double expectedMfReturn = 0.12,
    double currentEpfBalance = 5000000.0,
    double monthlyEpfContribution = 50000.0,
    double expectedEpfReturn = 0.0825,
    double outstandingLoansRupees = 2500000.0,
    double monthlyEmiCommitmentsRupees = 45000.0,
    double swrMultiple = 30.0,
  }) {
    final double currentCorpus = currentMfValue + currentEpfBalance;

    return horizons.map((yrs) {
      final int months = yrs * 12;
      final double mfMonthlyRate = pow(1.0 + expectedMfReturn, 1.0 / 12.0) - 1.0;
      final double epfMonthlyRate = expectedEpfReturn / 12.0;

      final double projMf = currentMfValue * pow(1.0 + mfMonthlyRate, months) +
          (mfMonthlyRate > 0
              ? monthlyMfSip *
                  ((pow(1.0 + mfMonthlyRate, months) - 1.0) / mfMonthlyRate)
              : monthlyMfSip * months);

      final double projEpf =
          currentEpfBalance * pow(1.0 + epfMonthlyRate, months) +
              (epfMonthlyRate > 0
                  ? monthlyEpfContribution *
                      ((pow(1.0 + epfMonthlyRate, months) - 1.0) /
                          epfMonthlyRate)
                  : monthlyEpfContribution * months);

      final double projectedCorpus = projMf + projEpf;
      final double futureMonthlyExp =
          currentMonthlyExpenses * pow(1.0 + inflationRate, yrs);
      final double targetFireCorpus = futureMonthlyExp * 12.0 * swrMultiple;

      final assessment = assessNeeds(
        targetFireCorpusRupees: targetFireCorpus,
        currentCorpusRupees: currentCorpus,
        outstandingLoansRupees: outstandingLoansRupees,
        monthlyExpensesRupees: currentMonthlyExpenses,
        monthlySipCommitmentsRupees: monthlyMfSip + monthlyEpfContribution,
        monthlyEmiCommitmentsRupees: monthlyEmiCommitmentsRupees,
        horizonYears: yrs,
        inflationRate: inflationRate,
      );

      return HorizonInsuranceSnapshot(
        horizonYears: yrs,
        projectedCorpusRupees: projectedCorpus,
        futureMonthlyExpensesRupees: futureMonthlyExp,
        assessment: assessment,
      );
    }).toList();
  }
}
