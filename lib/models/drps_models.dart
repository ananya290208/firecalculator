import 'package:flutter/material.dart';

enum DrpsTier {
  fortress, // 85 - 100 (Independence Ready)
  substantiallyPrepared, // 70 - 84 (Steady & Advancing)
  partiallyShielded, // 50 - 69 (Building Momentum)
  highFragility, // < 50 (Early Foundation)
}

extension DrpsTierDetails on DrpsTier {
  String get title {
    switch (this) {
      case DrpsTier.fortress:
        return 'Independence Ready';
      case DrpsTier.substantiallyPrepared:
        return 'Steady & Advancing';
      case DrpsTier.partiallyShielded:
        return 'Building Momentum';
      case DrpsTier.highFragility:
        return 'Early Foundation';
    }
  }

  String get subtitle {
    switch (this) {
      case DrpsTier.fortress:
        return 'All-Weather Readiness (Score 85–100)';
      case DrpsTier.substantiallyPrepared:
        return 'Solid Base, Few Refinements Left (Score 70–84)';
      case DrpsTier.partiallyShielded:
        return 'Exposed to Key Household Risks (Score 50–69)';
      case DrpsTier.highFragility:
        return 'Needs Core Restructuring (Score < 50)';
    }
  }

  Color get color {
    switch (this) {
      case DrpsTier.fortress:
        return const Color(0xFF047857); // Institutional Emerald
      case DrpsTier.substantiallyPrepared:
        return const Color(0xFF0F766E); // Forest Teal
      case DrpsTier.partiallyShielded:
        return const Color(0xFFD97706); // Amber
      case DrpsTier.highFragility:
        return const Color(0xFFDC2626); // Crimson
    }
  }

  Color get bgColor {
    switch (this) {
      case DrpsTier.fortress:
        return const Color(0xFFECFDF5);
      case DrpsTier.substantiallyPrepared:
        return const Color(0xFFF0FDFA);
      case DrpsTier.partiallyShielded:
        return const Color(0xFFFFFBEB);
      case DrpsTier.highFragility:
        return const Color(0xFFFEF2F2);
    }
  }
}

class DrpsInputs {
  /// Manual override for ring-fenced family/milestone goals (₹)
  /// If null, auto-defaults to milestone summary total.
  final double? manualRingFencedGoals;

  /// Manual override for debt/arbitrage bucket balance (₹)
  /// If null, auto-defaults to cash & deposits from physical assets or debt bucket.
  final double? manualDebtBucketBalance;

  // Pillar 3: Three-Layer Healthcare Defense Toggles
  final bool hasIndependentHealthCover; // +8 pts (Family Floater outside employer)
  final bool hasSuperTopUp25L; // +6 pts (Super Top-up >= ₹25L)
  final bool hasDedicatedMedicalBuffer; // +6 pts (Buffer & premiums in FIRE expenses)

  // Pillar 4: Debt & Household Claims
  final bool hasRingFencedMilestones; // +5 pts (Parents/Children milestones ring-fenced)

  // Pillar 5: Longevity & Inflation
  final bool hasSpousalLongevityModeled; // +5 pts (Spousal longevity to age 85+)

  // Pillar 6: Estate, Nomination & Purpose
  final bool hasUpdatedNominationsAndWill; // +5 pts (Nominations & Will registered)
  final bool hasPostFirePurposePlan; // +5 pts (Routine & purpose defined)

  const DrpsInputs({
    this.manualRingFencedGoals,
    this.manualDebtBucketBalance,
    this.hasIndependentHealthCover = true,
    this.hasSuperTopUp25L = true,
    this.hasDedicatedMedicalBuffer = true,
    this.hasRingFencedMilestones = true,
    this.hasSpousalLongevityModeled = true,
    this.hasUpdatedNominationsAndWill = false,
    this.hasPostFirePurposePlan = true,
  });

  DrpsInputs copyWith({
    double? manualRingFencedGoals,
    double? manualDebtBucketBalance,
    bool? hasIndependentHealthCover,
    bool? hasSuperTopUp25L,
    bool? hasDedicatedMedicalBuffer,
    bool? hasRingFencedMilestones,
    bool? hasSpousalLongevityModeled,
    bool? hasUpdatedNominationsAndWill,
    bool? hasPostFirePurposePlan,
  }) {
    return DrpsInputs(
      manualRingFencedGoals:
          manualRingFencedGoals ?? this.manualRingFencedGoals,
      manualDebtBucketBalance:
          manualDebtBucketBalance ?? this.manualDebtBucketBalance,
      hasIndependentHealthCover:
          hasIndependentHealthCover ?? this.hasIndependentHealthCover,
      hasSuperTopUp25L: hasSuperTopUp25L ?? this.hasSuperTopUp25L,
      hasDedicatedMedicalBuffer:
          hasDedicatedMedicalBuffer ?? this.hasDedicatedMedicalBuffer,
      hasRingFencedMilestones:
          hasRingFencedMilestones ?? this.hasRingFencedMilestones,
      hasSpousalLongevityModeled:
          hasSpousalLongevityModeled ?? this.hasSpousalLongevityModeled,
      hasUpdatedNominationsAndWill:
          hasUpdatedNominationsAndWill ?? this.hasUpdatedNominationsAndWill,
      hasPostFirePurposePlan:
          hasPostFirePurposePlan ?? this.hasPostFirePurposePlan,
    );
  }
}

class DrpsActionItem {
  final int priority;
  final String priorityLabel; // 'P1 HIGH IMPACT', 'P2 CRITICAL DEFENSE', etc.
  final String title;
  final String description;
  final int scoreBoost; // e.g. +8, +5
  final String pillarName;
  final IconData icon;

  const DrpsActionItem({
    required this.priority,
    required this.priorityLabel,
    required this.title,
    required this.description,
    required this.scoreBoost,
    required this.pillarName,
    required this.icon,
  });
}

class DrpsResults {
  final double totalScore; // 0 to 100
  final DrpsTier tier;

  // Pillar 1: Net Unencumbered Corpus & SWR (30 pts)
  final double pillar1Score;
  final double pillar1Max;
  final double netUnencumberedCorpus;
  final double totalProjectedCorpus;
  final double ringFencedGoalsAmount;
  final double postFireEmiPv;
  final double futureAnnualExpenses;
  final double netCorpusMultiple; // Net_Corpus / Future_Annual_Exp

  // Pillar 2: Sequence-of-Returns & Bucket Liquidity (20 pts)
  final double pillar2Score;
  final double pillar2Max;
  final double debtBucketBalance;
  final double yearsCovered;
  final double target3YearsAmount;
  final double debtBucketShortfall;

  // Pillar 3: Three-Layer Healthcare Defense (20 pts)
  final double pillar3Score;
  final double pillar3Max;
  final bool hasIndependentHealthCover;
  final bool hasSuperTopUp25L;
  final bool hasDedicatedMedicalBuffer;

  // Pillar 4: Debt & Household Claims Ring-Fence (10 pts)
  final double pillar4Score;
  final double pillar4Max;
  final bool hasZeroPostFireEmis;
  final int postFireEmiMonths;
  final bool hasRingFencedMilestones;

  // Pillar 5: Longevity, Inflation & Spousal Horizon (10 pts)
  final double pillar5Score;
  final double pillar5Max;
  final bool hasAdequateInflationRate;
  final double inflationRate;
  final bool hasSpousalLongevityModeled;

  // Pillar 6: Estate, Nomination & Purpose Hygiene (10 pts)
  final double pillar6Score;
  final double pillar6Max;
  final bool hasUpdatedNominationsAndWill;
  final bool hasPostFirePurposePlan;

  // Dynamic recommendations: top 3 prioritized action items
  final List<DrpsActionItem> topRecommendations;

  const DrpsResults({
    required this.totalScore,
    required this.tier,
    required this.pillar1Score,
    this.pillar1Max = 30.0,
    required this.netUnencumberedCorpus,
    required this.totalProjectedCorpus,
    required this.ringFencedGoalsAmount,
    required this.postFireEmiPv,
    required this.futureAnnualExpenses,
    required this.netCorpusMultiple,
    required this.pillar2Score,
    this.pillar2Max = 20.0,
    required this.debtBucketBalance,
    required this.yearsCovered,
    required this.target3YearsAmount,
    required this.debtBucketShortfall,
    required this.pillar3Score,
    this.pillar3Max = 20.0,
    required this.hasIndependentHealthCover,
    required this.hasSuperTopUp25L,
    required this.hasDedicatedMedicalBuffer,
    required this.pillar4Score,
    this.pillar4Max = 10.0,
    required this.hasZeroPostFireEmis,
    required this.postFireEmiMonths,
    required this.hasRingFencedMilestones,
    required this.pillar5Score,
    this.pillar5Max = 10.0,
    required this.hasAdequateInflationRate,
    required this.inflationRate,
    required this.hasSpousalLongevityModeled,
    required this.pillar6Score,
    this.pillar6Max = 10.0,
    required this.hasUpdatedNominationsAndWill,
    required this.hasPostFirePurposePlan,
    required this.topRecommendations,
  });
}
