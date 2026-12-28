import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:fire_calculator/models/mf_scrip_holding.dart';
import 'package:fire_calculator/services/mf_holdings_repository.dart';
import 'package:fire_calculator/services/scrip_overlap_service.dart';
import 'package:fire_calculator/services/supabase_mf_holdings_client.dart';

class _FakeRemoteClient extends MfHoldingsRemoteClient {
  int fetchCallCount = 0;
  final Map<String, SchemePortfolioSnapshot> _remoteCatalog;

  _FakeRemoteClient(this._remoteCatalog);

  @override
  Future<SchemePortfolioSnapshot?> fetchPortfolio({
    required String normalizedSchemeName,
    required String displayName,
    String? isin,
    String? asOfMonth,
    required MfHoldingsApiConfig config,
  }) async {
    fetchCallCount++;
    return _remoteCatalog[normalizedSchemeName];
  }

  @override
  Future<List<SchemePortfolioSnapshot>> fetchAvailableSchemes({
    required MfHoldingsApiConfig config,
  }) async =>
      _remoteCatalog.values.toList(growable: false);
}

void main() {
  const overlapService = ScripOverlapService();

  group('Models (mf_scrip_holding.dart)', () {
    test('ScripWeight, SchemePortfolioSnapshot, and UserFundPosition JSON round-trip', () {
      const snapshot = SchemePortfolioSnapshot(
        schemeCodeOrId: '122639',
        schemeName: 'Parag Parikh Flexi Cap Fund',
        amcName: 'PPFAS Mutual Fund',
        category: 'Flexi Cap',
        asOfMonth: '2026-11',
        equityPct: 82.4,
        cashOrDebtPct: 17.6,
        schemeIsins: ['INF879O01027'],
        holdings: [
          ScripWeight(
            isin: 'INE040A01034',
            ticker: 'HDFCBANK',
            companyName: 'HDFC Bank Ltd.',
            sector: 'Financial Services',
            weightPct: 8.1,
            marketValueInr: 4500000000.0,
          ),
        ],
      );

      final roundTripped =
          SchemePortfolioSnapshot.fromJsonString(snapshot.toJsonString());
      expect(roundTripped, equals(snapshot));

      const position = UserFundPosition(
        schemeName: 'Parag Parikh Flexi Cap Fund - Direct Plan - Growth',
        isin: 'INF879O01027',
        currentValueInr: 500000.0,
        weightOverridePct: 50.0,
      );
      expect(UserFundPosition.fromJson(position.toJson()), equals(position));
    });
  });

  group('Repository, Name Normalization & Caching (mf_holdings_repository.dart)', () {
    test('SchemeNameNormalizer trims plan/option suffixes and extra whitespace', () {
      expect(
        SchemeNameNormalizer.normalize(
          'Parag Parikh Flexi Cap Fund - Direct Plan - Growth',
        ),
        'parag parikh flexi cap fund',
      );
      expect(
        SchemeNameNormalizer.normalize(
          '  Parag Parikh Flexi Cap Fund (Regular Plan) IDCW Payout  ',
        ),
        'parag parikh flexi cap fund',
      );
      expect(
        SchemeNameNormalizer.normalize(
          'HDFC Mid-Cap Opportunities Fund - Direct - Dividend Reinvestment',
        ),
        'hdfc mid cap opportunities fund',
      );
    });

    test('MfHoldingsApiConfig defaults have no hardcoded production secrets', () {
      final config = MfHoldingsApiConfig.fromEnvironment();
      expect(config.apiBaseUrl, isEmpty);
      expect(config.apiKey, isEmpty);
      expect(config.isConfigured, isFalse);
    });

    test('Loads bundled sample JSON by normalized name or ISIN while preserving display name', () async {
      final sampleJson =
          await File('assets/sample_mf_holdings.json').readAsString();
      final repo = MfHoldingsRepository(
        cacheStore: InMemoryMfHoldingsCacheStore(),
        sampleJsonLoader: () async => sampleJson,
      );

      const rawDisplayName =
          'Parag Parikh Flexi Cap Fund - Direct Plan - Growth';
      final result = await repo.getPortfolioBySchemeName(rawDisplayName);

      expect(result.hasHoldings, isTrue);
      expect(result.status, HoldingsLoadStatus.loadedFromCache);
      expect(result.isBundledSample, isTrue);
      expect(result.requestedName, rawDisplayName);
      expect(result.normalizedSchemeName, 'parag parikh flexi cap fund');
      expect(result.snapshot!.schemeCodeOrId, '122639');
      expect(result.snapshot!.holdings, isNotEmpty);

      // ISIN lookup matches even with a completely different display label
      final isinResult = await repo.getPortfolioBySchemeName(
        'PPFAS Flexi Cap (CAS Entry)',
        isin: 'INF879O01027',
      );
      expect(isinResult.hasHoldings, isTrue);
      expect(isinResult.snapshot!.schemeCodeOrId, '122639');
      expect(isinResult.requestedName, 'PPFAS Flexi Cap (CAS Entry)');

      // Unknown scheme reports missingHoldings clearly
      final missing = await repo.getPortfolioBySchemeName(
        'Non Existent Quantum Unicorn Fund - Direct Growth',
      );
      expect(missing.hasHoldings, isFalse);
      expect(missing.status, HoldingsLoadStatus.missingHoldings);
      expect(missing.snapshot, isNull);
    });

    test('Fetches live once and caches by normalized scheme + asOfMonth on repeated calls', () async {
      const liveSnapshot = SchemePortfolioSnapshot(
        schemeCodeOrId: '999001',
        schemeName: 'Canara Robeco Bluechip Equity Fund',
        amcName: 'Canara Robeco Mutual Fund',
        category: 'Large Cap',
        asOfMonth: '2026-12',
        equityPct: 96.0,
        cashOrDebtPct: 4.0,
        holdings: [
          ScripWeight(
            isin: 'INE040A01034',
            ticker: 'HDFCBANK',
            companyName: 'HDFC Bank Ltd.',
            sector: 'Financial Services',
            weightPct: 9.5,
          ),
        ],
      );

      final fakeRemote = _FakeRemoteClient({
        'canara robeco bluechip equity fund': liveSnapshot,
      });
      final cache = InMemoryMfHoldingsCacheStore();
      final repo = MfHoldingsRepository(
        cacheStore: cache,
        apiConfig: const MfHoldingsApiConfig(
          apiBaseUrl: 'https://example.invalid/mf-api',
          apiKey: 'test-only-key',
        ),
        remoteClient: fakeRemote,
      );

      // First lookup hits live remote client
      final first = await repo.getPortfolioBySchemeName(
        'Canara Robeco Bluechip Equity Fund - Direct Plan - Growth',
      );
      expect(first.status, HoldingsLoadStatus.fetchedLive);
      expect(first.origin, HoldingsSourceOrigin.liveApi);
      expect(fakeRemote.fetchCallCount, 1);

      // Verify cache key includes normalized scheme + asOfMonth
      final keys = await cache.keys();
      expect(
        keys,
        contains(
          MfHoldingsRepository.buildCacheKey(
            'canara robeco bluechip equity fund',
            '2026-12',
          ),
        ),
      );

      // Second lookup (even with Regular IDCW suffix) hits cache, NOT network
      final second = await repo.getPortfolioBySchemeName(
        'Canara Robeco Bluechip Equity Fund - Regular Plan - IDCW',
      );
      expect(second.status, HoldingsLoadStatus.loadedFromCache);
      expect(second.snapshot, equals(liveSnapshot));
      expect(fakeRemote.fetchCallCount, 1);

      // listAvailableSchemes includes live catalog entries
      final allSchemes = await repo.listAvailableSchemes();
      expect(
        allSchemes.any((s) => s.schemeCodeOrId == '999001'),
        isTrue,
      );
    });

    test('SupabaseMfHoldingsClient.snapshotFromSupabaseRow parses Supabase table row accurately', () {
      final row = <String, dynamic>{
        'normalized_scheme_name': 'parag parikh flexi cap fund',
        'as_of_month': '2026-11',
        'scheme_code_or_id': '122639',
        'scheme_name': 'Parag Parikh Flexi Cap Fund',
        'amc_name': 'PPFAS Mutual Fund',
        'category': 'Flexi Cap',
        'equity_pct': 82.4,
        'cash_or_debt_pct': 17.6,
        'scheme_isins': ['INF879O01027', 'INF879O01019'],
        'holdings_json': [
          {
            'isin': 'INE040A01034',
            'ticker': 'HDFCBANK',
            'companyName': 'HDFC Bank Ltd.',
            'sector': 'Financial Services',
            'weightPct': 8.1,
            'isEquity': true,
          },
        ],
      };

      final parsed = SupabaseMfHoldingsClient.snapshotFromSupabaseRow(row);
      expect(parsed, isNotNull);
      expect(parsed!.schemeCodeOrId, '122639');
      expect(parsed.schemeName, 'Parag Parikh Flexi Cap Fund');
      expect(parsed.schemeIsins, ['INF879O01027', 'INF879O01019']);
      expect(parsed.holdings.length, 1);
      expect(parsed.holdings.first.ticker, 'HDFCBANK');
      expect(parsed.holdings.first.weightPct, closeTo(8.1, 1e-9));
    });
  });

  group('Overlap & Scrip Uniqueness Engine (scrip_overlap_service.dart)', () {
    const fundA = SchemePortfolioSnapshot(
      schemeCodeOrId: 'FUND_A',
      schemeName: 'Alpha Core Fund',
      amcName: 'Alpha AMC',
      category: 'Large Cap',
      asOfMonth: '2026-11',
      equityPct: 95.0,
      cashOrDebtPct: 5.0,
      holdings: [
        ScripWeight(
          isin: 'INE040A01034',
          ticker: 'HDFCBANK',
          companyName: 'HDFC Bank Ltd.',
          sector: 'Financial Services',
          weightPct: 10.0,
        ),
        ScripWeight(
          isin: 'INE090A01021',
          ticker: 'ICICIBANK',
          companyName: 'ICICI Bank Ltd.',
          sector: 'Financial Services',
          weightPct: 8.0,
        ),
        ScripWeight(
          isin: '', // Missing ISIN -> falls back to ticker match
          ticker: 'INFY',
          companyName: 'Infosys Ltd.',
          sector: 'Information Technology',
          weightPct: 6.0,
        ),
        ScripWeight(
          isin: 'INE154A01025',
          ticker: 'ITC',
          companyName: 'ITC Ltd.',
          sector: 'Consumer Staples',
          weightPct: 5.0,
        ),
        ScripWeight(
          isin: 'TREPS0000001',
          ticker: 'TREPS',
          companyName: 'Tri-Party Repo',
          sector: 'Cash',
          weightPct: 5.0,
          isEquity: false, // Must be excluded from equity scrip overlap
        ),
      ],
    );

    const fundB = SchemePortfolioSnapshot(
      schemeCodeOrId: 'FUND_B',
      schemeName: 'Beta Growth Fund',
      amcName: 'Beta AMC',
      category: 'Flexi Cap',
      asOfMonth: '2026-11',
      equityPct: 92.0,
      cashOrDebtPct: 8.0,
      holdings: [
        ScripWeight(
          isin: 'INE040A01034',
          ticker: 'HDFCBANK',
          companyName: 'HDFC Bank Ltd.',
          sector: 'Financial Services',
          weightPct: 7.0,
        ),
        ScripWeight(
          isin: 'INE090A01021',
          ticker: 'ICICIBANK',
          companyName: 'ICICI Bank Ltd.',
          sector: 'Financial Services',
          weightPct: 12.0,
        ),
        ScripWeight(
          isin: 'INE009A01021', // Present here; matched with Fund A via ticker INFY
          ticker: 'INFY',
          companyName: 'Infosys Ltd.',
          sector: 'Information Technology',
          weightPct: 4.0,
        ),
        ScripWeight(
          isin: 'INE002A01018',
          ticker: 'RELIANCE',
          companyName: 'Reliance Industries Ltd.',
          sector: 'Energy',
          weightPct: 9.0,
        ),
        ScripWeight(
          isin: 'TREPS0000001',
          ticker: 'TREPS',
          companyName: 'Tri-Party Repo',
          sector: 'Cash',
          weightPct: 8.0,
          isEquity: false,
        ),
      ],
    );

    const fundC = SchemePortfolioSnapshot(
      schemeCodeOrId: 'FUND_C',
      schemeName: 'Gamma Opportunities Fund',
      amcName: 'Gamma AMC',
      category: 'Multi Cap',
      asOfMonth: '2026-11',
      equityPct: 90.0,
      cashOrDebtPct: 10.0,
      holdings: [
        ScripWeight(
          isin: 'INE040A01034',
          ticker: 'HDFCBANK',
          companyName: 'HDFC Bank Ltd.',
          sector: 'Financial Services',
          weightPct: 5.0,
        ),
        ScripWeight(
          isin: 'INE002A01018',
          ticker: 'RELIANCE',
          companyName: 'Reliance Industries Ltd.',
          sector: 'Energy',
          weightPct: 6.0,
        ),
        ScripWeight(
          isin: 'INE591G01017',
          ticker: 'COFORGE',
          companyName: 'Coforge Ltd.',
          sector: 'Information Technology',
          weightPct: 11.0,
        ),
      ],
    );

    test('Pairwise min-weight overlap matches ISIN and falls back to ticker, ignoring non-equity', () {
      final result = overlapService.computePairwiseOverlap(fundA, fundB);

      // Shared equity scrips:
      // HDFCBANK: min(10.0, 7.0) = 7.0
      // ICICIBANK: min(8.0, 12.0) = 8.0
      // INFY (ticker fallback): min(6.0, 4.0) = 4.0
      // TREPS (non-equity): ignored!
      // Total = 19.0%
      expect(result.commonHoldingsCount, 3);
      expect(result.totalOverlapPct, closeTo(19.0, 1e-9));

      // Sorted descending by overlapWeightPct: ICICIBANK (8), HDFCBANK (7), INFY (4)
      expect(result.commonHoldings[0].ticker, 'ICICIBANK');
      expect(result.commonHoldings[0].overlapWeightPct, closeTo(8.0, 1e-9));
      expect(result.commonHoldings[1].ticker, 'HDFCBANK');
      expect(result.commonHoldings[1].overlapWeightPct, closeTo(7.0, 1e-9));
      expect(result.commonHoldings[2].ticker, 'INFY');
      expect(result.commonHoldings[2].overlapWeightPct, closeTo(4.0, 1e-9));

      // Unique scrips
      expect(result.uniqueToFundA.map((s) => s.ticker).toList(), ['ITC']);
      expect(result.uniqueWeightFundAPct, closeTo(5.0, 1e-9));
      expect(result.uniqueToFundB.map((s) => s.ticker).toList(), ['RELIANCE']);
      expect(result.uniqueWeightFundBPct, closeTo(9.0, 1e-9));

      // Sector overlap breakdown
      expect(result.sectorOverlapPct['Financial Services'], closeTo(15.0, 1e-9));
      expect(
        result.sectorOverlapPct['Information Technology'],
        closeTo(4.0, 1e-9),
      );
    });

    test('Multi-fund scrip uniqueness counts Unique (1), Shared (2), Crowded (3+) and per-fund uniqueness %', () {
      final report = overlapService.computeFromSnapshots([fundA, fundB, fundC]);

      // Distinct equity scrips across A, B, C:
      // - HDFCBANK: A, B, C -> 3 funds (Crowded)
      // - ICICIBANK: A, B -> 2 funds (Shared)
      // - INFY: A, B -> 2 funds (Shared)
      // - RELIANCE: B, C -> 2 funds (Shared)
      // - ITC: A only -> 1 fund (Unique)
      // - COFORGE: C only -> 1 fund (Unique)
      expect(report.totalDistinctEquityScrips, 6);
      expect(report.crowdedScripCount, 1);
      expect(report.sharedScripCount, 3);
      expect(report.uniqueScripCount, 2);

      expect(report.crowdedScrips.map((s) => s.ticker).toList(), ['HDFCBANK']);
      expect(
        report.sharedScrips.map((s) => s.ticker).toSet(),
        {'ICICIBANK', 'INFY', 'RELIANCE'},
      );
      expect(
        report.uniqueScrips.map((s) => s.ticker).toSet(),
        {'ITC', 'COFORGE'},
      );

      // Pairwise count for 3 funds = C(3, 2) = 3
      expect(report.pairwiseOverlaps.length, 3);

      // Per-fund uniqueness %:
      // Fund A: ITC (5.0%) is unique -> 5.0%
      // Fund B: all 4 equity scrips held by A or C -> 0.0%
      // Fund C: COFORGE (11.0%) is unique -> 11.0%
      expect(report.perFundUniqueness[0].uniqueWeightPct, closeTo(5.0, 1e-9));
      expect(report.perFundUniqueness[0].uniqueScripCount, 1);

      expect(report.perFundUniqueness[1].uniqueWeightPct, closeTo(0.0, 1e-9));
      expect(report.perFundUniqueness[1].uniqueScripCount, 0);

      expect(report.perFundUniqueness[2].uniqueWeightPct, closeTo(11.0, 1e-9));
      expect(report.perFundUniqueness[2].uniqueScripCount, 1);
    });

    test('CAS rupee-weighted scrip exposure and true portfolio % computation', () {
      final report = overlapService.computePortfolioOverlap([
        const FundPortfolioEntry(
          snapshot: fundA,
          position: UserFundPosition(
            schemeName: 'Alpha Core Fund - Direct Plan - Growth',
            currentValueInr: 600000.0,
          ),
        ),
        const FundPortfolioEntry(
          snapshot: fundB,
          position: UserFundPosition(
            schemeName: 'Beta Growth Fund - Regular Plan - Growth',
            currentValueInr: 400000.0,
          ),
        ),
      ]);

      // Total portfolio value = 6,00,000 + 4,00,000 = 10,00,000 INR
      expect(report.hasRupeeExposure, isTrue);
      expect(report.totalPortfolioValueInr, closeTo(1000000.0, 1e-9));

      // Preserves exact display names from UserFundPosition
      expect(
        report.perFundUniqueness[0].fundDisplayName,
        'Alpha Core Fund - Direct Plan - Growth',
      );
      expect(
        report.perFundUniqueness[1].fundDisplayName,
        'Beta Growth Fund - Regular Plan - Growth',
      );

      final byTicker = {for (final s in report.scrips) s.ticker: s};

      // ICICIBANK: 600,000 * 8% + 400,000 * 12% = 48,000 + 48,000 = 96,000 INR -> 9.6%
      expect(byTicker['ICICIBANK']!.consolidatedExposureInr, closeTo(96000.0, 1e-9));
      expect(byTicker['ICICIBANK']!.truePortfolioFraction, closeTo(0.096, 1e-9));
      expect(byTicker['ICICIBANK']!.truePortfolioPct, closeTo(9.6, 1e-9));

      // HDFCBANK: 600,000 * 10% + 400,000 * 7% = 60,000 + 28,000 = 88,000 INR -> 8.8%
      expect(byTicker['HDFCBANK']!.consolidatedExposureInr, closeTo(88000.0, 1e-9));
      expect(byTicker['HDFCBANK']!.truePortfolioFraction, closeTo(0.088, 1e-9));
      expect(byTicker['HDFCBANK']!.truePortfolioPct, closeTo(8.8, 1e-9));

      // INFY: 600,000 * 6% + 400,000 * 4% = 36,000 + 16,000 = 52,000 INR -> 5.2%
      expect(byTicker['INFY']!.consolidatedExposureInr, closeTo(52000.0, 1e-9));
      expect(byTicker['INFY']!.truePortfolioPct, closeTo(5.2, 1e-9));

      // RELIANCE (Fund B only): 400,000 * 9% = 36,000 INR -> 3.6%
      expect(byTicker['RELIANCE']!.consolidatedExposureInr, closeTo(36000.0, 1e-9));
      expect(byTicker['RELIANCE']!.truePortfolioPct, closeTo(3.6, 1e-9));

      // ITC (Fund A only): 600,000 * 5% = 30,000 INR -> 3.0%
      expect(byTicker['ITC']!.consolidatedExposureInr, closeTo(30000.0, 1e-9));
      expect(byTicker['ITC']!.truePortfolioPct, closeTo(3.0, 1e-9));

      // Sorted descending by consolidated rupee exposure when rupee values exist
      expect(report.scrips.first.ticker, 'ICICIBANK');
    });
  });
}
