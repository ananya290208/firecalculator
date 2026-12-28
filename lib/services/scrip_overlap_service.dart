import 'dart:math' as math;
import '../models/mf_scrip_holding.dart';

/// Classification of how many selected funds hold a given equity scrip.
enum ScripCrowdingTier {
  /// Held by exactly 1 fund in the selected set.
  unique,

  /// Held by exactly 2 funds in the selected set.
  shared,

  /// Held by 3 or more funds in the selected set.
  crowded,
}

extension ScripCrowdingTierLabel on ScripCrowdingTier {
  String get label {
    switch (this) {
      case ScripCrowdingTier.unique:
        return 'Unique (1 fund)';
      case ScripCrowdingTier.shared:
        return 'Shared (2 funds)';
      case ScripCrowdingTier.crowded:
        return 'Crowded (3+ funds)';
    }
  }
}

/// Pairs a resolved [SchemePortfolioSnapshot] with an optional [UserFundPosition]
/// so UI display names and CAS rupee amounts are preserved accurately.
class FundPortfolioEntry {
  final SchemePortfolioSnapshot snapshot;
  final UserFundPosition? position;

  const FundPortfolioEntry({
    required this.snapshot,
    this.position,
  });

  /// Exact display name from [UserFundPosition] when provided, else snapshot name.
  String get displayName {
    final posName = position?.schemeName.trim();
    if (posName != null && posName.isNotEmpty) return posName;
    return snapshot.schemeName;
  }

  double? get currentValueInr => position?.currentValueInr;

  double? get weightOverridePct => position?.weightOverridePct;
}

/// Per-scrip overlap breakdown between two mutual funds (Fund A and Fund B).
class SharedScripOverlap {
  final String canonicalKey;
  final String isin;
  final String ticker;
  final String companyName;
  final String? sector;
  final double weightInFundAPct;
  final double weightInFundBPct;

  /// Pairwise overlap contribution: `min(weightInFundAPct, weightInFundBPct)`.
  final double overlapWeightPct;

  /// Absolute weight difference between Fund A and Fund B.
  final double weightDifferencePct;

  const SharedScripOverlap({
    required this.canonicalKey,
    required this.isin,
    required this.ticker,
    required this.companyName,
    this.sector,
    required this.weightInFundAPct,
    required this.weightInFundBPct,
    required this.overlapWeightPct,
    required this.weightDifferencePct,
  });
}

/// Complete pairwise overlap analysis between Fund A and Fund B.
class PairwiseOverlapResult {
  final SchemePortfolioSnapshot fundA;
  final SchemePortfolioSnapshot fundB;
  final String displayNameA;
  final String displayNameB;

  /// Sum of `min(weightA_pct, weightB_pct)` across shared equity scrips (`0.0..100.0`).
  final double totalOverlapPct;

  /// Common equity holdings sorted descending by [SharedScripOverlap.overlapWeightPct].
  final List<SharedScripOverlap> commonHoldings;

  /// Equity scrips held only by Fund A (not in Fund B), sorted descending by weight.
  final List<ScripWeight> uniqueToFundA;

  /// Equity scrips held only by Fund B (not in Fund A), sorted descending by weight.
  final List<ScripWeight> uniqueToFundB;

  /// Total weight % of Fund A equity scrips unique to Fund A.
  final double uniqueWeightFundAPct;

  /// Total weight % of Fund B equity scrips unique to Fund B.
  final double uniqueWeightFundBPct;

  /// Total equity scrip count in Fund A and Fund B.
  final int fundAEquityCount;
  final int fundBEquityCount;

  /// Overlap contribution grouped by sector (descending by overlap %).
  final Map<String, double> sectorOverlapPct;

  const PairwiseOverlapResult({
    required this.fundA,
    required this.fundB,
    required this.displayNameA,
    required this.displayNameB,
    required this.totalOverlapPct,
    required this.commonHoldings,
    required this.uniqueToFundA,
    required this.uniqueToFundB,
    required this.uniqueWeightFundAPct,
    required this.uniqueWeightFundBPct,
    required this.fundAEquityCount,
    required this.fundBEquityCount,
    required this.sectorOverlapPct,
  });

  int get commonHoldingsCount => commonHoldings.length;
}

/// Allocation of a specific scrip inside one of the selected funds.
class FundScripAllocation {
  final int fundIndex;
  final String schemeCodeOrId;
  final String fundDisplayName;
  final double weightPct;
  final double? rupeeExposureInr;

  const FundScripAllocation({
    required this.fundIndex,
    required this.schemeCodeOrId,
    required this.fundDisplayName,
    required this.weightPct,
    this.rupeeExposureInr,
  });
}

/// Consolidated multi-fund exposure & crowding status for a single equity scrip.
class ConsolidatedScripExposure {
  final String canonicalKey;
  final String isin;
  final String ticker;
  final String companyName;
  final String? sector;

  /// Number of selected funds holding this scrip.
  final int fundCount;

  /// Crowding classification (`1` = Unique, `2` = Shared, `3+` = Crowded).
  final ScripCrowdingTier crowdingTier;

  /// Per-fund weights (and optional rupee exposures) for every fund holding this scrip.
  final List<FundScripAllocation> fundAllocations;

  /// Consolidated rupee exposure: `sum(fundValue * scripWeightPct / 100.0)`
  /// when at least one fund provides a positive [UserFundPosition.currentValueInr].
  final double? consolidatedExposureInr;

  /// True portfolio fraction (`0.0..1.0`):
  /// `sum(fundValue * scripWeightPct / 100.0) / totalPortfolioValueInr`.
  final double? truePortfolioFraction;

  /// True portfolio percentage (`0.0..100.0`): `truePortfolioFraction * 100.0`.
  final double? truePortfolioPct;

  /// Highest weight % this scrip carries in any single selected fund.
  final double maxSingleFundWeightPct;

  const ConsolidatedScripExposure({
    required this.canonicalKey,
    required this.isin,
    required this.ticker,
    required this.companyName,
    this.sector,
    required this.fundCount,
    required this.crowdingTier,
    required this.fundAllocations,
    this.consolidatedExposureInr,
    this.truePortfolioFraction,
    this.truePortfolioPct,
    required this.maxSingleFundWeightPct,
  });
}

/// Uniqueness summary for a single fund relative to all other selected funds.
class FundUniquenessMetrics {
  final int fundIndex;
  final String schemeCodeOrId;
  final String fundDisplayName;
  final String category;
  final String asOfMonth;

  /// Sum of scrip weights in this fund NOT held by any other fund in the set.
  final double uniqueWeightPct;

  /// Sum of scrip weights in this fund held by at least one other fund in the set.
  final double sharedWeightPct;

  /// Total disclosed equity weight % in this fund.
  final double totalDisclosedEquityWeightPct;

  final int uniqueScripCount;
  final int sharedScripCount;
  final int totalEquityScripCount;
  final double? currentValueInr;

  const FundUniquenessMetrics({
    required this.fundIndex,
    required this.schemeCodeOrId,
    required this.fundDisplayName,
    required this.category,
    required this.asOfMonth,
    required this.uniqueWeightPct,
    required this.sharedWeightPct,
    required this.totalDisclosedEquityWeightPct,
    required this.uniqueScripCount,
    required this.sharedScripCount,
    required this.totalEquityScripCount,
    this.currentValueInr,
  });
}

/// Multi-fund portfolio overlap, scrip uniqueness, and CAS rupee-exposure report.
class PortfolioOverlapReport {
  final List<FundPortfolioEntry> funds;
  final List<PairwiseOverlapResult> pairwiseOverlaps;
  final List<ConsolidatedScripExposure> scrips;
  final List<FundUniquenessMetrics> perFundUniqueness;

  /// Number of distinct equity scrips held by exactly 1 fund.
  final int uniqueScripCount;

  /// Number of distinct equity scrips held by exactly 2 funds.
  final int sharedScripCount;

  /// Number of distinct equity scrips held by 3 or more funds.
  final int crowdedScripCount;

  /// Total sum of positive [UserFundPosition.currentValueInr] across selected funds,
  /// or `null` when rupee values were not provided.
  final double? totalPortfolioValueInr;

  const PortfolioOverlapReport({
    required this.funds,
    required this.pairwiseOverlaps,
    required this.scrips,
    required this.perFundUniqueness,
    required this.uniqueScripCount,
    required this.sharedScripCount,
    required this.crowdedScripCount,
    this.totalPortfolioValueInr,
  });

  int get totalDistinctEquityScrips => scrips.length;

  bool get hasRupeeExposure =>
      totalPortfolioValueInr != null && totalPortfolioValueInr! > 0;

  List<ConsolidatedScripExposure> get uniqueScrips => scrips
      .where((s) => s.crowdingTier == ScripCrowdingTier.unique)
      .toList(growable: false);

  List<ConsolidatedScripExposure> get sharedScrips => scrips
      .where((s) => s.crowdingTier == ScripCrowdingTier.shared)
      .toList(growable: false);

  List<ConsolidatedScripExposure> get crowdedScrips => scrips
      .where((s) => s.crowdingTier == ScripCrowdingTier.crowded)
      .toList(growable: false);
}

/// Pure Dart Mutual Fund Overlap & Scrip Uniqueness Engine.
///
/// Compatible with Flutter iOS, Android, Web, Windows `.exe`, and Dart VM tests.
class ScripOverlapService {
  const ScripOverlapService();

  /// Computes pairwise overlap between [fundA] and [fundB] as the sum of
  /// `min(weightA_pct, weightB_pct)` across shared equity scrips matched by
  /// `isin` (with fallback to `ticker`).
  PairwiseOverlapResult computePairwiseOverlap(
    SchemePortfolioSnapshot fundA,
    SchemePortfolioSnapshot fundB, {
    String? displayNameA,
    String? displayNameB,
  }) {
    final tickerToIsin = _buildTickerToIsinMap(<SchemePortfolioSnapshot>[
      fundA,
      fundB,
    ]);

    final mapA = _aggregateEquityHoldings(fundA, tickerToIsin);
    final mapB = _aggregateEquityHoldings(fundB, tickerToIsin);

    final common = <SharedScripOverlap>[];
    final uniqueA = <ScripWeight>[];
    final uniqueB = <ScripWeight>[];
    final sectorTotals = <String, double>{};

    double totalOverlap = 0.0;
    double uniqueWeightA = 0.0;
    double uniqueWeightB = 0.0;

    for (final entryA in mapA.entries) {
      final key = entryA.key;
      final holdingA = entryA.value;
      final holdingB = mapB[key];

      if (holdingB != null) {
        final overlap = math.min(holdingA.weightPct, holdingB.weightPct);
        totalOverlap += overlap;

        final resolvedIsin = holdingA.normalizedIsin.isNotEmpty
            ? holdingA.normalizedIsin
            : holdingB.normalizedIsin;
        final resolvedTicker = holdingA.normalizedTicker.isNotEmpty
            ? holdingA.normalizedTicker
            : holdingB.normalizedTicker;
        final resolvedCompany = holdingA.companyName.isNotEmpty
            ? holdingA.companyName
            : holdingB.companyName;
        final resolvedSector = (holdingA.sector?.isNotEmpty ?? false)
            ? holdingA.sector
            : holdingB.sector;

        common.add(
          SharedScripOverlap(
            canonicalKey: key,
            isin: resolvedIsin,
            ticker: resolvedTicker,
            companyName: resolvedCompany,
            sector: resolvedSector,
            weightInFundAPct: holdingA.weightPct,
            weightInFundBPct: holdingB.weightPct,
            overlapWeightPct: overlap,
            weightDifferencePct: (holdingA.weightPct - holdingB.weightPct).abs(),
          ),
        );

        final sectorKey =
            (resolvedSector == null || resolvedSector.trim().isEmpty)
                ? 'Other'
                : resolvedSector.trim();
        sectorTotals[sectorKey] = (sectorTotals[sectorKey] ?? 0.0) + overlap;
      } else {
        uniqueA.add(holdingA);
        uniqueWeightA += holdingA.weightPct;
      }
    }

    for (final entryB in mapB.entries) {
      if (!mapA.containsKey(entryB.key)) {
        uniqueB.add(entryB.value);
        uniqueWeightB += entryB.value.weightPct;
      }
    }

    common.sort((a, b) {
      final byOverlap = b.overlapWeightPct.compareTo(a.overlapWeightPct);
      if (byOverlap != 0) return byOverlap;
      return a.companyName.compareTo(b.companyName);
    });

    uniqueA.sort((a, b) => b.weightPct.compareTo(a.weightPct));
    uniqueB.sort((a, b) => b.weightPct.compareTo(a.weightPct));

    final sortedSectors = Map<String, double>.fromEntries(
      sectorTotals.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value)),
    );

    return PairwiseOverlapResult(
      fundA: fundA,
      fundB: fundB,
      displayNameA: displayNameA ?? fundA.schemeName,
      displayNameB: displayNameB ?? fundB.schemeName,
      totalOverlapPct: totalOverlap,
      commonHoldings: List.unmodifiable(common),
      uniqueToFundA: List.unmodifiable(uniqueA),
      uniqueToFundB: List.unmodifiable(uniqueB),
      uniqueWeightFundAPct: uniqueWeightA,
      uniqueWeightFundBPct: uniqueWeightB,
      fundAEquityCount: mapA.length,
      fundBEquityCount: mapB.length,
      sectorOverlapPct: Map.unmodifiable(sortedSectors),
    );
  }

  /// Computes full portfolio overlap, scrip uniqueness/crowding counts,
  /// per-fund uniqueness %, and CAS rupee-weighted scrip exposure across all
  /// selected [funds].
  PortfolioOverlapReport computePortfolioOverlap(
    List<FundPortfolioEntry> funds,
  ) {
    if (funds.isEmpty) {
      return const PortfolioOverlapReport(
        funds: <FundPortfolioEntry>[],
        pairwiseOverlaps: <PairwiseOverlapResult>[],
        scrips: <ConsolidatedScripExposure>[],
        perFundUniqueness: <FundUniquenessMetrics>[],
        uniqueScripCount: 0,
        sharedScripCount: 0,
        crowdedScripCount: 0,
      );
    }

    final snapshots = funds.map((f) => f.snapshot).toList(growable: false);
    final tickerToIsin = _buildTickerToIsinMap(snapshots);

    // Aggregate equity holdings per selected fund slot.
    final perFundHoldings = <Map<String, ScripWeight>>[
      for (final f in funds) _aggregateEquityHoldings(f.snapshot, tickerToIsin),
    ];

    // Pairwise overlap for every unique pair (i, j) with i < j.
    final pairwise = <PairwiseOverlapResult>[];
    for (int i = 0; i < funds.length; i++) {
      for (int j = i + 1; j < funds.length; j++) {
        pairwise.add(
          computePairwiseOverlap(
            funds[i].snapshot,
            funds[j].snapshot,
            displayNameA: funds[i].displayName,
            displayNameB: funds[j].displayName,
          ),
        );
      }
    }

    // Total portfolio value in INR when positive currentValueInr is provided.
    double totalValueInr = 0.0;
    bool hasAnyPositiveValue = false;
    for (final fund in funds) {
      final val = fund.currentValueInr;
      if (val != null && val > 0) {
        totalValueInr += val;
        hasAnyPositiveValue = true;
      }
    }
    final effectiveTotalValueInr = hasAnyPositiveValue ? totalValueInr : null;

    // Collect scrip-level allocations across all funds.
    final scripBuilders = <String, _ScripAccumulator>{};
    for (int i = 0; i < funds.length; i++) {
      final entry = funds[i];
      final fundValue = (entry.currentValueInr != null && entry.currentValueInr! > 0)
          ? entry.currentValueInr!
          : null;
      final holdingMap = perFundHoldings[i];

      for (final kv in holdingMap.entries) {
        final key = kv.key;
        final scrip = kv.value;
        final acc = scripBuilders.putIfAbsent(
          key,
          () => _ScripAccumulator(
            canonicalKey: key,
            isin: scrip.normalizedIsin,
            ticker: scrip.normalizedTicker,
            companyName: scrip.companyName,
            sector: scrip.sector,
          ),
        );

        acc.mergeMetadata(scrip);

        final exposureInr = (fundValue != null)
            ? fundValue * scrip.weightPct / 100.0
            : null;
        acc.allocations.add(
          FundScripAllocation(
            fundIndex: i,
            schemeCodeOrId: entry.snapshot.schemeCodeOrId,
            fundDisplayName: entry.displayName,
            weightPct: scrip.weightPct,
            rupeeExposureInr: exposureInr,
          ),
        );
      }
    }

    // Build consolidated scrip exposures & crowding counts.
    int uniqueCount = 0;
    int sharedCount = 0;
    int crowdedCount = 0;

    final scripFundCountByKey = <String, int>{};
    final consolidatedScrips = <ConsolidatedScripExposure>[];

    for (final acc in scripBuilders.values) {
      final count = acc.allocations.length;
      scripFundCountByKey[acc.canonicalKey] = count;

      final ScripCrowdingTier tier;
      if (count <= 1) {
        tier = ScripCrowdingTier.unique;
        uniqueCount++;
      } else if (count == 2) {
        tier = ScripCrowdingTier.shared;
        sharedCount++;
      } else {
        tier = ScripCrowdingTier.crowded;
        crowdedCount++;
      }

      double? rupeeExposure;
      double? portfolioFraction;
      double? portfolioPct;

      if (effectiveTotalValueInr != null) {
        rupeeExposure = acc.allocations.fold<double>(
          0.0,
          (sum, alloc) => sum + (alloc.rupeeExposureInr ?? 0.0),
        );
        portfolioFraction = rupeeExposure / effectiveTotalValueInr;
        portfolioPct = portfolioFraction * 100.0;
      }

      final maxWeight = acc.allocations.fold<double>(
        0.0,
        (best, alloc) => math.max(best, alloc.weightPct),
      );

      final sortedAllocs = List<FundScripAllocation>.from(acc.allocations)
        ..sort((a, b) => b.weightPct.compareTo(a.weightPct));

      consolidatedScrips.add(
        ConsolidatedScripExposure(
          canonicalKey: acc.canonicalKey,
          isin: acc.isin,
          ticker: acc.ticker,
          companyName: acc.companyName,
          sector: acc.sector,
          fundCount: count,
          crowdingTier: tier,
          fundAllocations: List.unmodifiable(sortedAllocs),
          consolidatedExposureInr: rupeeExposure,
          truePortfolioFraction: portfolioFraction,
          truePortfolioPct: portfolioPct,
          maxSingleFundWeightPct: maxWeight,
        ),
      );
    }

    // Sort scrips: when rupee exposure is present, by consolidated exposure desc;
    // otherwise by fundCount desc, then maxSingleFundWeightPct desc.
    consolidatedScrips.sort((a, b) {
      if (effectiveTotalValueInr != null) {
        final byInr = (b.consolidatedExposureInr ?? 0.0)
            .compareTo(a.consolidatedExposureInr ?? 0.0);
        if (byInr != 0) return byInr;
      }
      final byCount = b.fundCount.compareTo(a.fundCount);
      if (byCount != 0) return byCount;
      final byWeight =
          b.maxSingleFundWeightPct.compareTo(a.maxSingleFundWeightPct);
      if (byWeight != 0) return byWeight;
      return a.companyName.compareTo(b.companyName);
    });

    // Compute per-fund uniqueness % (sum of scrip weights held by no other fund).
    final uniquenessList = <FundUniquenessMetrics>[];
    for (int i = 0; i < funds.length; i++) {
      final entry = funds[i];
      final holdingMap = perFundHoldings[i];

      double uniqueWeight = 0.0;
      double sharedWeight = 0.0;
      int uniqueScrips = 0;
      int sharedScrips = 0;

      for (final kv in holdingMap.entries) {
        final count = scripFundCountByKey[kv.key] ?? 1;
        if (count == 1) {
          uniqueWeight += kv.value.weightPct;
          uniqueScrips++;
        } else {
          sharedWeight += kv.value.weightPct;
          sharedScrips++;
        }
      }

      uniquenessList.add(
        FundUniquenessMetrics(
          fundIndex: i,
          schemeCodeOrId: entry.snapshot.schemeCodeOrId,
          fundDisplayName: entry.displayName,
          category: entry.snapshot.category,
          asOfMonth: entry.snapshot.asOfMonth,
          uniqueWeightPct: uniqueWeight,
          sharedWeightPct: sharedWeight,
          totalDisclosedEquityWeightPct: uniqueWeight + sharedWeight,
          uniqueScripCount: uniqueScrips,
          sharedScripCount: sharedScrips,
          totalEquityScripCount: holdingMap.length,
          currentValueInr: entry.currentValueInr,
        ),
      );
    }

    return PortfolioOverlapReport(
      funds: List.unmodifiable(funds),
      pairwiseOverlaps: List.unmodifiable(pairwise),
      scrips: List.unmodifiable(consolidatedScrips),
      perFundUniqueness: List.unmodifiable(uniquenessList),
      uniqueScripCount: uniqueCount,
      sharedScripCount: sharedCount,
      crowdedScripCount: crowdedCount,
      totalPortfolioValueInr: effectiveTotalValueInr,
    );
  }

  /// Convenience overload accepting raw snapshots directly (no rupee values).
  PortfolioOverlapReport computeFromSnapshots(
    List<SchemePortfolioSnapshot> snapshots,
  ) {
    return computePortfolioOverlap(
      snapshots
          .map((s) => FundPortfolioEntry(snapshot: s))
          .toList(growable: false),
    );
  }

  /// Builds a ticker -> ISIN lookup across input snapshots so a fund that omits
  /// an ISIN still matches another fund that supplied both ISIN and ticker.
  Map<String, String> _buildTickerToIsinMap(
    List<SchemePortfolioSnapshot> snapshots,
  ) {
    final map = <String, String>{};
    for (final snapshot in snapshots) {
      for (final holding in snapshot.holdings) {
        if (!holding.isEquity) continue;
        final isin = holding.normalizedIsin;
        final ticker = holding.normalizedTicker;
        if (isin.isNotEmpty && ticker.isNotEmpty) {
          map.putIfAbsent(ticker, () => isin);
        }
      }
    }
    return map;
  }

  String _resolveCanonicalKey(
    ScripWeight holding,
    Map<String, String> tickerToIsin,
  ) {
    final isin = holding.normalizedIsin;
    if (isin.isNotEmpty) return 'ISIN:$isin';

    final ticker = holding.normalizedTicker;
    if (ticker.isNotEmpty) {
      final mappedIsin = tickerToIsin[ticker];
      if (mappedIsin != null && mappedIsin.isNotEmpty) {
        return 'ISIN:$mappedIsin';
      }
      return 'TICKER:$ticker';
    }

    return 'NAME:${holding.companyName.trim().toUpperCase()}';
  }

  /// Filters to equity holdings with positive weight and combines any duplicate
  /// rows sharing the same canonical scrip key within a single fund.
  Map<String, ScripWeight> _aggregateEquityHoldings(
    SchemePortfolioSnapshot snapshot,
    Map<String, String> tickerToIsin,
  ) {
    final aggregated = <String, ScripWeight>{};

    for (final holding in snapshot.holdings) {
      if (!holding.isEquity || holding.weightPct <= 0) continue;
      final key = _resolveCanonicalKey(holding, tickerToIsin);
      final existing = aggregated[key];
      if (existing == null) {
        aggregated[key] = holding;
      } else {
        final mergedMarketVal =
            (existing.marketValueInr == null && holding.marketValueInr == null)
                ? null
                : (existing.marketValueInr ?? 0.0) +
                    (holding.marketValueInr ?? 0.0);
        aggregated[key] = existing.copyWith(
          isin: existing.normalizedIsin.isNotEmpty
              ? existing.isin
              : holding.isin,
          ticker: existing.normalizedTicker.isNotEmpty
              ? existing.ticker
              : holding.ticker,
          companyName: existing.companyName.isNotEmpty
              ? existing.companyName
              : holding.companyName,
          sector: (existing.sector?.isNotEmpty ?? false)
              ? existing.sector
              : holding.sector,
          weightPct: existing.weightPct + holding.weightPct,
          marketValueInr: mergedMarketVal,
        );
      }
    }

    return aggregated;
  }
}

class _ScripAccumulator {
  final String canonicalKey;
  String isin;
  String ticker;
  String companyName;
  String? sector;
  final List<FundScripAllocation> allocations = <FundScripAllocation>[];

  _ScripAccumulator({
    required this.canonicalKey,
    required this.isin,
    required this.ticker,
    required this.companyName,
    this.sector,
  });

  void mergeMetadata(ScripWeight scrip) {
    if (isin.isEmpty && scrip.normalizedIsin.isNotEmpty) {
      isin = scrip.normalizedIsin;
    }
    if (ticker.isEmpty && scrip.normalizedTicker.isNotEmpty) {
      ticker = scrip.normalizedTicker;
    }
    if (companyName.isEmpty && scrip.companyName.isNotEmpty) {
      companyName = scrip.companyName;
    }
    if ((sector == null || sector!.isEmpty) &&
        (scrip.sector?.isNotEmpty ?? false)) {
      sector = scrip.sector;
    }
  }
}
