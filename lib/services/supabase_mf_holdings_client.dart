import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../config/supabase_config.dart';
import '../models/mf_scrip_holding.dart';
import 'mf_holdings_repository.dart';

/// Live [MfHoldingsRemoteClient] backed by Supabase `public.mf_scheme_portfolios`
/// and `public.mf_scheme_portfolios_latest` (public read via RLS).
///
/// Works on Flutter Web, Windows, iOS, and Android using the already-initialized
/// [SupabaseConfig.client], and fails gracefully when offline or before the
/// schema is applied.
class SupabaseMfHoldingsClient extends MfHoldingsRemoteClient {
  static const String tableName = 'mf_scheme_portfolios';
  static const String latestViewName = 'mf_scheme_portfolios_latest';

  SupabaseMfHoldingsClient();

  @override
  Future<SchemePortfolioSnapshot?> fetchPortfolio({
    required String normalizedSchemeName,
    required String displayName,
    String? isin,
    String? asOfMonth,
    required MfHoldingsApiConfig config,
  }) async {
    final client = SupabaseConfig.client;
    if (client == null) return null;

    final targetRelation =
        (asOfMonth != null && asOfMonth.trim().isNotEmpty)
            ? tableName
            : latestViewName;

    try {
      // Priority 1: Lookup by scheme ISIN if supplied
      final cleanIsin = SchemeNameNormalizer.normalizeIsin(isin);
      if (cleanIsin.isNotEmpty) {
        var query = client
            .from(targetRelation)
            .select()
            .contains('scheme_isins', <String>[cleanIsin]);
        if (asOfMonth != null && asOfMonth.trim().isNotEmpty) {
          query = query.eq('as_of_month', asOfMonth.trim());
        }
        final row = await query.maybeSingle();
        if (row != null) {
          return snapshotFromSupabaseRow(row);
        }
      }

      // Priority 2: Exact normalized scheme name match
      if (normalizedSchemeName.trim().isNotEmpty) {
        var query = client
            .from(targetRelation)
            .select()
            .eq('normalized_scheme_name', normalizedSchemeName.trim());
        if (asOfMonth != null && asOfMonth.trim().isNotEmpty) {
          query = query.eq('as_of_month', asOfMonth.trim());
        }
        final row = await query.maybeSingle();
        if (row != null) {
          return snapshotFromSupabaseRow(row);
        }
      }
    } catch (e) {
      debugPrint('SupabaseMfHoldingsClient.fetchPortfolio warning: $e');
    }

    return null;
  }

  @override
  Future<List<SchemePortfolioSnapshot>> fetchAvailableSchemes({
    required MfHoldingsApiConfig config,
  }) async {
    final client = SupabaseConfig.client;
    if (client == null) return const <SchemePortfolioSnapshot>[];

    try {
      final rows = await client
          .from(latestViewName)
          .select()
          .order('scheme_name', ascending: true)
          .limit(1000);

      final result = <SchemePortfolioSnapshot>[];
      for (final item in rows) {
        final parsed = snapshotFromSupabaseRow(item);
        if (parsed != null) {
          result.add(parsed);
        }
      }
      return result;
    } catch (e) {
      debugPrint('SupabaseMfHoldingsClient.fetchAvailableSchemes warning: $e');
      return const <SchemePortfolioSnapshot>[];
    }
  }

  /// Converts a Supabase `mf_scheme_portfolios` row into a [SchemePortfolioSnapshot].
  static SchemePortfolioSnapshot? snapshotFromSupabaseRow(
    Map<String, dynamic> row,
  ) {
    final schemeName = (row['scheme_name'] as String? ?? '').trim();
    if (schemeName.isEmpty) return null;

    final rawHoldings = row['holdings_json'];
    List<dynamic> holdingsList;
    if (rawHoldings is List<dynamic>) {
      holdingsList = rawHoldings;
    } else if (rawHoldings is String && rawHoldings.trim().isNotEmpty) {
      final decoded = jsonDecode(rawHoldings);
      holdingsList = decoded is List<dynamic> ? decoded : const <dynamic>[];
    } else {
      holdingsList = const <dynamic>[];
    }

    final rawIsins = row['scheme_isins'] as List<dynamic>? ?? const <dynamic>[];

    return SchemePortfolioSnapshot(
      schemeCodeOrId: (row['scheme_code_or_id'] as String? ?? '').trim(),
      schemeName: schemeName,
      amcName: (row['amc_name'] as String? ?? 'Unknown AMC').trim(),
      category: (row['category'] as String? ?? 'Equity').trim(),
      asOfMonth: (row['as_of_month'] as String? ?? '').trim(),
      equityPct: (row['equity_pct'] as num?)?.toDouble() ?? 0.0,
      cashOrDebtPct: (row['cash_or_debt_pct'] as num?)?.toDouble() ?? 0.0,
      schemeIsins: rawIsins
          .map((e) => e.toString().trim().toUpperCase())
          .where((e) => e.isNotEmpty)
          .toList(growable: false),
      holdings: holdingsList
          .whereType<Map<String, dynamic>>()
          .map(ScripWeight.fromJson)
          .toList(growable: false),
    );
  }
}
