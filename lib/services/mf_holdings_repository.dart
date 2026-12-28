import 'dart:convert';
import '../models/mf_scrip_holding.dart';

/// Status of a mutual fund portfolio holdings lookup.
enum HoldingsLoadStatus {
  /// Returned from local cache (or offline bundled sample stored into cache).
  loadedFromCache,

  /// Fetched live from a configured remote holdings endpoint.
  fetchedLive,

  /// No portfolio holdings could be located for the requested scheme/ISIN.
  missingHoldings,
}

/// Origin metadata describing where a resolved snapshot came from.
enum HoldingsSourceOrigin {
  localCache,
  liveApi,
  bundledSample,
  none,
}

/// Result wrapper returned by [MfHoldingsDataSource.getPortfolioBySchemeName].
class MfHoldingsLookupResult {
  /// Original scheme name requested by caller/UI (never mutated).
  final String requestedName;

  /// Normalized scheme key used for matching and caching.
  final String normalizedSchemeName;

  /// Optional ISIN passed to the lookup.
  final String? requestedIsin;

  /// Clear status reporting (`loadedFromCache`, `fetchedLive`, `missingHoldings`).
  final HoldingsLoadStatus status;

  /// Underlying origin (`localCache`, `liveApi`, `bundledSample`, `none`).
  final HoldingsSourceOrigin origin;

  /// Resolved portfolio snapshot, or `null` when [status] is [HoldingsLoadStatus.missingHoldings].
  final SchemePortfolioSnapshot? snapshot;

  /// Human-readable status explanation for UI badges or diagnostics.
  final String message;

  const MfHoldingsLookupResult({
    required this.requestedName,
    required this.normalizedSchemeName,
    this.requestedIsin,
    required this.status,
    required this.origin,
    this.snapshot,
    required this.message,
  });

  bool get hasHoldings =>
      status != HoldingsLoadStatus.missingHoldings && snapshot != null;

  bool get isBundledSample => origin == HoldingsSourceOrigin.bundledSample;
}

/// Configuration for an optional live MF holdings backend.
///
/// Never hardcodes fake production secrets — reads compile-time environment
/// values via [String.fromEnvironment] or accepts local runtime settings.
class MfHoldingsApiConfig {
  final String apiBaseUrl;
  final String apiKey;

  const MfHoldingsApiConfig({
    this.apiBaseUrl = '',
    this.apiKey = '',
  });

  /// Loads API settings from `--dart-define` environment variables.
  factory MfHoldingsApiConfig.fromEnvironment() {
    const baseUrl = String.fromEnvironment(
      'MF_HOLDINGS_API_BASE_URL',
      defaultValue: '',
    );
    const key = String.fromEnvironment(
      'MF_HOLDINGS_API_KEY',
      defaultValue: '',
    );
    return const MfHoldingsApiConfig(
      apiBaseUrl: baseUrl,
      apiKey: key,
    );
  }

  bool get isConfigured => apiBaseUrl.trim().isNotEmpty;
}

/// Pure Dart utility to normalize mutual fund scheme names by stripping
/// plan/option suffixes while keeping exact display names intact elsewhere.
class SchemeNameNormalizer {
  SchemeNameNormalizer._();

  /// Ordered regex patterns removing Indian mutual fund plan/option suffixes.
  static final List<RegExp> _suffixPatterns = <RegExp>[
    // Full SEBI IDCW wording
    RegExp(
      r'\b(payout|reinvestment)\s+of\s+income\s+distribution\s+cum\s+capital\s+withdrawal\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\bincome\s+distribution\s+cum\s+capital\s+withdrawal\b',
      caseSensitive: false,
    ),
    // Explicit multi-word plan & option phrases
    RegExp(r'\bdirect\s+plan\b', caseSensitive: false),
    RegExp(r'\bregular\s+plan\b', caseSensitive: false),
    RegExp(r'\bretail\s+plan\b', caseSensitive: false),
    RegExp(r'\binstitutional\s+plan\b', caseSensitive: false),
    RegExp(r'\bgrowth\s+(option|plan)\b', caseSensitive: false),
    RegExp(
      r'\bidcw\s+(payout|reinvestment|option|plan)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\bdividend\s+(payout|reinvestment|option|plan)\b',
      caseSensitive: false,
    ),
    RegExp(r'\bbonus\s+(option|plan)\b', caseSensitive: false),
    // Standalone option/plan keywords commonly appended to CAS scheme names
    RegExp(r'\b(direct|regular|growth|idcw|dividend|payout|reinvestment|bonus)\b',
        caseSensitive: false),
    RegExp(r'\b(option|plan)\b', caseSensitive: false),
  ];

  /// Returns a stable lowercase normalized template key for [rawSchemeName].
  ///
  /// Example:
  /// `"Parag Parikh Flexi Cap Fund - Direct Plan - Growth"`
  /// -> `"parag parikh flexi cap fund"`
  static String normalize(String rawSchemeName) {
    var value = rawSchemeName.trim().toLowerCase();
    if (value.isEmpty) return '';

    // Replace punctuation/separators with spaces so hyphenated variants
    // (e.g. "Mid-Cap" vs "Mid Cap", "- Direct Plan -") normalize uniformly.
    value = value.replaceAll(RegExp(r'[\(\)\[\]\{\}\-–—/,|:]'), ' ');

    for (final pattern in _suffixPatterns) {
      value = value.replaceAll(pattern, ' ');
    }

    // Collapse repeated whitespace.
    value = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    return value;
  }

  /// Normalizes an ISIN string for exact matching.
  static String normalizeIsin(String? isin) {
    if (isin == null) return '';
    return isin.trim().toUpperCase();
  }
}

/// Abstract key-value cache store so the repository works across pure Dart
/// tests, Flutter Web (`localStorage`), Windows, iOS, and Android.
abstract class MfHoldingsCacheStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
  Future<List<String>> keys();
}

/// Pure Dart in-memory implementation of [MfHoldingsCacheStore].
class InMemoryMfHoldingsCacheStore implements MfHoldingsCacheStore {
  final Map<String, String> _storage = <String, String>{};

  @override
  Future<String?> read(String key) async => _storage[key];

  @override
  Future<void> write(String key, String value) async {
    _storage[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _storage.remove(key);
  }

  @override
  Future<List<String>> keys() async => _storage.keys.toList(growable: false);

  /// Clears all entries (useful in unit tests).
  void clear() => _storage.clear();
}

/// Optional transport interface for fetching live portfolio snapshots when
/// [MfHoldingsApiConfig.isConfigured] is true.
abstract class MfHoldingsRemoteClient {
  Future<SchemePortfolioSnapshot?> fetchPortfolio({
    required String normalizedSchemeName,
    required String displayName,
    String? isin,
    String? asOfMonth,
    required MfHoldingsApiConfig config,
  });

  /// Optionally fetches the catalog of latest available schemes from the backend.
  Future<List<SchemePortfolioSnapshot>> fetchAvailableSchemes({
    required MfHoldingsApiConfig config,
  }) async =>
      const <SchemePortfolioSnapshot>[];
}

/// Callback that loads raw JSON text for bundled fallback/sample holdings
/// (e.g., `assets/sample_mf_holdings.json`).
typedef SampleHoldingsJsonLoader = Future<String?> Function();

/// Abstract data source interface for retrieving mutual fund scheme holdings.
abstract class MfHoldingsDataSource {
  /// Looks up a mutual fund portfolio snapshot by [name] or optional [isin].
  ///
  /// Matching trims plan/option suffixes while preserving the caller's exact
  /// display name in [MfHoldingsLookupResult.requestedName].
  Future<MfHoldingsLookupResult> getPortfolioBySchemeName(
    String name, {
    String? isin,
    String? asOfMonth,
  });

  /// Searches available schemes by name, AMC, category, or ISIN.
  Future<List<SchemePortfolioSnapshot>> searchSchemes(String query);

  /// Lists all locally known/bundled scheme portfolio snapshots.
  Future<List<SchemePortfolioSnapshot>> listAvailableSchemes();
}

/// Production-ready pure Dart repository implementing [MfHoldingsDataSource]
/// with:
/// 1. Local cache keyed by `normalizedScheme + asOfMonth`.
/// 2. Optional live remote client configured via [MfHoldingsApiConfig].
/// 3. Bundled JSON fallback (`assets/sample_mf_holdings.json`) for offline
///    demos and deterministic unit tests.
class MfHoldingsRepository implements MfHoldingsDataSource {
  static const String cacheKeyPrefix = 'mf_holdings_v1::';
  static const String latestMonthKeyPrefix = 'mf_holdings_v1_latest::';
  static const String isinIndexKeyPrefix = 'mf_holdings_v1_isin::';
  static const String defaultSampleAssetPath = 'assets/sample_mf_holdings.json';

  final MfHoldingsCacheStore _cacheStore;
  final MfHoldingsApiConfig apiConfig;
  final MfHoldingsRemoteClient? remoteClient;
  final SampleHoldingsJsonLoader? sampleJsonLoader;

  List<SchemePortfolioSnapshot>? _bundledSamples;

  MfHoldingsRepository({
    MfHoldingsCacheStore? cacheStore,
    MfHoldingsApiConfig? apiConfig,
    this.remoteClient,
    this.sampleJsonLoader,
  })  : _cacheStore = cacheStore ?? InMemoryMfHoldingsCacheStore(),
        apiConfig = apiConfig ?? MfHoldingsApiConfig.fromEnvironment();

  /// Builds the canonical cache key for a normalized scheme name and month.
  static String buildCacheKey(String normalizedSchemeName, String asOfMonth) {
    final cleanMonth = asOfMonth.trim().isEmpty ? 'unknown' : asOfMonth.trim();
    return '$cacheKeyPrefix$normalizedSchemeName::$cleanMonth';
  }

  /// Stores a snapshot in the local cache keyed by `normalizedScheme + asOfMonth`.
  Future<void> cacheSnapshot(
    SchemePortfolioSnapshot snapshot, {
    String? aliasNormalizedName,
    String? aliasIsin,
    HoldingsSourceOrigin origin = HoldingsSourceOrigin.localCache,
  }) async {
    final canonicalNormalized =
        SchemeNameNormalizer.normalize(snapshot.schemeName);
    final keysToIndex = <String>{
      if (canonicalNormalized.isNotEmpty) canonicalNormalized,
      if (aliasNormalizedName != null && aliasNormalizedName.trim().isNotEmpty)
        aliasNormalizedName.trim(),
    };

    final envelope = jsonEncode(<String, dynamic>{
      'origin': origin.name,
      'cachedAt': DateTime.now().toUtc().toIso8601String(),
      'snapshot': snapshot.toJson(),
    });

    for (final normName in keysToIndex) {
      final key = buildCacheKey(normName, snapshot.asOfMonth);
      await _cacheStore.write(key, envelope);
      await _cacheStore.write(
        '$latestMonthKeyPrefix$normName',
        snapshot.asOfMonth,
      );
    }

    final isinsToIndex = <String>{
      ...snapshot.schemeIsins.map(SchemeNameNormalizer.normalizeIsin),
      if (aliasIsin != null) SchemeNameNormalizer.normalizeIsin(aliasIsin),
    }..removeWhere((e) => e.isEmpty);

    if (canonicalNormalized.isNotEmpty) {
      for (final code in isinsToIndex) {
        await _cacheStore.write(
          '$isinIndexKeyPrefix$code',
          canonicalNormalized,
        );
      }
    }
  }

  @override
  Future<MfHoldingsLookupResult> getPortfolioBySchemeName(
    String name, {
    String? isin,
    String? asOfMonth,
  }) async {
    final normalizedName = SchemeNameNormalizer.normalize(name);
    final normalizedIsin = SchemeNameNormalizer.normalizeIsin(isin);

    if (normalizedName.isEmpty && normalizedIsin.isEmpty) {
      return MfHoldingsLookupResult(
        requestedName: name,
        normalizedSchemeName: normalizedName,
        requestedIsin: isin,
        status: HoldingsLoadStatus.missingHoldings,
        origin: HoldingsSourceOrigin.none,
        message: 'Scheme name or ISIN is required to look up holdings.',
      );
    }

    // 1. Check local cache first (normalized scheme + asOfMonth, or ISIN index).
    final cached = await _readFromCache(
      normalizedName: normalizedName,
      normalizedIsin: normalizedIsin,
      asOfMonth: asOfMonth,
    );
    if (cached != null) {
      return MfHoldingsLookupResult(
        requestedName: name,
        normalizedSchemeName: normalizedName,
        requestedIsin: isin,
        status: HoldingsLoadStatus.loadedFromCache,
        origin: cached.origin,
        snapshot: cached.snapshot,
        message: cached.origin == HoldingsSourceOrigin.bundledSample
            ? 'Loaded from cached sample dataset (${cached.snapshot.asOfMonth}).'
            : 'Loaded from local cache (${cached.snapshot.asOfMonth}).',
      );
    }

    // 2. Try configured remote client if available & configured.
    final client = remoteClient;
    if (client != null && apiConfig.isConfigured) {
      try {
        final remoteSnapshot = await client.fetchPortfolio(
          normalizedSchemeName: normalizedName,
          displayName: name,
          isin: normalizedIsin.isEmpty ? null : normalizedIsin,
          asOfMonth: asOfMonth,
          config: apiConfig,
        );
        if (remoteSnapshot != null) {
          await cacheSnapshot(
            remoteSnapshot,
            aliasNormalizedName: normalizedName,
            aliasIsin: normalizedIsin,
            origin: HoldingsSourceOrigin.localCache,
          );
          return MfHoldingsLookupResult(
            requestedName: name,
            normalizedSchemeName: normalizedName,
            requestedIsin: isin,
            status: HoldingsLoadStatus.fetchedLive,
            origin: HoldingsSourceOrigin.liveApi,
            snapshot: remoteSnapshot,
            message: 'Fetched live holdings (${remoteSnapshot.asOfMonth}).',
          );
        }
      } catch (_) {
        // Gracefully fall back to bundled sample dataset when offline or erroring.
      }
    }

    // 3. Fallback to bundled sample JSON dataset (`assets/sample_mf_holdings.json`).
    final sampleMatch = await _findInBundledSamples(
      normalizedName: normalizedName,
      normalizedIsin: normalizedIsin,
      asOfMonth: asOfMonth,
    );
    if (sampleMatch != null) {
      await cacheSnapshot(
        sampleMatch,
        aliasNormalizedName: normalizedName,
        aliasIsin: normalizedIsin,
        origin: HoldingsSourceOrigin.bundledSample,
      );
      return MfHoldingsLookupResult(
        requestedName: name,
        normalizedSchemeName: normalizedName,
        requestedIsin: isin,
        status: HoldingsLoadStatus.loadedFromCache,
        origin: HoldingsSourceOrigin.bundledSample,
        snapshot: sampleMatch,
        message:
            'Loaded from bundled sample holdings (${sampleMatch.asOfMonth}).',
      );
    }

    return MfHoldingsLookupResult(
      requestedName: name,
      normalizedSchemeName: normalizedName,
      requestedIsin: isin,
      status: HoldingsLoadStatus.missingHoldings,
      origin: HoldingsSourceOrigin.none,
      message: 'No stock holdings found for "$name".',
    );
  }

  @override
  Future<List<SchemePortfolioSnapshot>> listAvailableSchemes() async {
    final byId = <String, SchemePortfolioSnapshot>{};

    // Load bundled sample schemes first.
    final samples = await _loadBundledSamples();
    for (final scheme in samples) {
      byId[SchemeNameNormalizer.normalize(scheme.schemeName)] = scheme;
    }

    // Overlay any cached schemes (e.g., fetched live).
    final allKeys = await _cacheStore.keys();
    for (final key in allKeys) {
      if (!key.startsWith(cacheKeyPrefix)) continue;
      final raw = await _cacheStore.read(key);
      final parsed = _parseCacheEnvelope(raw);
      if (parsed != null) {
        final norm = SchemeNameNormalizer.normalize(parsed.snapshot.schemeName);
        byId[norm] = parsed.snapshot;
      }
    }

    // Overlay live remote catalog when configured (e.g. Supabase mf_scheme_portfolios_latest).
    final client = remoteClient;
    if (client != null && apiConfig.isConfigured) {
      try {
        final remoteSchemes = await client.fetchAvailableSchemes(
          config: apiConfig,
        );
        for (final scheme in remoteSchemes) {
          final norm = SchemeNameNormalizer.normalize(scheme.schemeName);
          if (norm.isNotEmpty) {
            byId[norm] = scheme;
          }
        }
      } catch (_) {
        // Keep local cache and bundled samples when offline or remote fails.
      }
    }

    final result = byId.values.toList()
      ..sort((a, b) => a.schemeName.compareTo(b.schemeName));
    return result;
  }

  @override
  Future<List<SchemePortfolioSnapshot>> searchSchemes(String query) async {
    final all = await listAvailableSchemes();
    final trimmed = query.trim();
    if (trimmed.isEmpty) return all;

    final normalizedQuery = SchemeNameNormalizer.normalize(trimmed);
    final rawLower = trimmed.toLowerCase();
    final rawUpper = trimmed.toUpperCase();

    return all.where((scheme) {
      final normName = SchemeNameNormalizer.normalize(scheme.schemeName);
      final matchesName = normName.contains(normalizedQuery) ||
          scheme.schemeName.toLowerCase().contains(rawLower);
      final matchesAmc = scheme.amcName.toLowerCase().contains(rawLower);
      final matchesCategory = scheme.category.toLowerCase().contains(rawLower);
      final matchesCode = scheme.schemeCodeOrId.toLowerCase() == rawLower;
      final matchesIsin = scheme.schemeIsins
          .any((code) => code.toUpperCase() == rawUpper);
      return matchesName ||
          matchesAmc ||
          matchesCategory ||
          matchesCode ||
          matchesIsin;
    }).toList(growable: false);
  }

  /// Parses raw JSON text in the `assets/sample_mf_holdings.json` format.
  static List<SchemePortfolioSnapshot> parseHoldingsCatalogJson(
      String jsonText) {
    final decoded = jsonDecode(jsonText);
    List<dynamic> rawList;
    if (decoded is List<dynamic>) {
      rawList = decoded;
    } else if (decoded is Map<String, dynamic> &&
        decoded['schemes'] is List<dynamic>) {
      rawList = decoded['schemes'] as List<dynamic>;
    } else {
      return const <SchemePortfolioSnapshot>[];
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(SchemePortfolioSnapshot.fromJson)
        .toList(growable: false);
  }

  Future<_CachedEntry?> _readFromCache({
    required String normalizedName,
    required String normalizedIsin,
    String? asOfMonth,
  }) async {
    String lookupNorm = normalizedName;

    // Resolve ISIN -> normalized scheme name if present in index.
    if (normalizedIsin.isNotEmpty) {
      final indexedNorm =
          await _cacheStore.read('$isinIndexKeyPrefix$normalizedIsin');
      if (indexedNorm != null && indexedNorm.isNotEmpty) {
        lookupNorm = indexedNorm;
      }
    }

    if (lookupNorm.isEmpty) return null;

    String? targetMonth = asOfMonth?.trim();
    if (targetMonth == null || targetMonth.isEmpty) {
      targetMonth = await _cacheStore.read('$latestMonthKeyPrefix$lookupNorm');
    }
    if (targetMonth == null || targetMonth.isEmpty) return null;

    final raw = await _cacheStore.read(buildCacheKey(lookupNorm, targetMonth));
    return _parseCacheEnvelope(raw);
  }

  _CachedEntry? _parseCacheEnvelope(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      if (decoded.containsKey('snapshot') &&
          decoded['snapshot'] is Map<String, dynamic>) {
        final originName = decoded['origin'] as String? ?? '';
        final origin = HoldingsSourceOrigin.values.firstWhere(
          (e) => e.name == originName,
          orElse: () => HoldingsSourceOrigin.localCache,
        );
        return _CachedEntry(
          snapshot: SchemePortfolioSnapshot.fromJson(
            decoded['snapshot'] as Map<String, dynamic>,
          ),
          origin: origin,
        );
      }
      // Backwards compatibility if a raw SchemePortfolioSnapshot JSON was cached directly.
      return _CachedEntry(
        snapshot: SchemePortfolioSnapshot.fromJson(decoded),
        origin: HoldingsSourceOrigin.localCache,
      );
    } catch (_) {
      return null;
    }
  }

  Future<List<SchemePortfolioSnapshot>> _loadBundledSamples() async {
    if (_bundledSamples != null) return _bundledSamples!;
    final loader = sampleJsonLoader;
    if (loader == null) {
      _bundledSamples = const <SchemePortfolioSnapshot>[];
      return _bundledSamples!;
    }
    try {
      final jsonText = await loader();
      if (jsonText == null || jsonText.trim().isEmpty) {
        _bundledSamples = const <SchemePortfolioSnapshot>[];
      } else {
        _bundledSamples = parseHoldingsCatalogJson(jsonText);
      }
    } catch (_) {
      _bundledSamples = const <SchemePortfolioSnapshot>[];
    }
    return _bundledSamples!;
  }

  Future<SchemePortfolioSnapshot?> _findInBundledSamples({
    required String normalizedName,
    required String normalizedIsin,
    String? asOfMonth,
  }) async {
    final samples = await _loadBundledSamples();
    if (samples.isEmpty) return null;

    bool monthMatches(SchemePortfolioSnapshot s) {
      if (asOfMonth == null || asOfMonth.trim().isEmpty) return true;
      return s.asOfMonth.trim() == asOfMonth.trim();
    }

    // Priority 1: Exact ISIN match
    if (normalizedIsin.isNotEmpty) {
      for (final scheme in samples) {
        if (!monthMatches(scheme)) continue;
        if (scheme.schemeIsins
            .any((code) => SchemeNameNormalizer.normalizeIsin(code) == normalizedIsin)) {
          return scheme;
        }
      }
    }

    if (normalizedName.isEmpty) return null;

    // Priority 2: Exact normalized scheme name match
    for (final scheme in samples) {
      if (!monthMatches(scheme)) continue;
      if (SchemeNameNormalizer.normalize(scheme.schemeName) == normalizedName) {
        return scheme;
      }
    }

    // Priority 3: Scheme code match
    for (final scheme in samples) {
      if (!monthMatches(scheme)) continue;
      if (scheme.schemeCodeOrId.toLowerCase() == normalizedName) {
        return scheme;
      }
    }

    // Priority 4: High-confidence token containment match
    final queryTokens =
        normalizedName.split(' ').where((t) => t.length >= 2).toSet();
    if (queryTokens.length >= 2) {
      for (final scheme in samples) {
        if (!monthMatches(scheme)) continue;
        final schemeNorm = SchemeNameNormalizer.normalize(scheme.schemeName);
        final schemeTokens =
            schemeNorm.split(' ').where((t) => t.length >= 2).toSet();
        if (queryTokens.every(schemeTokens.contains) ||
            schemeTokens.every(queryTokens.contains)) {
          return scheme;
        }
      }
    }

    return null;
  }
}

class _CachedEntry {
  final SchemePortfolioSnapshot snapshot;
  final HoldingsSourceOrigin origin;

  const _CachedEntry({
    required this.snapshot,
    required this.origin,
  });
}
