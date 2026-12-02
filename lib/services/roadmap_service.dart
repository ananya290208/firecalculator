import 'dart:math';
import 'package:intl/intl.dart';
import '../controllers/fire_calculator_controller.dart';
import '../models/drps_models.dart';
import '../utils/currency_formatter.dart';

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
  final double totalMilestoneExpenses;
  final double milestoneMonthlySipNeeded;
  final double debtBufferProjected;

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
    required this.totalMilestoneExpenses,
    required this.milestoneMonthlySipNeeded,
    required this.debtBufferProjected,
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
    final emi = controller.emiResults;
    final insInputs = controller.insuranceInputs;
    final ins = controller.insuranceResults;
    final drps = controller.drpsResults;
    final drpsIn = controller.drpsInputs;
    final debtBucket = controller.debtBucketResults;

    final int yrs = max(1, inputs.targetYears.round());
    final String resolvedName =
        (userName != null && userName.trim().isNotEmpty) ? userName.trim() : 'Household Member';
    final String resolvedEmail = userEmail?.trim() ?? '';

    final insuranceRows = <RoadmapInsuranceRow>[
      RoadmapInsuranceRow(
        coverType: 'Term Life Insurance',
        existingCover: insInputs.existingTermLifeCover,
        targetCover: ins.liveProjectedTermTarget,
        additionalNeeded: ins.additionalTermCoverRecommended,
        note: ins.additionalTermCoverRecommended > 0
            ? '${ins.recommendedTermTenureYears}-Yr bridge to corpus self-insurance'
            : 'Fully funded for $yrs-Yr projection',
      ),
      RoadmapInsuranceRow(
        coverType: 'Health Base Floater',
        existingCover: insInputs.existingHealthBaseCover,
        targetCover: ins.liveProjectedHealthBaseTarget,
        additionalNeeded: ins.additionalHealthBaseRecommended,
        note: ins.additionalHealthBaseRecommended > 0
            ? 'Retail base before corporate exit'
            : 'Meets inflation-adjusted target',
      ),
      RoadmapInsuranceRow(
        coverType: 'Health Super Top-Up',
        existingCover: insInputs.existingSuperTopUpCover,
        targetCover: ins.liveProjectedHealthSuperTopUpTarget,
        additionalNeeded: ins.additionalHealthSuperTopUpRecommended,
        note: ins.additionalHealthSuperTopUpRecommended > 0
            ? 'Catastrophic hospital shield'
            : 'Adequate high-deductible shield',
      ),
      RoadmapInsuranceRow(
        coverType: 'Critical Illness (CI)',
        existingCover: insInputs.existingCriticalIllnessCover,
        targetCover: ins.recommendedCriticalIllnessCover,
        additionalNeeded: ins.netCriticalIllnessGap,
        note: '3.5-Yr living expense buffer during recovery',
      ),
      RoadmapInsuranceRow(
        coverType: 'Personal Accident (PA)',
        existingCover: insInputs.existingPersonalAccidentCover,
        targetCover: ins.recommendedPersonalAccidentCover,
        additionalNeeded: ins.netPersonalAccidentGap,
        note: 'Protects monthly SIP/EPF income engine',
      ),
    ];

    final pillarScores = <RoadmapPillarItem>[
      RoadmapPillarItem(
        name: '1. Net Unencumbered Corpus & SWR',
        score: drps.pillar1Score.round(),
        maxScore: 30,
      ),
      RoadmapPillarItem(
        name: '2. Sequence-of-Returns & Bucket Liquidity',
        score: drps.pillar2Score.round(),
        maxScore: 20,
      ),
      RoadmapPillarItem(
        name: '3. Three-Layer Healthcare Defense',
        score: drps.pillar3Score.round(),
        maxScore: 20,
      ),
      RoadmapPillarItem(
        name: '4. Debt & Household Claims Ring-Fence',
        score: drps.pillar4Score.round(),
        maxScore: 10,
      ),
      RoadmapPillarItem(
        name: '5. Longevity, Inflation & Spousal Horizon',
        score: drps.pillar5Score.round(),
        maxScore: 10,
      ),
      RoadmapPillarItem(
        name: '6. Estate, Nomination & Purpose Hygiene',
        score: drps.pillar6Score.round(),
        maxScore: 10,
      ),
    ];

    final topActions = drps.topRecommendations
        .map((a) => '${a.title} (+${a.scoreBoost} pts)')
        .toList();

    // Build Dynamic 4-Phase Execution Roadmap
    final phase1Actions = <String>[];
    if (ins.additionalTermCoverRecommended > 0) {
      phase1Actions.add(
        'Purchase ${CurrencyFormatter.formatCompactINR(ins.additionalTermCoverRecommended)} additional Term Life cover (${ins.recommendedTermTenureYears}-Yr term, est. ~${CurrencyFormatter.formatINR(ins.estimatedAdditionalTermPremiumAnnual)}/yr).',
      );
    } else {
      phase1Actions.add(
        'Maintain existing ${CurrencyFormatter.formatCompactINR(insInputs.existingTermLifeCover)} Term Life policy (sufficient for your $yrs-Yr projection).',
      );
    }

    if (ins.totalAdditionalHealthCoverRecommended > 0) {
      phase1Actions.add(
        'Upgrade retail health stack: ${ins.healthRecommendationHeadline} (est. +${CurrencyFormatter.formatINR(ins.estimatedAdditionalHealthPremiumAnnual)}/yr) to start 24–36 month PED waiting clocks immediately.',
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
        'Ring-fence ${CurrencyFormatter.formatCompactINR(dash.totalMilestoneExpenses)} for life milestones via dedicated ${CurrencyFormatter.formatINR(dash.milestoneMonthlySipNeeded)}/mo sinking fund SIP.',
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
      'Maintain ${CurrencyFormatter.formatINR(ins.totalAnnualHealthcareBudget)}/yr dedicated healthcare budget (premiums + out-of-pocket medical reserve).',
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
        title: 'Compound Capital & Ring-Fence Goals',
        actions: phase2Actions,
      ),
      RoadmapPhase(
        phaseCode: 'PHASE 03',
        timeframe: yrs <= 2 ? 'Pre-Exit Window' : 'Years $preFireStart–$yrs',
        title: 'Build Sequence-of-Returns Shield',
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
      totalMilestoneExpenses: dash.totalMilestoneExpenses,
      milestoneMonthlySipNeeded: dash.milestoneMonthlySipNeeded,
      debtBufferProjected: debtBucket.accumulatedDebtBucket,
      desiScore: drps.totalScore.round(),
      desiTierTitle: drps.tier.title,
      pillarScores: pillarScores,
      topDesiActions: topActions,
      insuranceRows: insuranceRows,
      additionalTermCoverNeeded: ins.additionalTermCoverRecommended,
      recommendedTermTenureYears: ins.recommendedTermTenureYears,
      additionalHealthBaseNeeded: ins.additionalHealthBaseRecommended,
      additionalHealthSuperTopUpNeeded:
          ins.additionalHealthSuperTopUpRecommended,
      totalAdditionalHealthNeeded: ins.totalAdditionalHealthCoverRecommended,
      totalAnnualPremiumOutlay: ins.totalAnnualPremiumOutlay,
      pedGuidance: ins.pedWaitingPeriodGuidance,
      termHeadline: ins.termRecommendationHeadline,
      healthHeadline: ins.healthRecommendationHeadline,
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

    buf.writeln('## 3. Desi Retirement 6-Pillar Audit (${r.desiScore}/100)');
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
}
