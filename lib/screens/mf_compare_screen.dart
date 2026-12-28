import 'package:flutter/material.dart';
import '../models/mf_scrip_holding.dart';
import '../services/mf_holdings_flutter_adapter.dart';
import '../services/mf_holdings_repository.dart';
import '../services/scrip_overlap_service.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';

/// Interactive Mutual Fund Compare & Portfolio Overlap screen designed for
/// `mfcompare.aananya.in` and the `aananya.in` portal.
class MfCompareScreen extends StatefulWidget {
  final MfHoldingsDataSource? repository;
  final ScripOverlapService overlapService;

  const MfCompareScreen({
    super.key,
    this.repository,
    this.overlapService = const ScripOverlapService(),
  });

  @override
  State<MfCompareScreen> createState() => _MfCompareScreenState();
}

class _SelectedFundSlot {
  String displayName;
  String? isin;
  double? currentValueInr;
  MfHoldingsLookupResult? lookupResult;
  final TextEditingController valueController;

  _SelectedFundSlot({
    required this.displayName,
    this.isin,
    this.currentValueInr,
  }) : valueController = TextEditingController(
          text: (currentValueInr != null && currentValueInr > 0)
              ? currentValueInr.toStringAsFixed(0)
              : '',
        );

  void dispose() {
    valueController.dispose();
  }
}

class _MfCompareScreenState extends State<MfCompareScreen> {
  late final MfHoldingsDataSource _repository;
  List<SchemePortfolioSnapshot> _availableSchemes = const [];
  final List<_SelectedFundSlot> _slots = <_SelectedFundSlot>[];

  bool _isLoading = true;
  int _activeSubTab = 0; // 0: Common, 1: Unique A, 2: Unique B, 3: All / Crowding
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  PairwiseOverlapResult? _pairwiseResult;
  PortfolioOverlapReport? _portfolioReport;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? createFlutterMfHoldingsRepository();
    _initData();
  }

  @override
  void dispose() {
    for (final slot in _slots) {
      slot.dispose();
    }
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    final schemes = await _repository.listAvailableSchemes();
    if (!mounted) return;

    _availableSchemes = schemes;

    // Default pair showcasing realistic moderate-to-high Flexi Cap overlap.
    final defaultA = _findSchemeOrFallback(
      'Parag Parikh Flexi Cap Fund',
      fallbackIndex: 0,
    );
    final defaultB = _findSchemeOrFallback(
      'HDFC Flexi Cap Fund',
      fallbackIndex: 1,
    );

    _slots.clear();
    if (defaultA != null) {
      _slots.add(
        _SelectedFundSlot(
          displayName: '${defaultA.schemeName} - Direct Plan - Growth',
          isin: defaultA.schemeIsins.isNotEmpty
              ? defaultA.schemeIsins.first
              : null,
        ),
      );
    }
    if (defaultB != null) {
      _slots.add(
        _SelectedFundSlot(
          displayName: '${defaultB.schemeName} - Direct Plan - Growth',
          isin: defaultB.schemeIsins.isNotEmpty
              ? defaultB.schemeIsins.first
              : null,
        ),
      );
    }

    await _resolveAllAndCompute();
  }

  SchemePortfolioSnapshot? _findSchemeOrFallback(
    String name, {
    required int fallbackIndex,
  }) {
    final norm = SchemeNameNormalizer.normalize(name);
    for (final s in _availableSchemes) {
      if (SchemeNameNormalizer.normalize(s.schemeName) == norm) return s;
    }
    if (fallbackIndex < _availableSchemes.length) {
      return _availableSchemes[fallbackIndex];
    }
    return null;
  }

  Future<void> _resolveAllAndCompute() async {
    setState(() => _isLoading = true);

    final resolvedEntries = <FundPortfolioEntry>[];
    for (final slot in _slots) {
      final result = await _repository.getPortfolioBySchemeName(
        slot.displayName,
        isin: slot.isin,
      );
      slot.lookupResult = result;
      if (result.hasHoldings && result.snapshot != null) {
        resolvedEntries.add(
          FundPortfolioEntry(
            snapshot: result.snapshot!,
            position: UserFundPosition(
              schemeName: slot.displayName,
              isin: slot.isin,
              currentValueInr: slot.currentValueInr,
            ),
          ),
        );
      }
    }

    PairwiseOverlapResult? pairwise;
    if (_slots.length >= 2 &&
        _slots[0].lookupResult?.snapshot != null &&
        _slots[1].lookupResult?.snapshot != null) {
      pairwise = widget.overlapService.computePairwiseOverlap(
        _slots[0].lookupResult!.snapshot!,
        _slots[1].lookupResult!.snapshot!,
        displayNameA: _slots[0].displayName,
        displayNameB: _slots[1].displayName,
      );
    }

    final report = widget.overlapService.computePortfolioOverlap(
      resolvedEntries,
    );

    if (!mounted) return;
    setState(() {
      _pairwiseResult = pairwise;
      _portfolioReport = report;
      _isLoading = false;
    });
  }

  Future<void> _applyPresetPair(String schemeA, String schemeB) async {
    for (final s in _slots) {
      s.dispose();
    }
    _slots.clear();
    _slots.addAll([
      _SelectedFundSlot(displayName: '$schemeA - Direct Plan - Growth'),
      _SelectedFundSlot(displayName: '$schemeB - Direct Plan - Growth'),
    ]);
    await _resolveAllAndCompute();
  }

  Future<void> _selectSchemeForSlot(
    int index,
    SchemePortfolioSnapshot scheme,
  ) async {
    if (index < 0 || index >= _slots.length) return;
    _slots[index].displayName = '${scheme.schemeName} - Direct Plan - Growth';
    _slots[index].isin =
        scheme.schemeIsins.isNotEmpty ? scheme.schemeIsins.first : null;
    await _resolveAllAndCompute();
  }

  Future<void> _addThirdOrMoreFund() async {
    final chosenNorms = _slots
        .map((s) => SchemeNameNormalizer.normalize(s.displayName))
        .toSet();
    SchemePortfolioSnapshot? next;
    for (final candidate in _availableSchemes) {
      if (!chosenNorms
          .contains(SchemeNameNormalizer.normalize(candidate.schemeName))) {
        next = candidate;
        break;
      }
    }
    next ??= _availableSchemes.isNotEmpty ? _availableSchemes.first : null;
    if (next == null) return;

    _slots.add(
      _SelectedFundSlot(
        displayName: '${next.schemeName} - Direct Plan - Growth',
        isin: next.schemeIsins.isNotEmpty ? next.schemeIsins.first : null,
      ),
    );
    await _resolveAllAndCompute();
  }

  Future<void> _removeSlot(int index) async {
    if (_slots.length <= 2 || index < 0 || index >= _slots.length) return;
    final removed = _slots.removeAt(index);
    removed.dispose();
    await _resolveAllAndCompute();
  }

  void _onRupeeValueChanged(int index, String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    final parsed = double.tryParse(cleaned);
    _slots[index].currentValueInr = (parsed != null && parsed > 0) ? parsed : null;
    _recomputeOnly();
  }

  void _recomputeOnly() {
    final resolvedEntries = <FundPortfolioEntry>[];
    for (final slot in _slots) {
      final snap = slot.lookupResult?.snapshot;
      if (snap != null) {
        resolvedEntries.add(
          FundPortfolioEntry(
            snapshot: snap,
            position: UserFundPosition(
              schemeName: slot.displayName,
              isin: slot.isin,
              currentValueInr: slot.currentValueInr,
            ),
          ),
        );
      }
    }
    final report = widget.overlapService.computePortfolioOverlap(
      resolvedEntries,
    );
    setState(() {
      _portfolioReport = report;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                const SizedBox(height: 16),
                _buildFundSelectorsCard(),
                const SizedBox(height: 16),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  if (_pairwiseResult != null) ...[
                    _buildSummaryKpiStrip(_pairwiseResult!, _portfolioReport!),
                    const SizedBox(height: 16),
                  ],
                  if (_portfolioReport != null &&
                      _portfolioReport!.perFundUniqueness.isNotEmpty) ...[
                    _buildPerFundUniquenessStrip(_portfolioReport!),
                    const SizedBox(height: 16),
                  ],
                  _buildHoldingsExplorerCard(),
                ],
                const SizedBox(height: 16),
                _buildFootnote(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.navyLight,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: const Text(
                  'mfcompare.aananya.in',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const Text(
                'MUTUAL FUND PORTFOLIO OVERLAP & SCRIP UNIQUENESS ENGINE',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.7,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Mutual Fund Compare',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryNavy,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Compare two or more Indian mutual funds side by side to inspect common stock holdings, pairwise min-weight overlap, per-fund uniqueness, and consolidated CAS rupee exposure.',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Quick Presets:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
              ActionChip(
                label: const Text('Parag Parikh vs HDFC Flexi Cap'),
                onPressed: () => _applyPresetPair(
                  'Parag Parikh Flexi Cap Fund',
                  'HDFC Flexi Cap Fund',
                ),
              ),
              ActionChip(
                label: const Text('UTI Nifty 50 vs ICICI Bluechip'),
                onPressed: () => _applyPresetPair(
                  'UTI Nifty 50 Index Fund',
                  'ICICI Prudential Bluechip Fund',
                ),
              ),
              ActionChip(
                label: const Text('Parag Parikh vs Nippon Small Cap'),
                onPressed: () => _applyPresetPair(
                  'Parag Parikh Flexi Cap Fund',
                  'Nippon India Small Cap Fund',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFundSelectorsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  '1. SELECT MUTUAL FUNDS TO COMPARE',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryNavy,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              if (_slots.length < 5)
                OutlinedButton.icon(
                  key: const ValueKey('mf_add_fund_button'),
                  onPressed: _addThirdOrMoreFund,
                  icon: const Icon(Icons.add_rounded, size: 15),
                  label: const Text('Add Fund (3+ Crowding)'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool twoColumns = constraints.maxWidth >= 760;
              if (twoColumns) {
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (int i = 0; i < _slots.length; i++)
                      SizedBox(
                        width: (constraints.maxWidth - 12) / 2,
                        child: _buildFundSlotCard(i),
                      ),
                  ],
                );
              }
              return Column(
                children: [
                  for (int i = 0; i < _slots.length; i++) ...[
                    _buildFundSlotCard(i),
                    if (i < _slots.length - 1) const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFundSlotCard(int index) {
    final slot = _slots[index];
    final label = index == 0
        ? 'FUND A'
        : index == 1
            ? 'FUND B'
            : 'FUND ${String.fromCharCode(65 + index)}';
    final selectedNorm = SchemeNameNormalizer.normalize(slot.displayName);
    SchemePortfolioSnapshot? matchedDropdownValue;
    for (final s in _availableSchemes) {
      if (SchemeNameNormalizer.normalize(s.schemeName) == selectedNorm) {
        matchedDropdownValue = s;
        break;
      }
    }

    final lookup = slot.lookupResult;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgLight,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.primaryNavy,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (lookup != null) _buildStatusBadge(lookup),
              const Spacer(),
              if (index >= 2)
                IconButton(
                  tooltip: 'Remove fund',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _removeSlot(index),
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppTheme.textMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<SchemePortfolioSnapshot>(
            key: ValueKey('mf_fund_dropdown_$index'),
            initialValue: matchedDropdownValue,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Mutual Fund Scheme',
              isDense: true,
            ),
            items: _availableSchemes
                .map(
                  (scheme) => DropdownMenuItem<SchemePortfolioSnapshot>(
                    value: scheme,
                    child: Text(
                      '${scheme.schemeName} (${scheme.category})',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                )
                .toList(growable: false),
            onChanged: (selected) {
              if (selected != null) {
                _selectSchemeForSlot(index, selected);
              }
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: ValueKey('mf_fund_value_input_$index'),
                  controller: slot.valueController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Optional CAS / Investment Value (₹)',
                    hintText: 'e.g. 500000',
                    prefixText: '₹ ',
                    isDense: true,
                  ),
                  onChanged: (v) => _onRupeeValueChanged(index, v),
                ),
              ),
            ],
          ),
          if (lookup?.snapshot != null) ...[
            const SizedBox(height: 8),
            Text(
              '${lookup!.snapshot!.amcName} • ${lookup.snapshot!.category} • '
              'Equity ${lookup.snapshot!.equityPct.toStringAsFixed(1)}% • '
              'As of ${lookup.snapshot!.asOfMonth}',
              style: const TextStyle(
                fontSize: 11.5,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusBadge(MfHoldingsLookupResult lookup) {
    Color bg;
    Color fg;
    String text;

    switch (lookup.status) {
      case HoldingsLoadStatus.fetchedLive:
        bg = const Color(0xFFDCFCE7);
        fg = AppTheme.surplusGreen;
        text = 'Fetched Live';
        break;
      case HoldingsLoadStatus.loadedFromCache:
        bg = lookup.isBundledSample
            ? const Color(0xFFFEF3C7)
            : const Color(0xFFE0F2FE);
        fg = lookup.isBundledSample
            ? AppTheme.accentAmber
            : AppTheme.blue25x;
        text = lookup.isBundledSample ? 'Sample (Cached)' : 'Loaded from Cache';
        break;
      case HoldingsLoadStatus.missingHoldings:
        bg = const Color(0xFFFEE2E2);
        fg = AppTheme.shortfallRed;
        text = 'Missing Holdings';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildSummaryKpiStrip(
    PairwiseOverlapResult pairwise,
    PortfolioOverlapReport report,
  ) {
    final overlapPct = pairwise.totalOverlapPct;
    final Color overlapColor;
    final String overlapVerdict;
    if (overlapPct >= 50.0) {
      overlapColor = AppTheme.shortfallRed;
      overlapVerdict = 'High Overlap — Closet Duplication';
    } else if (overlapPct >= 25.0) {
      overlapColor = AppTheme.accentAmber;
      overlapVerdict = 'Moderate Overlap';
    } else {
      overlapColor = AppTheme.surplusGreen;
      overlapVerdict = 'Low Overlap — Well Diversified';
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= 820;
        final cards = <Widget>[
          _buildKpiCard(
            title: 'PAIRWISE OVERLAP (A vs B)',
            value: '${overlapPct.toStringAsFixed(1)}%',
            subtitle: overlapVerdict,
            accentColor: overlapColor,
            progress: (overlapPct / 100.0).clamp(0.0, 1.0),
          ),
          _buildKpiCard(
            title: 'COMMON STOCK HOLDINGS',
            value: '${pairwise.commonHoldingsCount} stocks',
            subtitle:
                'Out of ${pairwise.fundAEquityCount} in A & ${pairwise.fundBEquityCount} in B',
            accentColor: AppTheme.primaryNavy,
          ),
          _buildKpiCard(
            title: 'SCRIP CROWDING MIX',
            value:
                '${report.uniqueScripCount}U • ${report.sharedScripCount}S • ${report.crowdedScripCount}C',
            subtitle: 'Unique (1) • Shared (2) • Crowded (3+)',
            accentColor: AppTheme.primaryNavy,
          ),
          _buildKpiCard(
            title: report.hasRupeeExposure
                ? 'CONSOLIDATED PORTFOLIO VALUE'
                : 'TOP OVERLAP SECTOR',
            value: report.hasRupeeExposure
                ? CurrencyFormatter.formatCompactINR(
                    report.totalPortfolioValueInr!,
                  )
                : (pairwise.sectorOverlapPct.isNotEmpty
                    ? pairwise.sectorOverlapPct.keys.first
                    : 'None'),
            subtitle: report.hasRupeeExposure
                ? 'Rupee-weighted true scrip % active'
                : (pairwise.sectorOverlapPct.isNotEmpty
                    ? '${pairwise.sectorOverlapPct.values.first.toStringAsFixed(1)}% overlap weight'
                    : 'No overlapping sectors'),
            accentColor: AppTheme.blue25x,
          ),
        ];

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < cards.length; i++) ...[
                Expanded(child: cards[i]),
                if (i < cards.length - 1) const SizedBox(width: 12),
              ],
            ],
          );
        }

        return Column(
          children: [
            for (int i = 0; i < cards.length; i++) ...[
              cards[i],
              if (i < cards.length - 1) const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required Color accentColor,
    double? progress,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: accentColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: AppTheme.navyLight,
                valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerFundUniquenessStrip(PortfolioOverlapReport report) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '2. PER-FUND UNIQUENESS (% OF FUND WEIGHT NOT HELD BY ANY OTHER SELECTED FUND)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryNavy,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: report.perFundUniqueness.map((metric) {
              return Container(
                constraints: const BoxConstraints(minWidth: 230, maxWidth: 360),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.bgLight,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metric.fundDisplayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${metric.uniqueWeightPct.toStringAsFixed(1)}% unique',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.surplusGreen,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${metric.uniqueScripCount}/${metric.totalEquityScripCount} stocks)',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(growable: false),
          ),
        ],
      ),
    );
  }

  Widget _buildHoldingsExplorerCard() {
    final pairwise = _pairwiseResult;
    final report = _portfolioReport;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _buildSubTabChip(
                    0,
                    'Common Holdings (${pairwise?.commonHoldingsCount ?? 0})',
                  ),
                  _buildSubTabChip(
                    1,
                    'Unique to Fund A (${pairwise?.uniqueToFundA.length ?? 0})',
                  ),
                  _buildSubTabChip(
                    2,
                    'Unique to Fund B (${pairwise?.uniqueToFundB.length ?? 0})',
                  ),
                  _buildSubTabChip(
                    3,
                    'Portfolio Crowding & ₹ (${report?.totalDistinctEquityScrips ?? 0})',
                  ),
                ],
              ),
              SizedBox(
                width: 240,
                child: TextField(
                  key: const ValueKey('mf_holdings_search_field'),
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Filter by ticker, company, sector...',
                    prefixIcon: Icon(Icons.search_rounded, size: 17),
                    isDense: true,
                  ),
                  onChanged: (val) =>
                      setState(() => _searchQuery = val.trim().toLowerCase()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_activeSubTab == 0 && pairwise != null)
            _buildCommonHoldingsTable(pairwise)
          else if (_activeSubTab == 1 && pairwise != null)
            _buildSingleFundHoldingsTable(
              pairwise.uniqueToFundA,
              'No stocks are unique to Fund A.',
            )
          else if (_activeSubTab == 2 && pairwise != null)
            _buildSingleFundHoldingsTable(
              pairwise.uniqueToFundB,
              'No stocks are unique to Fund B.',
            )
          else if (report != null)
            _buildConsolidatedPortfolioTable(report)
          else
            const Text('Select two mutual funds to compare holdings.'),
        ],
      ),
    );
  }

  Widget _buildSubTabChip(int index, String label) {
    final bool selected = _activeSubTab == index;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _activeSubTab = index),
    );
  }

  bool _matchesSearch(String ticker, String company, String? sector) {
    if (_searchQuery.isEmpty) return true;
    return ticker.toLowerCase().contains(_searchQuery) ||
        company.toLowerCase().contains(_searchQuery) ||
        (sector?.toLowerCase().contains(_searchQuery) ?? false);
  }

  Widget _buildCommonHoldingsTable(PairwiseOverlapResult pairwise) {
    final rows = pairwise.commonHoldings
        .where((h) => _matchesSearch(h.ticker, h.companyName, h.sector))
        .toList(growable: false);

    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            pairwise.commonHoldings.isEmpty
                ? 'Zero common equity holdings found between Fund A and Fund B.'
                : 'No common holdings match "$_searchQuery".',
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        key: const ValueKey('mf_common_holdings_table'),
        headingRowColor: WidgetStateProperty.all(AppTheme.bgLight),
        columnSpacing: 22,
        columns: const [
          DataColumn(label: Text('Stock / Scrip')),
          DataColumn(label: Text('Sector')),
          DataColumn(label: Text('Fund A %'), numeric: true),
          DataColumn(label: Text('Fund B %'), numeric: true),
          DataColumn(label: Text('Overlap min(A,B)'), numeric: true),
        ],
        rows: rows.map((h) {
          return DataRow(
            cells: [
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      h.companyName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      '${h.ticker} • ${h.isin}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(
                Text(
                  h.sector ?? '—',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
              ),
              DataCell(
                Text(
                  '${h.weightInFundAPct.toStringAsFixed(2)}%',
                  style: const TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              DataCell(
                Text(
                  '${h.weightInFundBPct.toStringAsFixed(2)}%',
                  style: const TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              DataCell(
                Text(
                  '${h.overlapWeightPct.toStringAsFixed(2)}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          );
        }).toList(growable: false),
      ),
    );
  }

  Widget _buildSingleFundHoldingsTable(
    List<ScripWeight> holdings,
    String emptyMessage,
  ) {
    final rows = holdings
        .where((h) => _matchesSearch(h.ticker, h.companyName, h.sector))
        .toList(growable: false);

    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            emptyMessage,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AppTheme.bgLight),
        columnSpacing: 24,
        columns: const [
          DataColumn(label: Text('Stock / Scrip')),
          DataColumn(label: Text('Sector')),
          DataColumn(label: Text('Weight %'), numeric: true),
        ],
        rows: rows.map((h) {
          return DataRow(
            cells: [
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      h.companyName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${h.ticker} • ${h.isin}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(Text(h.sector ?? '—')),
              DataCell(
                Text(
                  '${h.weightPct.toStringAsFixed(2)}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          );
        }).toList(growable: false),
      ),
    );
  }

  Widget _buildConsolidatedPortfolioTable(PortfolioOverlapReport report) {
    final rows = report.scrips
        .where((s) => _matchesSearch(s.ticker, s.companyName, s.sector))
        .toList(growable: false);

    if (rows.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'No scrips match the current filter.',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        key: const ValueKey('mf_consolidated_table'),
        headingRowColor: WidgetStateProperty.all(AppTheme.bgLight),
        columnSpacing: 20,
        columns: [
          const DataColumn(label: Text('Stock / Scrip')),
          const DataColumn(label: Text('Status')),
          const DataColumn(label: Text('Funds'), numeric: true),
          const DataColumn(label: Text('Max Fund Wt %'), numeric: true),
          if (report.hasRupeeExposure) ...[
            const DataColumn(label: Text('Consolidated ₹'), numeric: true),
            const DataColumn(label: Text('True Portfolio %'), numeric: true),
          ],
        ],
        rows: rows.map((s) {
          final Color badgeBg;
          final Color badgeFg;
          switch (s.crowdingTier) {
            case ScripCrowdingTier.unique:
              badgeBg = const Color(0xFFDCFCE7);
              badgeFg = AppTheme.surplusGreen;
              break;
            case ScripCrowdingTier.shared:
              badgeBg = const Color(0xFFFEF3C7);
              badgeFg = AppTheme.accentAmber;
              break;
            case ScripCrowdingTier.crowded:
              badgeBg = const Color(0xFFFEE2E2);
              badgeFg = AppTheme.shortfallRed;
              break;
          }

          return DataRow(
            cells: [
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      s.companyName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${s.ticker} • ${s.sector ?? "Equity"}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    s.crowdingTier.label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: badgeFg,
                    ),
                  ),
                ),
              ),
              DataCell(
                Text(
                  '${s.fundCount}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              DataCell(
                Text(
                  '${s.maxSingleFundWeightPct.toStringAsFixed(2)}%',
                  style: const TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (report.hasRupeeExposure) ...[
                DataCell(
                  Text(
                    CurrencyFormatter.formatINR(
                      s.consolidatedExposureInr ?? 0.0,
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    '${(s.truePortfolioPct ?? 0.0).toStringAsFixed(2)}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ],
          );
        }).toList(growable: false),
      ),
    );
  }

  Widget _buildFootnote() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        'Note: Pairwise overlap sums min(weightA%, weightB%) across matching equity ISINs (fallback ticker). Bundled holdings are illustrative offline disclosures unless connected to a configured live holdings API.',
        style: TextStyle(
          fontSize: 11.5,
          color: AppTheme.textMuted,
          height: 1.4,
        ),
      ),
    );
  }
}
