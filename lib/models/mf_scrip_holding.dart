import 'dart:convert';

/// Represents a single stock/scrip holding within a mutual fund scheme portfolio.
///
/// Pure Dart model compatible with Flutter iOS, Android, Web, and Windows.
class ScripWeight {
  /// International Securities Identification Number (e.g., `INE040A01034`).
  final String isin;

  /// Exchange ticker / symbol (e.g., `HDFCBANK`, `ICICIBANK`).
  final String ticker;

  /// Full issuer / company name.
  final String companyName;

  /// Optional GICS / AMFI sector classification (e.g., `Financial Services`).
  final String? sector;

  /// Weight of this scrip as a percentage (`0.0` to `100.0`) of scheme AUM.
  final double weightPct;

  /// Optional market value of this holding in INR inside the scheme.
  final double? marketValueInr;

  /// Whether this holding represents an equity scrip (default `true`).
  final bool isEquity;

  const ScripWeight({
    required this.isin,
    required this.ticker,
    required this.companyName,
    this.sector,
    required this.weightPct,
    this.marketValueInr,
    this.isEquity = true,
  });

  /// Normalized uppercase ISIN, or empty string if unavailable.
  String get normalizedIsin => isin.trim().toUpperCase();

  /// Normalized uppercase ticker, or empty string if unavailable.
  String get normalizedTicker => ticker.trim().toUpperCase();

  /// Canonical matching key: prefers non-empty [normalizedIsin], falling back
  /// to [normalizedTicker], and finally normalized [companyName].
  String get canonicalKey {
    if (normalizedIsin.isNotEmpty) return 'ISIN:$normalizedIsin';
    if (normalizedTicker.isNotEmpty) return 'TICKER:$normalizedTicker';
    return 'NAME:${companyName.trim().toUpperCase()}';
  }

  ScripWeight copyWith({
    String? isin,
    String? ticker,
    String? companyName,
    String? sector,
    double? weightPct,
    double? marketValueInr,
    bool? isEquity,
  }) {
    return ScripWeight(
      isin: isin ?? this.isin,
      ticker: ticker ?? this.ticker,
      companyName: companyName ?? this.companyName,
      sector: sector ?? this.sector,
      weightPct: weightPct ?? this.weightPct,
      marketValueInr: marketValueInr ?? this.marketValueInr,
      isEquity: isEquity ?? this.isEquity,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'isin': isin,
      'ticker': ticker,
      'companyName': companyName,
      if (sector != null) 'sector': sector,
      'weightPct': weightPct,
      if (marketValueInr != null) 'marketValueInr': marketValueInr,
      'isEquity': isEquity,
    };
  }

  factory ScripWeight.fromJson(Map<String, dynamic> json) {
    return ScripWeight(
      isin: (json['isin'] as String? ?? '').trim(),
      ticker: (json['ticker'] as String? ?? '').trim(),
      companyName: (json['companyName'] as String? ?? '').trim(),
      sector: (json['sector'] as String?)?.trim(),
      weightPct: (json['weightPct'] as num?)?.toDouble() ?? 0.0,
      marketValueInr: (json['marketValueInr'] as num?)?.toDouble(),
      isEquity: json['isEquity'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScripWeight &&
        other.isin == isin &&
        other.ticker == ticker &&
        other.companyName == companyName &&
        other.sector == sector &&
        other.weightPct == weightPct &&
        other.marketValueInr == marketValueInr &&
        other.isEquity == isEquity;
  }

  @override
  int get hashCode => Object.hash(
        isin,
        ticker,
        companyName,
        sector,
        weightPct,
        marketValueInr,
        isEquity,
      );

  @override
  String toString() =>
      'ScripWeight(ticker: $ticker, isin: $isin, weightPct: $weightPct)';
}

/// Structured monthly portfolio disclosure snapshot for a single mutual fund scheme.
class SchemePortfolioSnapshot {
  /// AMFI scheme code or canonical internal scheme identifier.
  final String schemeCodeOrId;

  /// Display name of the mutual fund scheme.
  final String schemeName;

  /// Asset Management Company name (e.g., `PPFAS Mutual Fund`).
  final String amcName;

  /// SEBI / AMFI category (e.g., `Flexi Cap`, `Large Cap`, `Mid Cap`).
  final String category;

  /// Disclosure month in `YYYY-MM` format (e.g., `2026-11`).
  final String asOfMonth;

  /// Total equity allocation percentage (`0.0` to `100.0`).
  final double equityPct;

  /// Total cash, TREPS, or debt allocation percentage (`0.0` to `100.0`).
  final double cashOrDebtPct;

  /// Underlying security holdings of this scheme.
  final List<ScripWeight> holdings;

  /// Optional list of scheme ISINs (e.g., Direct Growth, Regular Growth, IDCW)
  /// that share this underlying portfolio template.
  final List<String> schemeIsins;

  const SchemePortfolioSnapshot({
    required this.schemeCodeOrId,
    required this.schemeName,
    required this.amcName,
    required this.category,
    required this.asOfMonth,
    required this.equityPct,
    required this.cashOrDebtPct,
    required this.holdings,
    this.schemeIsins = const <String>[],
  });

  /// Equity-only holdings in this portfolio snapshot.
  List<ScripWeight> get equityHoldings =>
      holdings.where((h) => h.isEquity).toList(growable: false);

  /// Sum of [ScripWeight.weightPct] across all disclosed equity holdings.
  double get disclosedEquityWeightPct =>
      equityHoldings.fold(0.0, (sum, item) => sum + item.weightPct);

  SchemePortfolioSnapshot copyWith({
    String? schemeCodeOrId,
    String? schemeName,
    String? amcName,
    String? category,
    String? asOfMonth,
    double? equityPct,
    double? cashOrDebtPct,
    List<ScripWeight>? holdings,
    List<String>? schemeIsins,
  }) {
    return SchemePortfolioSnapshot(
      schemeCodeOrId: schemeCodeOrId ?? this.schemeCodeOrId,
      schemeName: schemeName ?? this.schemeName,
      amcName: amcName ?? this.amcName,
      category: category ?? this.category,
      asOfMonth: asOfMonth ?? this.asOfMonth,
      equityPct: equityPct ?? this.equityPct,
      cashOrDebtPct: cashOrDebtPct ?? this.cashOrDebtPct,
      holdings: holdings ?? this.holdings,
      schemeIsins: schemeIsins ?? this.schemeIsins,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schemeCodeOrId': schemeCodeOrId,
      'schemeName': schemeName,
      'amcName': amcName,
      'category': category,
      'asOfMonth': asOfMonth,
      'equityPct': equityPct,
      'cashOrDebtPct': cashOrDebtPct,
      'holdings': holdings.map((h) => h.toJson()).toList(growable: false),
      if (schemeIsins.isNotEmpty) 'schemeIsins': schemeIsins,
    };
  }

  String toJsonString() => jsonEncode(toJson());

  factory SchemePortfolioSnapshot.fromJson(Map<String, dynamic> json) {
    final rawHoldings = json['holdings'] as List<dynamic>? ?? const <dynamic>[];
    final rawIsins = json['schemeIsins'] as List<dynamic>? ?? const <dynamic>[];
    return SchemePortfolioSnapshot(
      schemeCodeOrId: (json['schemeCodeOrId'] as String? ?? '').trim(),
      schemeName: (json['schemeName'] as String? ?? '').trim(),
      amcName: (json['amcName'] as String? ?? '').trim(),
      category: (json['category'] as String? ?? '').trim(),
      asOfMonth: (json['asOfMonth'] as String? ?? '').trim(),
      equityPct: (json['equityPct'] as num?)?.toDouble() ?? 0.0,
      cashOrDebtPct: (json['cashOrDebtPct'] as num?)?.toDouble() ?? 0.0,
      holdings: rawHoldings
          .whereType<Map<String, dynamic>>()
          .map(ScripWeight.fromJson)
          .toList(growable: false),
      schemeIsins: rawIsins
          .map((e) => e.toString().trim().toUpperCase())
          .where((e) => e.isNotEmpty)
          .toList(growable: false),
    );
  }

  factory SchemePortfolioSnapshot.fromJsonString(String source) {
    final decoded = jsonDecode(source) as Map<String, dynamic>;
    return SchemePortfolioSnapshot.fromJson(decoded);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SchemePortfolioSnapshot) return false;
    if (other.schemeCodeOrId != schemeCodeOrId ||
        other.schemeName != schemeName ||
        other.amcName != amcName ||
        other.category != category ||
        other.asOfMonth != asOfMonth ||
        other.equityPct != equityPct ||
        other.cashOrDebtPct != cashOrDebtPct ||
        other.holdings.length != holdings.length ||
        other.schemeIsins.length != schemeIsins.length) {
      return false;
    }
    for (int i = 0; i < holdings.length; i++) {
      if (other.holdings[i] != holdings[i]) return false;
    }
    for (int i = 0; i < schemeIsins.length; i++) {
      if (other.schemeIsins[i] != schemeIsins[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
        schemeCodeOrId,
        schemeName,
        amcName,
        category,
        asOfMonth,
        equityPct,
        cashOrDebtPct,
        Object.hashAll(holdings),
        Object.hashAll(schemeIsins),
      );
}

/// A user's mutual fund position from a CAS import or manual comparison input.
class UserFundPosition {
  /// Exact scheme name as provided by CAS or user input (preserved for UI display).
  final String schemeName;

  /// Optional scheme ISIN (e.g., `INF879O01027` for Direct Growth).
  final String? isin;

  /// Optional current market value in INR (from CAS or user input).
  final double? currentValueInr;

  /// Optional manual portfolio weight override (`0.0` to `100.0`).
  final double? weightOverridePct;

  const UserFundPosition({
    required this.schemeName,
    this.isin,
    this.currentValueInr,
    this.weightOverridePct,
  });

  UserFundPosition copyWith({
    String? schemeName,
    String? isin,
    double? currentValueInr,
    double? weightOverridePct,
  }) {
    return UserFundPosition(
      schemeName: schemeName ?? this.schemeName,
      isin: isin ?? this.isin,
      currentValueInr: currentValueInr ?? this.currentValueInr,
      weightOverridePct: weightOverridePct ?? this.weightOverridePct,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schemeName': schemeName,
      if (isin != null) 'isin': isin,
      if (currentValueInr != null) 'currentValueInr': currentValueInr,
      if (weightOverridePct != null) 'weightOverridePct': weightOverridePct,
    };
  }

  factory UserFundPosition.fromJson(Map<String, dynamic> json) {
    return UserFundPosition(
      schemeName: (json['schemeName'] as String? ?? '').trim(),
      isin: (json['isin'] as String?)?.trim(),
      currentValueInr: (json['currentValueInr'] as num?)?.toDouble(),
      weightOverridePct: (json['weightOverridePct'] as num?)?.toDouble(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserFundPosition &&
        other.schemeName == schemeName &&
        other.isin == isin &&
        other.currentValueInr == currentValueInr &&
        other.weightOverridePct == weightOverridePct;
  }

  @override
  int get hashCode => Object.hash(
        schemeName,
        isin,
        currentValueInr,
        weightOverridePct,
      );
}
