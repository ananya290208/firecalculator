import 'dart:math';
import 'package:flutter/material.dart';
import '../models/drps_models.dart';
import '../models/fire_inputs.dart';
import '../models/fire_results.dart';
import '../models/liabilities_emi_models.dart';
import '../models/milestone_expense_models.dart';
import '../models/physical_assets_models.dart';

class DrpsService {
  static DrpsResults calculate({
    required DrpsInputs drpsInputs,
    required FireInputs fireInputs,
    required FireResults fireResults,
    required LiabilitiesEmiResults emiResults,
    required PhysicalAssetsResults physicalResults,
    required MilestoneExpensesSummary milestoneSummary,
  }) {
    final double annualExp = fireResults.futureAnnualExpenses;

    // -------------------------------------------------------------------------
    // PILLAR 1: Net Unencumbered Corpus & SWR (Max 30 pts)
    // -------------------------------------------------------------------------
    final double ringFenced = drpsInputs.manualRingFencedGoals ??
        milestoneSummary.totalTargetAmount;
    final double emiPv = emiResults.postRetirementEmiPv;
    final double totalCorpus = fireResults.totalProjectedCorpus;
    final double netCorpus = max(0.0, totalCorpus - ringFenced - emiPv);

    final double multiple = annualExp > 0 ? (netCorpus / annualExp) : 0.0;
    double p1Score = 0.0;
    if (annualExp <= 0) {
      p1Score = 0.0;
    } else if (netCorpus >= 30.0 * annualExp) {
      p1Score = 30.0;
    } else if (netCorpus >= 25.0 * annualExp) {
      p1Score = 22.0;
    } else if (netCorpus >= 20.0 * annualExp) {
      p1Score = 12.0;
    } else {
      p1Score = max(0.0, (netCorpus / (20.0 * annualExp)) * 12.0);
    }
    p1Score = double.parse(p1Score.toStringAsFixed(1));

    // -------------------------------------------------------------------------
    // PILLAR 2: Sequence-of-Returns & Bucket Liquidity (Max 20 pts)
    // -------------------------------------------------------------------------
    final double debtBucket = drpsInputs.manualDebtBucketBalance ??
        physicalResults.totalCashAndDeposits;
    final double yearsCovered =
        annualExp > 0 ? (debtBucket / annualExp) : 0.0;
    final double target3Yrs = annualExp * 3.0;
    final double debtShortfall = max(0.0, target3Yrs - debtBucket);

    double p2Score = 0.0;
    if (yearsCovered >= 3.0) {
      p2Score = 20.0;
    } else if (yearsCovered >= 1.5) {
      p2Score = 12.0;
    } else if (yearsCovered > 0.0) {
      p2Score = 5.0;
    } else {
      p2Score = 0.0;
    }

    // -------------------------------------------------------------------------
    // PILLAR 3: Three-Layer Healthcare Defense (Max 20 pts)
    // -------------------------------------------------------------------------
    double p3Score = 0.0;
    if (drpsInputs.hasIndependentHealthCover) p3Score += 8.0;
    if (drpsInputs.hasSuperTopUp25L) p3Score += 6.0;
    if (drpsInputs.hasDedicatedMedicalBuffer) p3Score += 6.0;

    // -------------------------------------------------------------------------
    // PILLAR 4: Debt & Household Claims Ring-Fence (Max 10 pts)
    // -------------------------------------------------------------------------
    final bool zeroPostFireEmis = emiResults.postRetirementEmiMonths == 0 ||
        emiResults.postRetirementEmiPv <= 0;
    double p4Score = 0.0;
    if (zeroPostFireEmis) p4Score += 5.0;
    if (drpsInputs.hasRingFencedMilestones) p4Score += 5.0;

    // -------------------------------------------------------------------------
    // PILLAR 5: Longevity, Inflation & Spousal Horizon (Max 10 pts)
    // -------------------------------------------------------------------------
    final bool adequateInflation = fireInputs.expectedInflationRate >= 0.0599; // >= 6.0%
    double p5Score = 0.0;
    if (adequateInflation) p5Score += 5.0;
    if (drpsInputs.hasSpousalLongevityModeled) p5Score += 5.0;

    // -------------------------------------------------------------------------
    // PILLAR 6: Estate, Nomination & Purpose Hygiene (Max 10 pts)
    // -------------------------------------------------------------------------
    double p6Score = 0.0;
    if (drpsInputs.hasUpdatedNominationsAndWill) p6Score += 5.0;
    if (drpsInputs.hasPostFirePurposePlan) p6Score += 5.0;

    // -------------------------------------------------------------------------
    // TOTAL SCORE & TIER
    // -------------------------------------------------------------------------
    final double rawTotal =
        p1Score + p2Score + p3Score + p4Score + p5Score + p6Score;
    final double totalScore = double.parse(rawTotal.clamp(0.0, 100.0).toStringAsFixed(1));

    DrpsTier tier;
    if (totalScore >= 85.0) {
      tier = DrpsTier.fortress;
    } else if (totalScore >= 70.0) {
      tier = DrpsTier.substantiallyPrepared;
    } else if (totalScore >= 50.0) {
      tier = DrpsTier.partiallyShielded;
    } else {
      tier = DrpsTier.highFragility;
    }

    // -------------------------------------------------------------------------
    // DYNAMIC RECOMMENDATIONS ENGINE (Top 3 Prioritized Action Items)
    // -------------------------------------------------------------------------
    final recommendations = <DrpsActionItem>[];

    // Rec 1: Health Base Cover
    if (!drpsInputs.hasIndependentHealthCover) {
      recommendations.add(const DrpsActionItem(
        priority: 1,
        priorityLabel: 'P1 CRITICAL DEFENSE',
        title: 'Acquire Standalone Retail Health Floater',
        description:
            'Secure a ₹10L–₹15L independent family health policy outside employer cover to elapse pre-existing disease waiting periods before FIRE.',
        scoreBoost: 8,
        pillarName: 'Healthcare Defense',
        icon: Icons.health_and_safety_rounded,
      ));
    }

    // Rec 2: Sequence of Returns Bucket
    if (p2Score < 20.0) {
      final double neededFor3Y = target3Yrs - debtBucket;
      final String neededStr = neededFor3Y > 0
          ? 'Add ₹${(neededFor3Y / 100000.0).toStringAsFixed(1)}L to your 7% Debt/Arbitrage bucket'
          : 'Fund your 7% Debt/Arbitrage bucket';
      recommendations.add(DrpsActionItem(
        priority: p2Score == 0 ? 1 : 2,
        priorityLabel: p2Score == 0 ? 'P1 HIGH IMPACT' : 'P2 SEQUENCE RISK',
        title: 'Build 3-Year Sequence-of-Returns Debt Buffer',
        description:
            '$neededStr to insulate equity withdrawals against post-FIRE market downturns.',
        scoreBoost: (20.0 - p2Score).toInt(),
        pillarName: 'Sequence-of-Returns & Liquidity',
        icon: Icons.shield_rounded,
      ));
    }

    // Rec 3: Net Unencumbered Corpus SWR gap
    if (p1Score < 30.0) {
      if (multiple < 25.0) {
        final double gapTo25x = (25.0 * annualExp) - netCorpus;
        recommendations.add(DrpsActionItem(
          priority: 1,
          priorityLabel: 'P1 CAPITAL ADEQUACY',
          title: 'Reach 25x Net Unencumbered Corpus Target',
          description:
              'Expand investable corpus by ₹${(gapTo25x / 10000000.0).toStringAsFixed(2)} Cr (or reduce ring-fenced commitments) to clear the baseline 25x threshold.',
          scoreBoost: (22.0 - p1Score).clamp(4.0, 10.0).toInt(),
          pillarName: 'Net Unencumbered Corpus & SWR',
          icon: Icons.account_balance_rounded,
        ));
      } else {
        final double gapTo30x = (30.0 * annualExp) - netCorpus;
        recommendations.add(DrpsActionItem(
          priority: 2,
          priorityLabel: 'P2 FORTRESS EXPANSION',
          title: 'Achieve 30x Bulletproof Independence',
          description:
              'Bridge remaining ₹${(gapTo30x / 10000000.0).toStringAsFixed(2)} Cr gap to unlock full 30x perpetuity withdrawal security.',
          scoreBoost: 8,
          pillarName: 'Net Unencumbered Corpus & SWR',
          icon: Icons.trending_up_rounded,
        ));
      }
    }

    // Rec 4: Post-FIRE EMI Overhang
    if (!zeroPostFireEmis) {
      recommendations.add(DrpsActionItem(
        priority: 1,
        priorityLabel: 'P1 DEBT OVERHANG',
        title: 'Pre-pay Post-Retirement Loan Principal',
        description:
            'Eliminate ${emiResults.postRetirementEmiMonths} months of post-FIRE debt overhang (PV ₹${(emiPv / 100000.0).toStringAsFixed(1)}L) to prevent fixed EMIs from draining retirement income.',
        scoreBoost: 5,
        pillarName: 'Debt & Claims Ring-Fence',
        icon: Icons.money_off_csred_rounded,
      ));
    }

    // Rec 5: Super Top-Up
    if (!drpsInputs.hasSuperTopUp25L) {
      recommendations.add(const DrpsActionItem(
        priority: 2,
        priorityLabel: 'P2 CATASTROPHIC SHIELD',
        title: 'Layer ₹25L–₹50L Super Top-Up Health Policy',
        description:
            'Pair a high-deductible super top-up with your base floater to protect core equity assets against metro tertiary medical inflation.',
        scoreBoost: 6,
        pillarName: 'Healthcare Defense',
        icon: Icons.security_rounded,
      ));
    }

    // Rec 6: Estate & Nominations
    if (!drpsInputs.hasUpdatedNominationsAndWill) {
      recommendations.add(const DrpsActionItem(
        priority: 3,
        priorityLabel: 'P3 LEGAL HYGIENE',
        title: 'Register Will & Update 100% Nominations',
        description:
            'Verify legal nominees across all Mutual Fund folios, EPF accounts, and bank accounts, and draft a registered testamentary Will.',
        scoreBoost: 5,
        pillarName: 'Estate & Hygiene',
        icon: Icons.assignment_turned_in_rounded,
      ));
    }

    // Rec 7: Inflation Stress Test
    if (!adequateInflation) {
      recommendations.add(DrpsActionItem(
        priority: 2,
        priorityLabel: 'P2 ASSUMPTION REALISM',
        title: 'Model Realistic Inflation at >= 6.0%',
        description:
            'Current inflation assumption (${(fireInputs.expectedInflationRate * 100).toStringAsFixed(1)}%) is under-modeled for Indian metro healthcare and lifestyle escalation.',
        scoreBoost: 5,
        pillarName: 'Longevity & Inflation',
        icon: Icons.price_change_rounded,
      ));
    }

    // Rec 8: Spousal Longevity
    if (!drpsInputs.hasSpousalLongevityModeled) {
      recommendations.add(const DrpsActionItem(
        priority: 2,
        priorityLabel: 'P2 SPONSORSHIP CONTINUITY',
        title: 'Model Joint Spousal Cashflow to Age 85+',
        description:
            'Ensure retirement corpus modeling accounts for survivorship horizon and escalating late-life geriatric care outlays.',
        scoreBoost: 5,
        pillarName: 'Longevity & Inflation',
        icon: Icons.people_alt_rounded,
      ));
    }

    // Rec 9: Purpose Plan
    if (!drpsInputs.hasPostFirePurposePlan) {
      recommendations.add(const DrpsActionItem(
        priority: 3,
        priorityLabel: 'P3 PURPOSE ARCHITECTURE',
        title: 'Structure Post-FIRE Active Purpose Plan',
        description:
            'Define structured consulting, mentoring, fitness routines, and creative interests for long-term psychological fulfillment.',
        scoreBoost: 5,
        pillarName: 'Purpose & Hygiene',
        icon: Icons.self_improvement_rounded,
      ));
    }

    // Sort by priority ascending, then by scoreBoost descending
    recommendations.sort((a, b) {
      final pCmp = a.priority.compareTo(b.priority);
      if (pCmp != 0) return pCmp;
      return b.scoreBoost.compareTo(a.scoreBoost);
    });

    final top3 = recommendations.take(3).toList();

    return DrpsResults(
      totalScore: totalScore,
      tier: tier,
      pillar1Score: p1Score,
      pillar1Max: 30.0,
      netUnencumberedCorpus: netCorpus,
      totalProjectedCorpus: totalCorpus,
      ringFencedGoalsAmount: ringFenced,
      postFireEmiPv: emiPv,
      futureAnnualExpenses: annualExp,
      netCorpusMultiple: double.parse(multiple.toStringAsFixed(2)),
      pillar2Score: p2Score,
      pillar2Max: 20.0,
      debtBucketBalance: debtBucket,
      yearsCovered: double.parse(yearsCovered.toStringAsFixed(2)),
      target3YearsAmount: target3Yrs,
      debtBucketShortfall: debtShortfall,
      pillar3Score: p3Score,
      pillar3Max: 20.0,
      hasIndependentHealthCover: drpsInputs.hasIndependentHealthCover,
      hasSuperTopUp25L: drpsInputs.hasSuperTopUp25L,
      hasDedicatedMedicalBuffer: drpsInputs.hasDedicatedMedicalBuffer,
      pillar4Score: p4Score,
      pillar4Max: 10.0,
      hasZeroPostFireEmis: zeroPostFireEmis,
      postFireEmiMonths: emiResults.postRetirementEmiMonths,
      hasRingFencedMilestones: drpsInputs.hasRingFencedMilestones,
      pillar5Score: p5Score,
      pillar5Max: 10.0,
      hasAdequateInflationRate: adequateInflation,
      inflationRate: fireInputs.expectedInflationRate,
      hasSpousalLongevityModeled: drpsInputs.hasSpousalLongevityModeled,
      pillar6Score: p6Score,
      pillar6Max: 10.0,
      hasUpdatedNominationsAndWill: drpsInputs.hasUpdatedNominationsAndWill,
      hasPostFirePurposePlan: drpsInputs.hasPostFirePurposePlan,
      topRecommendations: top3,
    );
  }
}
