import 'dart:math';
import 'dart:typed_data';
import 'package:excel/excel.dart' as xl;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../controllers/fire_calculator_controller.dart';
import '../models/drps_models.dart';
import '../models/milestone_expense_models.dart';
import '../utils/currency_formatter.dart';

class RoadmapLifeGoalItem {
  final String name;
  final String categoryLabel;
  final String dueLabel;
  final double yearsRemaining;
  final double targetAmount;
  final bool isBeforeRetirement;
  final double monthlySipNeeded;
  final double compoundedCorpusImpact;

  const RoadmapLifeGoalItem({
    required this.name,
    required this.categoryLabel,
    required this.dueLabel,
    required this.yearsRemaining,
    required this.targetAmount,
    required this.isBeforeRetirement,
    required this.monthlySipNeeded,
    required this.compoundedCorpusImpact,
  });
}

class RoadmapInsuranceRow {
  final String coverType;
  final double existingCover;
  final double targetCover;
  final double additionalNeeded;
  final String note;

  const RoadmapInsuranceRow({
    required this.coverType,
    required this.existingCover,
    required this.targetCover,
    required this.additionalNeeded,
    required this.note,
  });

  bool get hasGap => additionalNeeded > 0;
}

class RoadmapPillarItem {
  final String name;
  final int score;
  final int maxScore;

  const RoadmapPillarItem({
    required this.name,
    required this.score,
    required this.maxScore,
  });
}

class RoadmapPhase {
  final String phaseCode;
  final String timeframe;
  final String title;
  final List<String> actions;

  const RoadmapPhase({
    required this.phaseCode,
    required this.timeframe,
    required this.title,
    required this.actions,
  });
}

class PersonalRoadmap {
  final DateTime generatedAt;
  final String userName;
  final String userEmail;

  // Retirement Projection
  final double targetYears;
  final double currentMonthlyExpenses;
  final double futureMonthlyExpenses;
  final double inflationRate;
  final double currentLiquidCorpus;
  final double totalNetWorthToday;
  final double projectedMfCorpus;
  final double projectedEpfCorpus;
  final double projectedTotalCorpus;
  final double postTaxCorpus;
  final double fireTarget25x;
  final double fireTarget30x;
  final double surplus25x;
  final double surplus30x;
  final double monthlySipEngine;

  // Liabilities, Milestones & Safety Buffer
  final double postRetirementEmiPv;
  final int postRetirementEmiMonths;
  final double activeMonthlyEmi;
  final int remainingEmiMonths;
  final double sipSqueezeCorpusDrag;
  final double totalMilestoneExpenses;
  final double milestoneMonthlySipNeeded;
  final double debtBufferProjected;

  // Life Goals & Liabilities Impact on FIRE Accumulation
  final List<RoadmapLifeGoalItem> preRetirementGoals;
  final List<RoadmapLifeGoalItem> postRetirementGoals;
  final double preRetirementGoalsTotal;
  final double preRetirementGoalsCorpusDrag;
  final double totalAccumulationDrag;
  final double netCorpusAfterGoalsAndLiabilities;
  final double netSurplus30xAfterDrag;
  final double netSurplus25xAfterDrag;
  final double dedicatedGoalsMonthlySip;
  final double extraFireMonthlySipFor30x;
  final double recommendedTotalMonthlySip;
  final List<String> planningAdjustments;

  // Desi Retirement Audit
  final int desiScore;
  final String desiTierTitle;
  final List<RoadmapPillarItem> pillarScores;
  final List<String> topDesiActions;

  // Insurance & Risk Blueprint
  final List<RoadmapInsuranceRow> insuranceRows;
  final double additionalTermCoverNeeded;
  final int recommendedTermTenureYears;
  final double additionalHealthBaseNeeded;
  final double additionalHealthSuperTopUpNeeded;
  final double totalAdditionalHealthNeeded;
  final double totalAnnualPremiumOutlay;
  final String pedGuidance;
  final String termHeadline;
  final String healthHeadline;

  // Phased Execution Plan
  final List<RoadmapPhase> phases;

  const PersonalRoadmap({
    required this.generatedAt,
    required this.userName,
    required this.userEmail,
    required this.targetYears,
    required this.currentMonthlyExpenses,
    required this.futureMonthlyExpenses,
    required this.inflationRate,
    required this.currentLiquidCorpus,
    required this.totalNetWorthToday,
    required this.projectedMfCorpus,
    required this.projectedEpfCorpus,
    required this.projectedTotalCorpus,
    required this.postTaxCorpus,
    required this.fireTarget25x,
    required this.fireTarget30x,
    required this.surplus25x,
    required this.surplus30x,
    required this.monthlySipEngine,
    required this.postRetirementEmiPv,
    required this.postRetirementEmiMonths,
    required this.activeMonthlyEmi,
    required this.remainingEmiMonths,
    required this.sipSqueezeCorpusDrag,
    required this.totalMilestoneExpenses,
    required this.milestoneMonthlySipNeeded,
    required this.debtBufferProjected,
    required this.preRetirementGoals,
    required this.postRetirementGoals,
    required this.preRetirementGoalsTotal,
    required this.preRetirementGoalsCorpusDrag,
    required this.totalAccumulationDrag,
    required this.netCorpusAfterGoalsAndLiabilities,
    required this.netSurplus30xAfterDrag,
    required this.netSurplus25xAfterDrag,
    required this.dedicatedGoalsMonthlySip,
    required this.extraFireMonthlySipFor30x,
    required this.recommendedTotalMonthlySip,
    required this.planningAdjustments,
    required this.desiScore,
    required this.desiTierTitle,
    required this.pillarScores,
    required this.topDesiActions,
    required this.insuranceRows,
    required this.additionalTermCoverNeeded,
    required this.recommendedTermTenureYears,
    required this.additionalHealthBaseNeeded,
    required this.additionalHealthSuperTopUpNeeded,
    required this.totalAdditionalHealthNeeded,
    required this.totalAnnualPremiumOutlay,
    required this.pedGuidance,
    required this.termHeadline,
    required this.healthHeadline,
    required this.phases,
  });
}

/// Pure Dart generator for the personalized One-Pager Retirement & Protection Roadmap.
class RoadmapService {
  RoadmapService._();

  static PersonalRoadmap generate({
    required FireCalculatorController controller,
    String? userName,
    String? userEmail,
  }) {
    final inputs = controller.inputs;
    final results = controller.results;
    final dash = controller.dashboardSummary;
    final emiInputs = controller.emiInputs;
    final emi = controller.emiResults;
    final insInputs = controller.insuranceInputs;
    final ins = controller.insuranceResults;
    final drps = controller.drpsResults;
    final drpsIn = controller.drpsInputs;
    final debtBucket = controller.debtBucketResults;
    final milestoneGoals = controller.milestoneGoals;

    final int yrs = max(1, inputs.targetYears.round());
    final String resolvedName =
        (userName != null && userName.trim().isNotEmpty) ? userName.trim() : 'Household Member';
    final String resolvedEmail = userEmail?.trim() ?? '';

    // -------------------------------------------------------------------------
    // LIFE GOALS & LIABILITIES IMPACT ON FIRE ACCUMULATION
    // -------------------------------------------------------------------------
    final double mfAnnualRate =
        inputs.expectedMFReturn > 0 ? inputs.expectedMFReturn : 0.12;
    final double mfMonthlyRate = pow(1.0 + mfAnnualRate, 1.0 / 12.0) - 1.0;

    double sipNeededForTarget(double target, int months) {
      if (target <= 0) return 0.0;
      if (months <= 0) return target;
      if (mfMonthlyRate <= 0) return target / months;
      final double factor =
          (pow(1.0 + mfMonthlyRate, months) - 1.0) / mfMonthlyRate;
      return factor > 0 ? target / factor : target / months;
    }

    final preRetirementGoals = <RoadmapLifeGoalItem>[];
    final postRetirementGoals = <RoadmapLifeGoalItem>[];

    for (final g in milestoneGoals) {
      final double yrsRem = g.yearsRemaining;
      final bool beforeRet = yrsRem <= inputs.targetYears + 0.05;
      final double yearsToCompoundAfterGoal =
          beforeRet ? max(0.0, inputs.targetYears - yrsRem) : 0.0;
      final double compoundedImpact = beforeRet
          ? g.targetAmount * pow(1.0 + mfAnnualRate, yearsToCompoundAfterGoal)
          : g.targetAmount;
      final double sipNeeded = sipNeededForTarget(g.targetAmount, g.monthsRemaining);

      final item = RoadmapLifeGoalItem(
        name: g.name,
        categoryLabel: g.category.displayName,
        dueLabel:
            '${DateFormat('MMM yyyy').format(g.endDate)} (${g.durationFormatted})',
        yearsRemaining: yrsRem,
        targetAmount: g.targetAmount,
        isBeforeRetirement: beforeRet,
        monthlySipNeeded: sipNeeded,
        compoundedCorpusImpact: compoundedImpact,
      );
      if (beforeRet) {
        preRetirementGoals.add(item);
      } else {
        postRetirementGoals.add(item);
      }
    }

    preRetirementGoals
        .sort((a, b) => a.yearsRemaining.compareTo(b.yearsRemaining));
    postRetirementGoals
        .sort((a, b) => a.yearsRemaining.compareTo(b.yearsRemaining));

    final double preRetirementGoalsTotal = preRetirementGoals.fold(
      0.0,
      (sum, g) => sum + g.targetAmount,
    );
    final double preRetirementGoalsCorpusDrag = preRetirementGoals.fold(
      0.0,
      (sum, g) => sum + g.compoundedCorpusImpact,
    );
    final double dedicatedGoalsMonthlySip = preRetirementGoals.fold(
      0.0,
      (sum, g) => sum + g.monthlySipNeeded,
    );

    final double sipSqueezeDrag = max(0.0, emi.sipSqueezeCorpusDelta);
    final double totalAccumulationDrag =
        preRetirementGoalsCorpusDrag + emi.postRetirementEmiPv + sipSqueezeDrag;
    final double netCorpusAfterDrag =
        max(0.0, results.totalProjectedCorpus - totalAccumulationDrag);
    final double netSurplus30xAfterDrag =
        netCorpusAfterDrag - results.fireTarget30x;
    final double netSurplus25xAfterDrag =
        netCorpusAfterDrag - results.fireTarget25x;

    // If pre-retirement goals are funded via dedicated sinking-fund SIPs,
    // calculate any remaining 30x FIRE shortfall after loan overhang & SIP squeeze:
    final double corpusAfterDebtOnly = max(
      0.0,
      results.totalProjectedCorpus - emi.postRetirementEmiPv - sipSqueezeDrag,
    );
    final double remaining30xShortfallAfterDebt =
        max(0.0, results.fireTarget30x - corpusAfterDebtOnly);
    final int horizonMonths = max(1, (inputs.targetYears * 12).round());
    final double extraFireMonthlySipFor30x =
        sipNeededForTarget(remaining30xShortfallAfterDebt, horizonMonths);

    final double currentEngine =
        inputs.monthlyMFSIP + inputs.monthlyEPFContribution;
    final double recommendedTotalMonthlySip =
        currentEngine + dedicatedGoalsMonthlySip + extraFireMonthlySipFor30x;

    final planningAdjustments = <String>[];
    if (preRetirementGoals.isEmpty && emiInputs.totalMonthlyEmi <= 0) {
      planningAdjustments.add(
        'No pre-retirement milestone outflows or active loan EMIs are currently entered — 100% of your ${CurrencyFormatter.formatINR(currentEngine)}/mo savings engine compounds uninterrupted toward Year $yrs FIRE.',
      );
    } else {
      if (preRetirementGoals.isNotEmpty) {
        planningAdjustments.add(
          'Funding ${preRetirementGoals.length} pre-retirement goal${preRetirementGoals.length == 1 ? '' : 's'} (${CurrencyFormatter.formatCompactINR(preRetirementGoalsTotal)}) directly from your MF corpus reduces Year $yrs wealth by ${CurrencyFormatter.formatCompactINR(preRetirementGoalsCorpusDrag)} (including lost compounding). Ring-fence them with a separate ${CurrencyFormatter.formatINR(dedicatedGoalsMonthlySip)}/mo sinking-fund SIP so your FIRE corpus stays untouched.',
        );
      }
      if (emiInputs.totalMonthlyEmi > 0) {
        if (emi.postRetirementEmiMonths > 0) {
          planningAdjustments.add(
            'Active loan EMIs (${CurrencyFormatter.formatINR(emiInputs.totalMonthlyEmi)}/mo) extend ${emi.postRetirementEmiMonths} months past Year $yrs, adding ${CurrencyFormatter.formatCompactINR(emi.postRetirementEmiPv)} of post-retirement present-value drag. Prepay principal before Year $yrs or earmark this PV in low-volatility debt.',
          );
        } else {
          planningAdjustments.add(
            'Active loan EMIs (${CurrencyFormatter.formatINR(emiInputs.totalMonthlyEmi)}/mo for ${emiInputs.remainingEmiMonths} mo) finish before Year $yrs — redirect the freed EMI straight into MF SIP once the loan closes.',
          );
        }
        if (sipSqueezeDrag > 0) {
          planningAdjustments.add(
            'EMI SIP-squeeze lowers your projected Year $yrs MF corpus by ${CurrencyFormatter.formatCompactINR(sipSqueezeDrag)}; stepping up SIP by 8–10% annually after increments helps recover this gap.',
          );
        }
      }
    }

    if (netSurplus30xAfterDrag < 0) {
      final double deficitIfFromCorpus = -netSurplus30xAfterDrag;
      final double sipIfFromCorpus =
          sipNeededForTarget(deficitIfFromCorpus, horizonMonths);
      planningAdjustments.add(
        'SIP Adjustment to hit 30x comfortably: After goal & liability drag, Year $yrs net corpus (${CurrencyFormatter.formatCompactINR(netCorpusAfterDrag)}) trails 30x FIRE by ${CurrencyFormatter.formatCompactINR(deficitIfFromCorpus)}. Either add +${CurrencyFormatter.formatINR(dedicatedGoalsMonthlySip + extraFireMonthlySipFor30x)}/mo (separate goal SIP + FIRE top-up) — or add +${CurrencyFormatter.formatINR(sipIfFromCorpus)}/mo to MF SIP if goals are drawn from your core corpus.',
      );
    } else if (extraFireMonthlySipFor30x > 0) {
      planningAdjustments.add(
        'Top up your FIRE MF SIP by +${CurrencyFormatter.formatINR(extraFireMonthlySipFor30x)}/mo to reach a full 30x cushion comfortably alongside your goals.',
      );
    } else {
      planningAdjustments.add(
        'On Track for 30x FIRE: Even after absorbing ${CurrencyFormatter.formatCompactINR(totalAccumulationDrag)} in life goals & loan drag, your net projected corpus (${CurrencyFormatter.formatCompactINR(netCorpusAfterDrag)}) clears 30x FIRE with a ${CurrencyFormatter.formatCompactINR(netSurplus30xAfterDrag)} surplus.',
      );
    }

    final insuranceRows = ins.gapRows
        .map(
          (row) => RoadmapInsuranceRow(
            coverType: row.label,
            existingCover: row.existingCover,
            targetCover: row.requiredCover,
            additionalNeeded: row.shortfallAmount,
            note: row.hasShortfall ? row.subtitle : 'Covered (${row.subtitle})',
          ),
        )
        .toList();

    final pillarScores = <RoadmapPillarItem>[
      RoadmapPillarItem(
        name: '1. Free Corpus & Withdrawal Margin',
        score: drps.pillar1Score.round(),
        maxScore: 30,
      ),
      RoadmapPillarItem(
        name: '2. Cashflow Runway & Market Cushion',
        score: drps.pillar2Score.round(),
        maxScore: 20,
      ),
      RoadmapPillarItem(
        name: '3. Medical & Family Health Shield',
        score: drps.pillar3Score.round(),
        maxScore: 20,
      ),
      RoadmapPillarItem(
        name: '4. Debt-Free Exit & Family Goals',
        score: drps.pillar4Score.round(),
        maxScore: 10,
      ),
      RoadmapPillarItem(
        name: '5. Inflation & Multi-Decade Horizon',
        score: drps.pillar5Score.round(),
        maxScore: 10,
      ),
      RoadmapPillarItem(
        name: '6. Legacy Paperwork & Next-Chapter Plan',
        score: drps.pillar6Score.round(),
        maxScore: 10,
      ),
    ];

    final topActions = drps.topRecommendations
        .map((a) => '${a.title} (+${a.scoreBoost} pts)')
        .toList();

    final String termHeadline = ins.termLifeShortfall > 0
        ? 'Add +${CurrencyFormatter.formatCompactINR(ins.termLifeShortfall)} Term Life cover (through Year ${ins.recommendedTermHorizonYears})'
        : 'Term Life cover sufficient for your $yrs-Yr horizon';
    final String healthHeadline = ins.totalHealthShortfall > 0
        ? 'Add +${CurrencyFormatter.formatCompactINR(ins.totalHealthShortfall)} Retail Health cover (Base ₹15L + Super Top-Up ₹35L)'
        : 'Retail Health Base (₹15L) + Super Top-Up (₹35L) covered';
    final String pedGuidance =
        'Start standalone retail health cover 3+ years before work exit so 24–36 month waiting periods complete before leaving employer insurance.';

    // Build Dynamic 4-Phase Execution Roadmap
    final phase1Actions = <String>[];
    if (ins.termLifeShortfall > 0) {
      phase1Actions.add(
        'Close ${CurrencyFormatter.formatCompactINR(ins.termLifeShortfall)} Term Life shortfall (${ins.termStepDownNote}).',
      );
    } else {
      phase1Actions.add(
        'Maintain existing ${CurrencyFormatter.formatCompactINR(insInputs.existingTermLifeCover)} Term Life policy (sufficient for your $yrs-Yr projection).',
      );
    }

    if (ins.totalHealthShortfall > 0) {
      phase1Actions.add(
        'Close ${CurrencyFormatter.formatCompactINR(ins.totalHealthShortfall)} retail health shortfall (Base ₹15L + Super Top-Up ₹35L) so waiting periods finish before leaving employer cover.',
      );
    } else {
      phase1Actions.add(
        'Keep standalone retail health base (${CurrencyFormatter.formatCompactINR(insInputs.existingHealthBaseCover)}) + super top-up (${CurrencyFormatter.formatCompactINR(insInputs.existingSuperTopUpCover)}) active continuously.',
      );
    }

    if (!drpsIn.hasUpdatedNominationsAndWill) {
      phase1Actions.add(
        'Complete MF, EPF, Demat, and Bank nominations and draft a simple registered Will.',
      );
    } else {
      phase1Actions.add(
        'Nominations and Will are verified — review annually alongside asset additions.',
      );
    }

    final int midYear = max(1, (yrs / 2).floor());
    final phase2Actions = <String>[
      'Sustain monthly savings engine of ${CurrencyFormatter.formatINR(inputs.monthlyMFSIP + inputs.monthlyEPFContribution)}/mo (${CurrencyFormatter.formatINR(inputs.monthlyMFSIP)} MF SIP + ${CurrencyFormatter.formatINR(inputs.monthlyEPFContribution)} EPF).',
    ];
    if (dash.totalMilestoneExpenses > 0) {
      phase2Actions.add(
        'Set aside ${CurrencyFormatter.formatCompactINR(dash.totalMilestoneExpenses)} for life milestones via dedicated ${CurrencyFormatter.formatINR(dash.milestoneMonthlySipNeeded)}/mo sinking fund SIP.',
      );
    }
    if (emi.postRetirementEmiMonths > 0) {
      phase2Actions.add(
        'Prepay loan overhang (${emi.postRetirementEmiMonths} months extending past Year $yrs, PV ${CurrencyFormatter.formatCompactINR(emi.postRetirementEmiPv)}) before exiting active income.',
      );
    } else {
      phase2Actions.add(
        'Stay debt-free through retirement transition — zero post-retirement EMI drag modeled.',
      );
    }

    final int preFireStart = max(1, yrs - 2);
    final phase3Actions = <String>[
      'Build 36 months of living expenses (${CurrencyFormatter.formatCompactINR(results.futureMonthlyExpenses * 36)}) in a low-volatility Debt/Arbitrage safety bucket (current simulator projection: ${CurrencyFormatter.formatCompactINR(debtBucket.accumulatedDebtBucket)}).',
      'Confirm all retail health insurance pre-existing waiting periods are completed before resigning from employer group cover.',
      'Re-check 30x FIRE readiness (target ${CurrencyFormatter.formatCompactINR(results.fireTarget30x)} vs projected ${CurrencyFormatter.formatCompactINR(results.totalProjectedCorpus)}) and step down redundant term life cover once corpus clears 30x.',
    ];

    final phase4Actions = <String>[
      'Draw inflation-adjusted monthly expenses starting at ${CurrencyFormatter.formatINR(results.futureMonthlyExpenses)}/mo using a 3-bucket SWP (keep SWR within 3.33%–4.0%).',
      'Maintain ${CurrencyFormatter.formatINR(ins.annualRetailPremiumBudget)}/yr dedicated retail insurance premium budget alongside your ${CurrencyFormatter.formatCompactINR(ins.requiredEmiMedicalReserve)} post-FIRE liquidity reserve.',
      'Harvest LTCG annually within the ₹1.25L tax-free exemption slab and rebalance equity/debt bands once a year.',
    ];

    final phases = <RoadmapPhase>[
      RoadmapPhase(
        phaseCode: 'PHASE 01',
        timeframe: 'Immediate (Days 1–90)',
        title: 'Close Protection & Estate Gaps',
        actions: phase1Actions,
      ),
      RoadmapPhase(
        phaseCode: 'PHASE 02',
        timeframe: yrs <= 2 ? 'Year 1' : 'Years 1–$midYear',
        title: 'Compound Capital & Separate Family Goals',
        actions: phase2Actions,
      ),
      RoadmapPhase(
        phaseCode: 'PHASE 03',
        timeframe: yrs <= 2 ? 'Pre-Exit Window' : 'Years $preFireStart–$yrs',
        title: 'Build 3-Year Cashflow Cushion',
        actions: phase3Actions,
      ),
      RoadmapPhase(
        phaseCode: 'PHASE 04',
        timeframe: 'Year $yrs+ (Independence)',
        title: 'Tax-Smart Drawdown & Longevity Preservation',
        actions: phase4Actions,
      ),
    ];

    return PersonalRoadmap(
      generatedAt: DateTime.now(),
      userName: resolvedName,
      userEmail: resolvedEmail,
      targetYears: inputs.targetYears,
      currentMonthlyExpenses: inputs.currentMonthlyExpenses,
      futureMonthlyExpenses: results.futureMonthlyExpenses,
      inflationRate: inputs.expectedInflationRate,
      currentLiquidCorpus: inputs.currentMFValue + inputs.currentEPFBalance,
      totalNetWorthToday: dash.totalNetWorth,
      projectedMfCorpus: results.projectedMFCorpus,
      projectedEpfCorpus: results.projectedEPFCorpus,
      projectedTotalCorpus: results.totalProjectedCorpus,
      postTaxCorpus: results.estPostTaxCorpus,
      fireTarget25x: results.fireTarget25x,
      fireTarget30x: results.fireTarget30x,
      surplus25x: results.surplus25x,
      surplus30x: results.surplus30x,
      monthlySipEngine: inputs.monthlyMFSIP + inputs.monthlyEPFContribution,
      postRetirementEmiPv: emi.postRetirementEmiPv,
      postRetirementEmiMonths: emi.postRetirementEmiMonths,
      activeMonthlyEmi: emiInputs.totalMonthlyEmi,
      remainingEmiMonths: emiInputs.remainingEmiMonths,
      sipSqueezeCorpusDrag: sipSqueezeDrag,
      totalMilestoneExpenses: dash.totalMilestoneExpenses,
      milestoneMonthlySipNeeded: dash.milestoneMonthlySipNeeded,
      debtBufferProjected: debtBucket.accumulatedDebtBucket,
      preRetirementGoals: preRetirementGoals,
      postRetirementGoals: postRetirementGoals,
      preRetirementGoalsTotal: preRetirementGoalsTotal,
      preRetirementGoalsCorpusDrag: preRetirementGoalsCorpusDrag,
      totalAccumulationDrag: totalAccumulationDrag,
      netCorpusAfterGoalsAndLiabilities: netCorpusAfterDrag,
      netSurplus30xAfterDrag: netSurplus30xAfterDrag,
      netSurplus25xAfterDrag: netSurplus25xAfterDrag,
      dedicatedGoalsMonthlySip: dedicatedGoalsMonthlySip,
      extraFireMonthlySipFor30x: extraFireMonthlySipFor30x,
      recommendedTotalMonthlySip: recommendedTotalMonthlySip,
      planningAdjustments: planningAdjustments,
      desiScore: drps.totalScore.round(),
      desiTierTitle: drps.tier.title,
      pillarScores: pillarScores,
      topDesiActions: topActions,
      insuranceRows: insuranceRows,
      additionalTermCoverNeeded: ins.termLifeShortfall,
      recommendedTermTenureYears: ins.recommendedTermHorizonYears,
      additionalHealthBaseNeeded: ins.healthBaseShortfall,
      additionalHealthSuperTopUpNeeded: ins.healthSuperTopUpShortfall,
      totalAdditionalHealthNeeded: ins.totalHealthShortfall,
      totalAnnualPremiumOutlay: ins.annualRetailPremiumBudget,
      pedGuidance: pedGuidance,
      termHeadline: termHeadline,
      healthHeadline: healthHeadline,
      phases: phases,
    );
  }

  /// Generates a clean Markdown / Plain-Text Executive One-Pager for copy & share.
  static String toMarkdown(PersonalRoadmap r) {
    final dateStr = DateFormat('dd MMM yyyy').format(r.generatedAt);
    final buf = StringBuffer();

    buf.writeln('# aananya.in — Personal Retirement & Protection One-Pager');
    buf.writeln('**Prepared for:** ${r.userName}${r.userEmail.isNotEmpty ? ' (${r.userEmail})' : ''}');
    buf.writeln('**Generated:** $dateStr | **Horizon:** ${r.targetYears.toStringAsFixed(0)} Years | **Desi Retirement Score:** ${r.desiScore}/100 (${r.desiTierTitle})');
    buf.writeln();

    buf.writeln('## 1. Retirement Projection Summary');
    buf.writeln('- **Current Liquid Corpus (MF + EPF):** ${CurrencyFormatter.formatCompactINR(r.currentLiquidCorpus)}');
    buf.writeln('- **Total Net Worth Today:** ${CurrencyFormatter.formatCompactINR(r.totalNetWorthToday)}');
    buf.writeln('- **Monthly Savings Engine:** ${CurrencyFormatter.formatINR(r.monthlySipEngine)}/mo');
    buf.writeln('- **Monthly Expenses (Today → Year ${r.targetYears.toStringAsFixed(0)}):** ${CurrencyFormatter.formatINR(r.currentMonthlyExpenses)}/mo → ${CurrencyFormatter.formatINR(r.futureMonthlyExpenses)}/mo (${CurrencyFormatter.formatPercentage(r.inflationRate, decimals: 1)} inflation)');
    buf.writeln('- **Projected Corpus (MF + EPF):** ${CurrencyFormatter.formatCompactINR(r.projectedTotalCorpus)} (Est. Post-Tax: ${CurrencyFormatter.formatCompactINR(r.postTaxCorpus)})');
    buf.writeln('- **25x Target (4.0% SWR):** ${CurrencyFormatter.formatCompactINR(r.fireTarget25x)} (${CurrencyFormatter.formatSurplusBadge(r.surplus25x)})');
    buf.writeln('- **30x Target (3.33% SWR):** ${CurrencyFormatter.formatCompactINR(r.fireTarget30x)} (${CurrencyFormatter.formatSurplusBadge(r.surplus30x)})');
    buf.writeln();

    buf.writeln('## Life Goals & Liabilities Impact on FIRE Accumulation');
    buf.writeln('- **Pre-Retirement Life Goals (Now → Year ${r.targetYears.toStringAsFixed(0)}):** ${CurrencyFormatter.formatCompactINR(r.preRetirementGoalsTotal)} (Compounded FIRE Corpus Impact: -${CurrencyFormatter.formatCompactINR(r.preRetirementGoalsCorpusDrag)})');
    buf.writeln('- **Active Loans & Post-FIRE EMI Drag:** ${CurrencyFormatter.formatINR(r.activeMonthlyEmi)}/mo (${r.remainingEmiMonths} mo) | Post-FIRE EMI PV: ${CurrencyFormatter.formatCompactINR(r.postRetirementEmiPv)}');
    buf.writeln('- **Net Projected Corpus After Goals & Debt Drag:** ${CurrencyFormatter.formatCompactINR(r.netCorpusAfterGoalsAndLiabilities)} (${CurrencyFormatter.formatSurplusBadge(r.netSurplus30xAfterDrag)} vs 30x Target)');
    buf.writeln('- **Recommended Monthly SIP / Savings Engine:** ${CurrencyFormatter.formatINR(r.recommendedTotalMonthlySip)}/mo (Current ${CurrencyFormatter.formatINR(r.monthlySipEngine)}/mo + Goals SIP ${CurrencyFormatter.formatINR(r.dedicatedGoalsMonthlySip)}/mo + FIRE Top-Up ${CurrencyFormatter.formatINR(r.extraFireMonthlySipFor30x)}/mo)');
    for (final g in r.preRetirementGoals) {
      buf.writeln('  - ${g.name} [${g.dueLabel}]: Target ${CurrencyFormatter.formatCompactINR(g.targetAmount)} · Sinking-Fund SIP ${CurrencyFormatter.formatINR(g.monthlySipNeeded)}/mo · Corpus Impact -${CurrencyFormatter.formatCompactINR(g.compoundedCorpusImpact)}');
    }
    for (final note in r.planningAdjustments) {
      buf.writeln('- **Adjustment:** $note');
    }
    buf.writeln();

    buf.writeln('## 2. Insurance & Additional Cover Blueprint');
    buf.writeln('- **Term Life Action:** ${r.termHeadline}');
    buf.writeln('- **Health Cover Action:** ${r.healthHeadline}');
    buf.writeln();
    buf.writeln('| Cover Type | Existing | Projection Target | Additional Needed |');
    buf.writeln('| :--- | ---: | ---: | ---: |');
    for (final row in r.insuranceRows) {
      final addStr = row.hasGap
          ? '+${CurrencyFormatter.formatCompactINR(row.additionalNeeded)}'
          : 'Covered';
      buf.writeln(
        '| ${row.coverType} | ${CurrencyFormatter.formatCompactINR(row.existingCover)} | ${CurrencyFormatter.formatCompactINR(row.targetCover)} | $addStr |',
      );
    }
    buf.writeln();
    buf.writeln('- **Estimated Total Annual Premium Budget:** ${CurrencyFormatter.formatINR(r.totalAnnualPremiumOutlay)}/yr');
    buf.writeln('- **PED Timing Note:** ${r.pedGuidance}');
    buf.writeln();

    buf.writeln('## 3. Desi Retirement 6-Dimension Check (${r.desiScore}/100)');
    for (final p in r.pillarScores) {
      buf.writeln('- **${p.name}:** ${p.score}/${p.maxScore}');
    }
    if (r.topDesiActions.isNotEmpty) {
      buf.writeln('- **Priority Score Boosters:** ${r.topDesiActions.join(' · ')}');
    }
    buf.writeln();

    buf.writeln('## 4. Phased Execution Roadmap');
    for (final phase in r.phases) {
      buf.writeln('### ${phase.phaseCode}: ${phase.title} (${phase.timeframe})');
      for (final action in phase.actions) {
        buf.writeln('- $action');
      }
      buf.writeln();
    }

    buf.writeln('---');
    buf.writeln('_Generated by aananya.in · Disclaimer: Study project while graduating in Data Science. Not SEBI-registered investment or insurance advice._');
    return buf.toString();
  }

  /// Generates a clean, print-ready single-page HTML document for PDF export.
  static String toPrintableHtml(PersonalRoadmap r) {
    final dateStr = DateFormat('dd MMM yyyy').format(r.generatedAt);
    final rowsHtml = r.insuranceRows.map((row) {
      final badge = row.hasGap
          ? '<span style="color:#B91C1C;font-weight:700;">+${CurrencyFormatter.formatCompactINR(row.additionalNeeded)}</span>'
          : '<span style="color:#166534;font-weight:700;">Covered</span>';
      return '<tr><td>${_esc(row.coverType)}</td><td style="text-align:right;font-variant-numeric:tabular-nums;">${CurrencyFormatter.formatCompactINR(row.existingCover)}</td><td style="text-align:right;font-variant-numeric:tabular-nums;">${CurrencyFormatter.formatCompactINR(row.targetCover)}</td><td style="text-align:right;font-variant-numeric:tabular-nums;">$badge</td></tr>';
    }).join('\n');

    final phasesHtml = r.phases.map((p) {
      final items = p.actions.map((a) => '<li>${_esc(a)}</li>').join('');
      return '<div class="phase"><h4>${_esc(p.phaseCode)} · ${_esc(p.title)} <span class="muted">(${_esc(p.timeframe)})</span></h4><ul>$items</ul></div>';
    }).join('\n');

    return '''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>aananya.in — One-Pager Roadmap (${_esc(r.userName)})</title>
<style>
  body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; background: #FAF9F6; color: #0F172A; margin: 0; padding: 24px; }
  .sheet { max-width: 960px; margin: 0 auto; background: #FFFFFF; border: 1px solid #E2E8F0; border-radius: 12px; padding: 28px 32px; }
  .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #E2E8F0; padding-bottom: 14px; margin-bottom: 18px; }
  .kpis { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-bottom: 18px; }
  .kpi { background: #FAF9F6; border: 1px solid #E2E8F0; border-radius: 8px; padding: 10px 12px; }
  .kpi .lbl { font-size: 11px; color: #64748B; text-transform: uppercase; letter-spacing: 0.5px; }
  .kpi .val { font-size: 18px; font-weight: 800; color: #1B365D; font-variant-numeric: tabular-nums; margin-top: 4px; }
  table { width: 100%; border-collapse: collapse; font-size: 13px; margin-bottom: 16px; }
  th, td { border-bottom: 1px solid #E2E8F0; padding: 8px 6px; text-align: left; }
  th { font-size: 11px; text-transform: uppercase; color: #64748B; }
  .phase { margin-bottom: 12px; }
  .phase h4 { margin: 0 0 4px 0; font-size: 14px; color: #1B365D; }
  .phase ul { margin: 0; padding-left: 18px; font-size: 12.5px; color: #334155; line-height: 1.45; }
  .muted { color: #64748B; font-weight: 500; font-size: 12px; }
  .footer { border-top: 1px solid #E2E8F0; margin-top: 16px; padding-top: 10px; font-size: 11px; color: #64748B; }
  @media print { body { background: #FFF; padding: 0; } .sheet { border: none; padding: 0; } }
</style>
</head>
<body>
<div class="sheet">
  <div class="header">
    <div>
      <div style="font-size:11px;font-weight:700;color:#0F766E;letter-spacing:0.8px;">AANANYA.IN · PERSONAL ONE-PAGER ROADMAP</div>
      <h2 style="margin:4px 0 0 0;">${_esc(r.userName)} — ${r.targetYears.toStringAsFixed(0)}-Year Retirement &amp; Protection Plan</h2>
    </div>
    <div style="text-align:right;">
      <div style="font-weight:800;color:#166534;font-size:15px;">Desi Retirement: ${r.desiScore}/100</div>
      <div class="muted">${_esc(r.desiTierTitle)} · $dateStr</div>
    </div>
  </div>
  <div class="kpis">
    <div class="kpi"><div class="lbl">Projected Corpus</div><div class="val">${CurrencyFormatter.formatCompactINR(r.projectedTotalCorpus)}</div><div class="muted">Post-Tax ${CurrencyFormatter.formatCompactINR(r.postTaxCorpus)}</div></div>
    <div class="kpi"><div class="lbl">30x FIRE Target</div><div class="val">${CurrencyFormatter.formatCompactINR(r.fireTarget30x)}</div><div class="muted">${CurrencyFormatter.formatSurplusBadge(r.surplus30x)}</div></div>
    <div class="kpi"><div class="lbl">Add Term Cover</div><div class="val">${r.additionalTermCoverNeeded > 0 ? '+${CurrencyFormatter.formatCompactINR(r.additionalTermCoverNeeded)}' : 'Covered'}</div><div class="muted">${r.recommendedTermTenureYears}-Yr horizon bridge</div></div>
    <div class="kpi"><div class="lbl">Add Health Cover</div><div class="val">${r.totalAdditionalHealthNeeded > 0 ? '+${CurrencyFormatter.formatCompactINR(r.totalAdditionalHealthNeeded)}' : 'Covered'}</div><div class="muted">Base + Super Top-Up</div></div>
  </div>
  <h3 style="font-size:14px;margin:0 0 8px 0;">Insurance &amp; Additional Cover Blueprint</h3>
  <table>
    <thead><tr><th>Cover Type</th><th style="text-align:right;">Existing</th><th style="text-align:right;">Projection Target</th><th style="text-align:right;">Additional Needed</th></tr></thead>
    <tbody>$rowsHtml</tbody>
  </table>
  <h3 style="font-size:14px;margin:0 0 8px 0;">4-Phase Execution Roadmap</h3>
  $phasesHtml
  <div class="footer">Generated on aananya.in · Disclaimer: This is my study project while I am graduating in Data Science. Educational planning simulation only.</div>
</div>
</body>
</html>''';
  }

  static String _esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  static String _pdfSafe(String s) => s
      .replaceAll('₹', 'Rs. ')
      .replaceAll('—', ' - ')
      .replaceAll('–', '-')
      .replaceAll('→', '->')
      .replaceAll('·', '|')
      .replaceAll('’', "'")
      .replaceAll('‘', "'")
      .replaceAll('“', '"')
      .replaceAll('”', '"');

  /// Generates a clean, executive A4 PDF One-Pager Roadmap as raw bytes.
  static Future<Uint8List> buildPdfBytes(PersonalRoadmap r) async {
    final doc = pw.Document(
      title: 'aananya.in - Personal Retirement & Protection Roadmap',
      author: 'aananya.in',
    );
    final dateStr = DateFormat('dd MMM yyyy').format(r.generatedAt);

    final navy = PdfColor.fromHex('#1B365D');
    final slateInk = PdfColor.fromHex('#0F172A');
    final slateMuted = PdfColor.fromHex('#475569');
    final teal = PdfColor.fromHex('#0F766E');
    final emerald = PdfColor.fromHex('#166534');
    final amber = PdfColor.fromHex('#B45309');
    final border = PdfColor.fromHex('#E2E8F0');
    final canvas = PdfColor.fromHex('#FAF9F6');

    pw.Widget kpiBox(String label, String value, String sub, PdfColor accent) {
      return pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            color: canvas,
            borderRadius: pw.BorderRadius.circular(6),
            border: pw.Border.all(color: border, width: 0.8),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                _pdfSafe(label),
                style: pw.TextStyle(
                  fontSize: 7,
                  fontWeight: pw.FontWeight.bold,
                  color: slateMuted,
                ),
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                _pdfSafe(value),
                style: pw.TextStyle(
                  fontSize: 12.5,
                  fontWeight: pw.FontWeight.bold,
                  color: accent,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                _pdfSafe(sub),
                style: pw.TextStyle(fontSize: 7, color: slateMuted),
              ),
            ],
          ),
        ),
      );
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 26, vertical: 24),
        build: (ctx) => [
          // Header
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'AANANYA.IN | PERSONAL ONE-PAGER ROADMAP',
                      style: pw.TextStyle(
                        fontSize: 8,
                        fontWeight: pw.FontWeight.bold,
                        color: teal,
                        letterSpacing: 0.8,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      _pdfSafe(
                        '${r.userName} - ${r.targetYears.toStringAsFixed(0)}-Year Independence & Protection Plan',
                      ),
                      style: pw.TextStyle(
                        fontSize: 15,
                        fontWeight: pw.FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      _pdfSafe(
                        'Generated $dateStr | Inflation ${CurrencyFormatter.formatPercentage(r.inflationRate, decimals: 1)} | Spend ${CurrencyFormatter.formatINR(r.currentMonthlyExpenses)} -> ${CurrencyFormatter.formatINR(r.futureMonthlyExpenses)}/mo',
                      ),
                      style: pw.TextStyle(fontSize: 8, color: slateMuted),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#F0FDF4'),
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(
                    color: PdfColor.fromHex('#BBF7D0'),
                    width: 0.8,
                  ),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'DESI RETIREMENT SCORE',
                      style: pw.TextStyle(
                        fontSize: 6.5,
                        fontWeight: pw.FontWeight.bold,
                        color: emerald,
                      ),
                    ),
                    pw.Text(
                      _pdfSafe('${r.desiScore}/100 | ${r.desiTierTitle}'),
                      style: pw.TextStyle(
                        fontSize: 9.5,
                        fontWeight: pw.FontWeight.bold,
                        color: emerald,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 12),

          // KPI Strip
          pw.Row(
            children: [
              kpiBox(
                'PROJECTED CORPUS (YR ${r.targetYears.toStringAsFixed(0)})',
                CurrencyFormatter.formatCompactINR(r.projectedTotalCorpus),
                'Post-Tax ${CurrencyFormatter.formatCompactINR(r.postTaxCorpus)}',
                navy,
              ),
              pw.SizedBox(width: 8),
              kpiBox(
                '30X TARGET (3.33% SWR)',
                CurrencyFormatter.formatCompactINR(r.fireTarget30x),
                CurrencyFormatter.formatSurplusBadge(r.surplus30x),
                r.surplus30x >= 0 ? emerald : PdfColor.fromHex('#B91C1C'),
              ),
              pw.SizedBox(width: 8),
              kpiBox(
                'ADDITIONAL TERM COVER',
                r.additionalTermCoverNeeded > 0
                    ? '+${CurrencyFormatter.formatCompactINR(r.additionalTermCoverNeeded)}'
                    : 'Covered',
                '${r.recommendedTermTenureYears}-Yr bridge to FIRE',
                r.additionalTermCoverNeeded > 0 ? amber : emerald,
              ),
              pw.SizedBox(width: 8),
              kpiBox(
                'ADDITIONAL HEALTH COVER',
                r.totalAdditionalHealthNeeded > 0
                    ? '+${CurrencyFormatter.formatCompactINR(r.totalAdditionalHealthNeeded)}'
                    : 'Covered',
                'Base + Super Top-Up gap',
                r.totalAdditionalHealthNeeded > 0 ? amber : emerald,
              ),
            ],
          ),
          pw.SizedBox(height: 14),

          // Section 1 & 2 side-by-side: Desi Retirement Audit + Capital Summary
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(9),
                  decoration: pw.BoxDecoration(
                    color: canvas,
                    borderRadius: pw.BorderRadius.circular(6),
                    border: pw.Border.all(color: border, width: 0.7),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        '1. DESI RETIREMENT 6-DIMENSION CHECK (${r.desiScore}/100)',
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: navy,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      ...r.pillarScores.map(
                        (p) => pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 3),
                          child: pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Expanded(
                                child: pw.Text(
                                  _pdfSafe(p.name),
                                  style: pw.TextStyle(
                                      fontSize: 7.5, color: slateInk),
                                ),
                              ),
                              pw.Text(
                                '${p.score}/${p.maxScore}',
                                style: pw.TextStyle(
                                  fontSize: 7.5,
                                  fontWeight: pw.FontWeight.bold,
                                  color: teal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(9),
                  decoration: pw.BoxDecoration(
                    color: canvas,
                    borderRadius: pw.BorderRadius.circular(6),
                    border: pw.Border.all(color: border, width: 0.7),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        '2. CAPITAL, LIABILITIES & MILESTONES',
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: navy,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      ...[
                        (
                          'Net Worth Today',
                          CurrencyFormatter.formatCompactINR(
                              r.totalNetWorthToday)
                        ),
                        (
                          'Liquid Corpus (MF + EPF)',
                          CurrencyFormatter.formatCompactINR(
                              r.currentLiquidCorpus)
                        ),
                        (
                          'Monthly Savings Engine',
                          '${CurrencyFormatter.formatINR(r.monthlySipEngine)}/mo'
                        ),
                        (
                          '25x Target (4.0% SWR)',
                          '${CurrencyFormatter.formatCompactINR(r.fireTarget25x)} (${CurrencyFormatter.formatSurplusBadge(r.surplus25x)})'
                        ),
                        (
                          'Post-FIRE EMI Overhang',
                          r.postRetirementEmiMonths > 0
                              ? '${CurrencyFormatter.formatCompactINR(r.postRetirementEmiPv)} (${r.postRetirementEmiMonths} mo)'
                              : 'Rs. 0 (Debt-Free)'
                        ),
                        (
                          'Est. Annual Insurance Budget',
                          '${CurrencyFormatter.formatINR(r.totalAnnualPremiumOutlay)}/yr'
                        ),
                      ].map(
                        (kv) => pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 3),
                          child: pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                _pdfSafe(kv.$1),
                                style: pw.TextStyle(
                                    fontSize: 7.5, color: slateMuted),
                              ),
                              pw.Text(
                                _pdfSafe(kv.$2),
                                style: pw.TextStyle(
                                  fontSize: 7.5,
                                  fontWeight: pw.FontWeight.bold,
                                  color: slateInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 10),

          // Life Goals & Liabilities Impact on FIRE Accumulation + SIP Adjustments
          pw.Container(
            padding: const pw.EdgeInsets.all(9),
            decoration: pw.BoxDecoration(
              color: canvas,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: border, width: 0.7),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  _pdfSafe(
                    'LIFE GOALS & LIABILITIES IMPACT ON FIRE ACCUMULATION (NOW -> YR ${r.targetYears.toStringAsFixed(0)})',
                  ),
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                    color: navy,
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  _pdfSafe(
                    'Gross Projected: ${CurrencyFormatter.formatCompactINR(r.projectedTotalCorpus)}  |  Goals & Debt Drag: -${CurrencyFormatter.formatCompactINR(r.totalAccumulationDrag)}  |  Net Corpus: ${CurrencyFormatter.formatCompactINR(r.netCorpusAfterGoalsAndLiabilities)} (${CurrencyFormatter.formatSurplusBadge(r.netSurplus30xAfterDrag)} vs 30x)  |  Suggested Total SIP: ${CurrencyFormatter.formatINR(r.recommendedTotalMonthlySip)}/mo',
                  ),
                  style: pw.TextStyle(
                    fontSize: 7.3,
                    fontWeight: pw.FontWeight.bold,
                    color: r.netSurplus30xAfterDrag >= 0 ? emerald : amber,
                  ),
                ),
                if (r.preRetirementGoals.isNotEmpty) ...[
                  pw.SizedBox(height: 4),
                  ...r.preRetirementGoals.map(
                    (g) => pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 2, left: 4),
                      child: pw.Text(
                        _pdfSafe(
                          '- ${g.name} (${g.dueLabel}): ${CurrencyFormatter.formatCompactINR(g.targetAmount)} | Goal SIP: ${CurrencyFormatter.formatINR(g.monthlySipNeeded)}/mo | Corpus Impact: -${CurrencyFormatter.formatCompactINR(g.compoundedCorpusImpact)}',
                        ),
                        style: pw.TextStyle(fontSize: 7.1, color: slateInk),
                      ),
                    ),
                  ),
                ],
                pw.SizedBox(height: 4),
                ...r.planningAdjustments.map(
                  (note) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 2, left: 4),
                    child: pw.Text(
                      _pdfSafe('* $note'),
                      style: pw.TextStyle(
                        fontSize: 7.1,
                        color: slateMuted,
                        lineSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 10),

          // Section 3: Phased Execution Roadmap
          pw.Text(
            '3. PHASED EXECUTION ROADMAP',
            style: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              color: navy,
            ),
          ),
          pw.SizedBox(height: 6),
          ...r.phases.map(
            (phase) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 6),
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: canvas,
                borderRadius: pw.BorderRadius.circular(5),
                border: pw.Border.all(color: border, width: 0.6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    _pdfSafe(
                      '${phase.phaseCode}: ${phase.title} (${phase.timeframe})',
                    ),
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  ...phase.actions.map(
                    (a) => pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 2, left: 6),
                      child: pw.Text(
                        _pdfSafe('- $a'),
                        style: pw.TextStyle(
                          fontSize: 7.3,
                          color: slateInk,
                          lineSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          pw.SizedBox(height: 10),

          // Section 4: Projection-Based Insurance & Additional Cover Plan (Bottom)
          pw.Text(
            '4. PROJECTION-BASED INSURANCE & ADDITIONAL COVER PLAN',
            style: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              color: navy,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 7.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: pw.BoxDecoration(color: navy),
            cellStyle: pw.TextStyle(fontSize: 7.5, color: slateInk),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            border: pw.TableBorder.all(color: border, width: 0.5),
            columnWidths: {
              0: const pw.FlexColumnWidth(2.4),
              1: const pw.FlexColumnWidth(1.4),
              2: const pw.FlexColumnWidth(1.5),
              3: const pw.FlexColumnWidth(1.5),
              4: const pw.FlexColumnWidth(2.6),
            },
            headers: const [
              'Cover Type',
              'Existing',
              'Projection Target',
              'Additional Needed',
              'Action Note',
            ],
            data: r.insuranceRows
                .map(
                  (row) => [
                    _pdfSafe(row.coverType),
                    _pdfSafe(
                      CurrencyFormatter.formatCompactINR(row.existingCover),
                    ),
                    _pdfSafe(
                      CurrencyFormatter.formatCompactINR(row.targetCover),
                    ),
                    _pdfSafe(
                      row.hasGap
                          ? '+${CurrencyFormatter.formatCompactINR(row.additionalNeeded)}'
                          : 'Covered',
                    ),
                    _pdfSafe(row.note),
                  ],
                )
                .toList(),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Generated on aananya.in | Disclaimer: This is my study project while I am graduating in Data Science. Educational planning simulation only.',
            style: pw.TextStyle(fontSize: 7, color: slateMuted),
          ),
        ],
      ),
    );

    return Uint8List.fromList(await doc.save());
  }

  /// Generates a multi-sheet Excel (.xlsx) workbook of the One-Pager Roadmap as raw bytes.
  static Uint8List buildExcelBytes(PersonalRoadmap r) {
    final workbook = xl.Excel.createExcel();
    final defaultSheetName = workbook.getDefaultSheet() ?? 'Sheet1';
    workbook.rename(defaultSheetName, 'Executive Summary');

    final headerStyle = xl.CellStyle(
      bold: true,
      backgroundColorHex: xl.ExcelColor.fromHexString('#1B365D'),
      fontColorHex: xl.ExcelColor.fromHexString('#FFFFFF'),
    );
    final sectionStyle = xl.CellStyle(
      bold: true,
      backgroundColorHex: xl.ExcelColor.fromHexString('#F0FDFA'),
      fontColorHex: xl.ExcelColor.fromHexString('#0F766E'),
    );

    // -------------------------------------------------------------------------
    // Sheet 1: Executive Summary
    // -------------------------------------------------------------------------
    final summarySheet = workbook['Executive Summary'];
    final dateStr = DateFormat('dd MMM yyyy').format(r.generatedAt);

    summarySheet.appendRow([
      xl.TextCellValue('Metric'),
      xl.TextCellValue('Value'),
      xl.TextCellValue('Notes / Context'),
    ]);
    for (int col = 0; col < 3; col++) {
      summarySheet
          .cell(xl.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
          .cellStyle = headerStyle;
    }

    final summaryRows = <(String, String, String)>[
      ('Prepared For', r.userName, r.userEmail),
      ('Generated Date', dateStr, 'aananya.in One-Pager Roadmap'),
      (
        'Target Horizon',
        '${r.targetYears.toStringAsFixed(0)} Years',
        'Inflation ${CurrencyFormatter.formatPercentage(r.inflationRate, decimals: 1)}'
      ),
      (
        'Current Monthly Expenses',
        CurrencyFormatter.formatINR(r.currentMonthlyExpenses),
        'Today baseline'
      ),
      (
        'Future Monthly Expenses',
        CurrencyFormatter.formatINR(r.futureMonthlyExpenses),
        'At Year ${r.targetYears.toStringAsFixed(0)}'
      ),
      (
        'Total Net Worth Today',
        CurrencyFormatter.formatCompactINR(r.totalNetWorthToday),
        'Financial + Physical Assets - Debt'
      ),
      (
        'Current Liquid Corpus (MF + EPF)',
        CurrencyFormatter.formatCompactINR(r.currentLiquidCorpus),
        'Investable liquid base'
      ),
      (
        'Monthly Savings Engine',
        '${CurrencyFormatter.formatINR(r.monthlySipEngine)}/mo',
        'MF SIP + EPF contribution'
      ),
      (
        'Projected Corpus (Pre-Tax)',
        CurrencyFormatter.formatCompactINR(r.projectedTotalCorpus),
        'MF ${CurrencyFormatter.formatCompactINR(r.projectedMfCorpus)} + EPF ${CurrencyFormatter.formatCompactINR(r.projectedEpfCorpus)}'
      ),
      (
        'Estimated Post-Tax Corpus',
        CurrencyFormatter.formatCompactINR(r.postTaxCorpus),
        'After estimated equity LTCG'
      ),
      (
        '25x FIRE Target (4.0% SWR)',
        CurrencyFormatter.formatCompactINR(r.fireTarget25x),
        CurrencyFormatter.formatSurplusBadge(r.surplus25x)
      ),
      (
        '30x FIRE Target (3.33% SWR)',
        CurrencyFormatter.formatCompactINR(r.fireTarget30x),
        CurrencyFormatter.formatSurplusBadge(r.surplus30x)
      ),
      (
        'Post-Retirement EMI Overhang PV',
        CurrencyFormatter.formatCompactINR(r.postRetirementEmiPv),
        '${r.postRetirementEmiMonths} months past target year'
      ),
      (
        'Earmarked Life Milestones',
        CurrencyFormatter.formatCompactINR(r.totalMilestoneExpenses),
        'Sinking Fund SIP: ${CurrencyFormatter.formatINR(r.milestoneMonthlySipNeeded)}/mo'
      ),
      (
        'Net Corpus After Goals & Debt Drag',
        CurrencyFormatter.formatCompactINR(r.netCorpusAfterGoalsAndLiabilities),
        '${CurrencyFormatter.formatSurplusBadge(r.netSurplus30xAfterDrag)} vs 30x (Total Drag: -${CurrencyFormatter.formatCompactINR(r.totalAccumulationDrag)})'
      ),
      (
        'Recommended Monthly SIP / Savings',
        '${CurrencyFormatter.formatINR(r.recommendedTotalMonthlySip)}/mo',
        'Current ${CurrencyFormatter.formatINR(r.monthlySipEngine)} + Goals SIP ${CurrencyFormatter.formatINR(r.dedicatedGoalsMonthlySip)} + FIRE Top-Up ${CurrencyFormatter.formatINR(r.extraFireMonthlySipFor30x)}'
      ),
      (
        'Desi Retirement Score',
        '${r.desiScore} / 100',
        r.desiTierTitle
      ),
    ];

    for (final row in summaryRows) {
      summarySheet.appendRow([
        xl.TextCellValue(row.$1),
        xl.TextCellValue(row.$2),
        xl.TextCellValue(row.$3),
      ]);
    }

    summarySheet.appendRow([
      xl.TextCellValue(''),
      xl.TextCellValue(''),
      xl.TextCellValue(''),
    ]);
    final pillarHeaderIdx = summarySheet.maxRows;
    summarySheet.appendRow([
      xl.TextCellValue('Desi Retirement Dimension'),
      xl.TextCellValue('Score'),
      xl.TextCellValue('Max Score'),
    ]);
    for (int col = 0; col < 3; col++) {
      summarySheet
          .cell(xl.CellIndex.indexByColumnRow(
              columnIndex: col, rowIndex: pillarHeaderIdx))
          .cellStyle = sectionStyle;
    }

    for (final p in r.pillarScores) {
      summarySheet.appendRow([
        xl.TextCellValue(p.name),
        xl.IntCellValue(p.score),
        xl.IntCellValue(p.maxScore),
      ]);
    }

    // -------------------------------------------------------------------------
    // Sheet 2: Insurance Blueprint
    // -------------------------------------------------------------------------
    final insSheet = workbook['Insurance Blueprint'];
    insSheet.appendRow([
      xl.TextCellValue('Cover Type'),
      xl.TextCellValue('Existing Cover (INR)'),
      xl.TextCellValue('Projection Target (INR)'),
      xl.TextCellValue('Additional Cover Needed (INR)'),
      xl.TextCellValue('Status'),
      xl.TextCellValue('Guidance'),
    ]);
    for (int col = 0; col < 6; col++) {
      insSheet
          .cell(xl.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
          .cellStyle = headerStyle;
    }

    for (final row in r.insuranceRows) {
      insSheet.appendRow([
        xl.TextCellValue(row.coverType),
        xl.DoubleCellValue(row.existingCover),
        xl.DoubleCellValue(row.targetCover),
        xl.DoubleCellValue(row.additionalNeeded),
        xl.TextCellValue(row.hasGap ? 'Additional Cover Needed' : 'Covered'),
        xl.TextCellValue(row.note),
      ]);
    }

    insSheet.appendRow([xl.TextCellValue('')]);
    insSheet.appendRow([
      xl.TextCellValue('Term Recommendation'),
      xl.TextCellValue(r.termHeadline),
    ]);
    insSheet.appendRow([
      xl.TextCellValue('Health Recommendation'),
      xl.TextCellValue(r.healthHeadline),
    ]);
    insSheet.appendRow([
      xl.TextCellValue('Est. Annual Premium Budget'),
      xl.DoubleCellValue(r.totalAnnualPremiumOutlay),
    ]);
    insSheet.appendRow([
      xl.TextCellValue('PED Waiting Period Note'),
      xl.TextCellValue(r.pedGuidance),
    ]);

    // -------------------------------------------------------------------------
    // Sheet 3: Execution Roadmap
    // -------------------------------------------------------------------------
    final phaseSheet = workbook['Execution Roadmap'];
    phaseSheet.appendRow([
      xl.TextCellValue('Phase'),
      xl.TextCellValue('Timeframe'),
      xl.TextCellValue('Focus Area'),
      xl.TextCellValue('Action Item'),
    ]);
    for (int col = 0; col < 4; col++) {
      phaseSheet
          .cell(xl.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
          .cellStyle = headerStyle;
    }

    for (final phase in r.phases) {
      for (final action in phase.actions) {
        phaseSheet.appendRow([
          xl.TextCellValue(phase.phaseCode),
          xl.TextCellValue(phase.timeframe),
          xl.TextCellValue(phase.title),
          xl.TextCellValue(action),
        ]);
      }
    }

    // -------------------------------------------------------------------------
    // Sheet 4: Goals & SIP Adjustments
    // -------------------------------------------------------------------------
    final goalsSheet = workbook['Goals & SIP Adjustments'];
    goalsSheet.appendRow([
      xl.TextCellValue('Life Goal (Now -> Retirement)'),
      xl.TextCellValue('Category'),
      xl.TextCellValue('Target Date'),
      xl.TextCellValue('Target Amount (INR)'),
      xl.TextCellValue('Sinking-Fund SIP (INR/mo)'),
      xl.TextCellValue('FIRE Corpus Impact at Exit (INR)'),
    ]);
    for (int col = 0; col < 6; col++) {
      goalsSheet
          .cell(xl.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
          .cellStyle = headerStyle;
    }

    if (r.preRetirementGoals.isEmpty) {
      goalsSheet.appendRow([
        xl.TextCellValue('No pre-retirement milestone goals entered'),
        xl.TextCellValue('-'),
        xl.TextCellValue('-'),
        xl.DoubleCellValue(0),
        xl.DoubleCellValue(0),
        xl.DoubleCellValue(0),
      ]);
    } else {
      for (final g in r.preRetirementGoals) {
        goalsSheet.appendRow([
          xl.TextCellValue(g.name),
          xl.TextCellValue(g.categoryLabel),
          xl.TextCellValue(g.dueLabel),
          xl.DoubleCellValue(g.targetAmount),
          xl.DoubleCellValue(g.monthlySipNeeded),
          xl.DoubleCellValue(g.compoundedCorpusImpact),
        ]);
      }
    }

    goalsSheet.appendRow([xl.TextCellValue('')]);
    goalsSheet.appendRow([
      xl.TextCellValue('Planning & SIP Adjustment Guidance'),
      xl.TextCellValue('Details'),
    ]);
    for (int i = 0; i < r.planningAdjustments.length; i++) {
      goalsSheet.appendRow([
        xl.TextCellValue('Adjustment ${i + 1}'),
        xl.TextCellValue(r.planningAdjustments[i]),
      ]);
    }

    final encoded = workbook.encode();
    return Uint8List.fromList(encoded ?? const <int>[]);
  }
}
