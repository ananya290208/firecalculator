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
        priorityLabel: 'P1 ESSENTIAL COVER',
        title: 'Get a Standalone Retail Health Floater',
        description:
            'Start a ₹10L–₹15L personal family health policy outside employer insurance so pre-existing condition waiting periods finish before you exit work.',
        scoreBoost: 8,
        pillarName: 'Medical & Health Shield',
        icon: Icons.health_and_safety_rounded,
      ));
    }

    // Rec 2: Cashflow Runway / Market Cushion
    if (p2Score < 20.0) {
      final double neededFor3Y = target3Yrs - debtBucket;
      final String neededStr = neededFor3Y > 0
          ? 'Add ₹${(neededFor3Y / 100000.0).toStringAsFixed(1)}L to your liquid/arbitrage debt reserve'
          : 'Fund your liquid/arbitrage debt reserve';
      recommendations.add(DrpsActionItem(
        priority: p2Score == 0 ? 1 : 2,
        priorityLabel: p2Score == 0 ? 'P1 CASH RUNWAY' : 'P2 MARKET CUSHION',
        title: 'Build a 3-Year Cashflow Cushion',
        description:
            '$neededStr so you never have to sell equity funds during an early retirement downturn.',
        scoreBoost: (20.0 - p2Score).toInt(),
        pillarName: 'Cashflow Runway & Market Cushion',
        icon: Icons.shield_rounded,
      ));
    }

    // Rec 3: Free Corpus & Withdrawal Margin gap
    if (p1Score < 30.0) {
      if (multiple < 25.0) {
        final double gapTo25x = (25.0 * annualExp) - netCorpus;
        recommendations.add(DrpsActionItem(
          priority: 1,
          priorityLabel: 'P1 CORPUS DEPTH',
          title: 'Reach 25x Free Corpus Baseline',
          description:
              'Grow investable wealth by ₹${(gapTo25x / 10000000.0).toStringAsFixed(2)} Cr (or pare back earmarked commitments) to cross the 25x baseline.',
          scoreBoost: (22.0 - p1Score).clamp(4.0, 10.0).toInt(),
          pillarName: 'Free Corpus & Withdrawal Margin',
          icon: Icons.account_balance_rounded,
        ));
      } else {
        final double gapTo30x = (30.0 * annualExp) - netCorpus;
        recommendations.add(DrpsActionItem(
          priority: 2,
          priorityLabel: 'P2 SAFETY MARGIN',
          title: 'Build Toward 30x All-Weather Corpus',
          description:
              'Close the remaining ₹${(gapTo30x / 10000000.0).toStringAsFixed(2)} Cr gap to unlock a 3.33% withdrawal cushion for multi-decade stability.',
          scoreBoost: 8,
          pillarName: 'Free Corpus & Withdrawal Margin',
          icon: Icons.trending_up_rounded,
        ));
      }
    }

    // Rec 4: Post-FIRE EMI Overhang
    if (!zeroPostFireEmis) {
      recommendations.add(DrpsActionItem(
        priority: 1,
        priorityLabel: 'P1 LOAN CLEARANCE',
        title: 'Clear Loans Before Retirement Year',
        description:
            'Close ${emiResults.postRetirementEmiMonths} months of post-retirement EMIs (PV ₹${(emiPv / 100000.0).toStringAsFixed(1)}L) so fixed loan outflows do not strain retirement cashflow.',
        scoreBoost: 5,
        pillarName: 'Debt-Free Exit & Family Goals',
        icon: Icons.money_off_csred_rounded,
      ));
    }

    // Rec 5: Super Top-Up
    if (!drpsInputs.hasSuperTopUp25L) {
      recommendations.add(const DrpsActionItem(
        priority: 2,
        priorityLabel: 'P2 MAJOR MEDICAL SHIELD',
        title: 'Add a ₹25L–₹50L Super Top-Up Health Cover',
        description:
            'Pair a high-deductible super top-up with your base floater to keep large metro hospital bills away from your equity portfolio.',
        scoreBoost: 6,
        pillarName: 'Medical & Health Shield',
        icon: Icons.security_rounded,
      ));
    }

    // Rec 6: Legacy Paperwork & Nominations
    if (!drpsInputs.hasUpdatedNominationsAndWill) {
      recommendations.add(const DrpsActionItem(
        priority: 3,
        priorityLabel: 'P3 LEGACY READINESS',
        title: 'Complete Nominations & Draft a Will',
        description:
            'Confirm nominees across all Mutual Fund folios, EPF, Demat, and bank accounts, and put a simple registered Will in place.',
        scoreBoost: 5,
        pillarName: 'Legacy Paperwork & Next Chapter',
        icon: Icons.assignment_turned_in_rounded,
      ));
    }

    // Rec 7: Inflation Stress Test
    if (!adequateInflation) {
      recommendations.add(DrpsActionItem(
        priority: 2,
        priorityLabel: 'P2 INFLATION CHECK',
        title: 'Model Realistic Inflation at >= 6.0%',
        description:
            'Current inflation assumption (${(fireInputs.expectedInflationRate * 100).toStringAsFixed(1)}%) is low for Indian metro household and healthcare cost growth.',
        scoreBoost: 5,
        pillarName: 'Inflation & Multi-Decade Horizon',
        icon: Icons.price_change_rounded,
      ));
    }

    // Rec 8: Spousal Longevity
    if (!drpsInputs.hasSpousalLongevityModeled) {
      recommendations.add(const DrpsActionItem(
        priority: 2,
        priorityLabel: 'P2 SPOUSAL HORIZON',
        title: 'Plan Joint Spousal Cashflow to Age 85+',
        description:
            'Stretch retirement cashflow planning across both partners’ lifespans, accounting for higher late-life care expenses.',
        scoreBoost: 5,
        pillarName: 'Inflation & Multi-Decade Horizon',
        icon: Icons.people_alt_rounded,
      ));
    }

    // Rec 9: Next-Chapter Plan
    if (!drpsInputs.hasPostFirePurposePlan) {
      recommendations.add(const DrpsActionItem(
        priority: 3,
        priorityLabel: 'P3 NEXT-CHAPTER PLAN',
        title: 'Map Your Post-Career Routine & Interests',
        description:
            'Outline advisory work, mentoring, fitness habits, and creative pursuits so life after full-time work stays energizing.',
        scoreBoost: 5,
        pillarName: 'Legacy Paperwork & Next Chapter',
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
