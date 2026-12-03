import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/fire_calculator_controller.dart';
import '../core/insurance_advisor.dart';
import '../state/insurance_advisor_providers.dart';
import '../theme/app_theme.dart';
import '../theme/landing_tokens.dart';
import '../utils/currency_formatter.dart';

/// Interactive FIRE-linked Insurance Needs, 5 Plan Archetypes & Local Quote Scorer.
///
/// Works seamlessly with Riverpod (`ProviderScope`) in the full app and also
/// degrades gracefully if mounted standalone without a `ProviderScope` in tests.
class InsuranceAdvisorPanel extends StatefulWidget {
  final FireCalculatorController controller;

  const InsuranceAdvisorPanel({
    super.key,
    required this.controller,
  });

  @override
  State<InsuranceAdvisorPanel> createState() => _InsuranceAdvisorPanelState();
}

class _InsuranceAdvisorPanelState extends State<InsuranceAdvisorPanel> {
  InsuranceQuotesNotifier? _fallbackQuotesNotifier;
  List<UserInsuranceQuote> _quotes = const [];
  ProviderSubscription<List<UserInsuranceQuote>>? _riverpodSub;
  VoidCallback? _fallbackUnsub;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    try {
      final container = ProviderScope.containerOf(context, listen: false);
      _quotes = container.read(insuranceQuotesProvider);
      _riverpodSub = container.listen<List<UserInsuranceQuote>>(
        insuranceQuotesProvider,
        (prev, next) {
          if (mounted) {
            setState(() => _quotes = next);
          }
        },
      );
    } catch (_) {
      // Mounted without ProviderScope (e.g. isolated widget test)
      final notifier = InsuranceQuotesNotifier();
      _fallbackQuotesNotifier = notifier;
      _fallbackUnsub = notifier.addListener((state) {
        if (mounted) {
          setState(() => _quotes = state);
        }
      });
    }
  }

  @override
  void dispose() {
    _riverpodSub?.close();
    _fallbackUnsub?.call();
    _fallbackQuotesNotifier?.dispose();
    super.dispose();
  }

  InsuranceQuotesNotifier _resolveNotifier() {
    if (_fallbackQuotesNotifier != null) return _fallbackQuotesNotifier!;
    final container = ProviderScope.containerOf(context, listen: false);
    return container.read(insuranceQuotesProvider.notifier);
  }

  Future<void> _openQuoteDialog({UserInsuranceQuote? existing}) async {
    final isEdit = existing != null;
    InsuranceLine selectedLine = existing?.line ?? InsuranceLine.healthBase;
    final labelCtrl = TextEditingController(text: existing?.planLabel ?? '');
    final coverCtrl = TextEditingController(
      text: existing != null
          ? existing.sumInsuredRupees.toStringAsFixed(0)
          : '1500000',
    );
    final premiumCtrl = TextEditingController(
      text: existing != null
          ? existing.annualPremiumRupees.toStringAsFixed(0)
          : '24000',
    );
    final deductibleCtrl = TextEditingController(
      text: existing != null
          ? existing.deductibleRupees.toStringAsFixed(0)
          : '0',
    );
    final waitingCtrl = TextEditingController(
      text: (existing?.waitingPeriodMonths ?? 24).toString(),
    );
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    bool hasRoomRentCap = existing?.hasRoomRentCap ?? false;
    bool hasCoPay = existing?.hasCoPay ?? false;

    final saved = await showDialog<UserInsuranceQuote>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final bool isHealth = selectedLine == InsuranceLine.healthBase ||
                selectedLine == InsuranceLine.healthSuperTopUp;
            return AlertDialog(
              title: Text(
                isEdit ? 'Edit Saved Insurance Quote' : 'Add Insurance Quote to Score',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryNavy,
                ),
              ),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Enter your own quote or existing policy figures locally (no live scraping).',
                        style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<InsuranceLine>(
                        initialValue: selectedLine,
                        decoration: const InputDecoration(
                          labelText: 'Protection Line',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: InsuranceLine.values
                            .map(
                              (line) => DropdownMenuItem(
                                value: line,
                                child: Text(line.displayName),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          setDialogState(() {
                            selectedLine = val;
                            if (!isEdit) {
                              if (val == InsuranceLine.healthSuperTopUp &&
                                  deductibleCtrl.text == '0') {
                                deductibleCtrl.text = '1500000';
                                coverCtrl.text = '3500000';
                              } else if (val == InsuranceLine.healthBase) {
                                deductibleCtrl.text = '0';
                                coverCtrl.text = '1500000';
                              }
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: const ValueKey('quote_plan_label_field'),
                        controller: labelCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Plan / Policy Label (e.g. Retail Base Floater A)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              key: const ValueKey('quote_sum_insured_field'),
                              controller: coverCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Sum Insured (₹)',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              key: const ValueKey('quote_premium_field'),
                              controller: premiumCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Annual Premium (₹)',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: deductibleCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Deductible (₹)',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: waitingCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Waiting Period (Months)',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (isHealth) ...[
                        const SizedBox(height: 8),
                        SwitchListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Has Room-Rent Cap / Sub-Limit',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                          value: hasRoomRentCap,
                          onChanged: (v) =>
                              setDialogState(() => hasRoomRentCap = v),
                        ),
                      ],
                      SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Has Co-Pay Clause',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                        value: hasCoPay,
                        onChanged: (v) => setDialogState(() => hasCoPay = v),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: notesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Policy Notes (optional)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  key: const ValueKey('save_insurance_quote_button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: LandingTokens.tealPrimary,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.check_rounded, size: 16),
                  label: Text(isEdit ? 'Update Quote' : 'Save & Score'),
                  onPressed: () {
                    final label = labelCtrl.text.trim().isEmpty
                        ? '${selectedLine.shortLabel} Quote'
                        : labelCtrl.text.trim();
                    final sumInsured =
                        double.tryParse(coverCtrl.text.replaceAll(',', '').trim()) ??
                            0.0;
                    final premium = double.tryParse(
                          premiumCtrl.text.replaceAll(',', '').trim(),
                        ) ??
                        0.0;
                    final deductible = double.tryParse(
                          deductibleCtrl.text.replaceAll(',', '').trim(),
                        ) ??
                        0.0;
                    final waiting = int.tryParse(waitingCtrl.text.trim()) ?? 24;

                    Navigator.of(dialogCtx).pop(
                      UserInsuranceQuote(
                        id: existing?.id ?? '',
                        line: selectedLine,
                        planLabel: label,
                        sumInsuredRupees: sumInsured,
                        annualPremiumRupees: premium,
                        deductibleRupees: deductible,
                        hasRoomRentCap: hasRoomRentCap,
                        waitingPeriodMonths: waiting,
                        hasCoPay: hasCoPay,
                        notes: notesCtrl.text.trim(),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );

    if (saved != null) {
      final notifier = _resolveNotifier();
      if (isEdit) {
        await notifier.updateQuote(saved);
      } else {
        await notifier.addQuote(saved);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final need = assessNeedsFromController(widget.controller);
    final archetypes = InsuranceAdvisorService.buildPlanArchetypes(need);
    final scoredEntries = _quotes
        .map(
          (q) => ScoredQuoteEntry(
            quote: q,
            score: InsuranceAdvisorService.scoreQuote(quote: q, need: need),
          ),
        )
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final bool isMobile = width < 600;
        final bool isDesktop = width >= 1024;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildLiveNeedsSection(need, isMobile: isMobile, isDesktop: isDesktop),
            const SizedBox(height: 20),
            _buildArchetypesSection(
              archetypes,
              isMobile: isMobile,
              isDesktop: isDesktop,
            ),
            const SizedBox(height: 20),
            _buildLocalQuoteComparisonSection(
              need: need,
              entries: scoredEntries,
              isMobile: isMobile,
            ),
            const SizedBox(height: 16),
            _buildEducationalDisclaimerCard(),
          ],
        );
      },
    );
  }

  Widget _buildLiveNeedsSection(
    InsuranceNeedAssessment need, {
    required bool isMobile,
    required bool isDesktop,
  }) {
    final cards = [
      _NeedCardData(
        line: InsuranceLine.termLife,
        title: 'TERM LIFE GAP',
        amount: need.isTermSelfInsured
            ? '₹0 (Self-Insured)'
            : CurrencyFormatter.formatCompactINR(need.termLifeGapRupees),
        formula:
            'max(0, 30x Target − Corpus) + Loans (${CurrencyFormatter.formatCompactINR(need.outstandingLoansRupees)})',
        accent: AppTheme.primaryNavy,
      ),
      _NeedCardData(
        line: InsuranceLine.healthBase,
        title: 'RETAIL BASE HEALTH',
        amount: CurrencyFormatter.formatCompactINR(need.healthBaseTargetRupees),
        formula: 'Independent family floater outside employer cover',
        accent: LandingTokens.tealPrimary,
      ),
      _NeedCardData(
        line: InsuranceLine.healthSuperTopUp,
        title: 'AGGREGATE SUPER TOP-UP',
        amount: CurrencyFormatter.formatCompactINR(need.superTopUpTargetRupees),
        formula: 'Annual aggregate deductible matched to Base Health',
        accent: LandingTokens.tealDark,
      ),
      _NeedCardData(
        line: InsuranceLine.disabilityCriticalIllness,
        title: 'INCOME & SIP/EMI SHIELD',
        amount: CurrencyFormatter.formatCompactINR(
          need.incomeProtectionTargetRupees,
        ),
        formula:
            '36 mo × (${CurrencyFormatter.formatINR(need.monthlyTotalCommitmentsRupees)}/mo Spend+SIP+EMI)',
        accent: const Color(0xFFB45309),
      ),
      _NeedCardData(
        line: InsuranceLine.assetLiabilityBuffer,
        title: 'MEDICAL LIQUID BUFFER',
        amount: CurrencyFormatter.formatCompactINR(
          need.medicalLiquidityBufferRupees,
        ),
        formula:
            '30 mo × ${CurrencyFormatter.formatINR(need.monthlyExpensesRupees)}/mo in Liquid / Arbitrage',
        accent: LandingTokens.emeraldReadiness,
      ),
    ];

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FIRE-LINKED INSURANCE NEEDS ADVISOR',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: LandingTokens.tealPrimary,
                      letterSpacing: 0.7,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '5 Protection Lines Sized Live From Your FIRE Inputs',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: LandingTokens.tealSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: LandingTokens.tealBorder),
                ),
                child: Text(
                  '${need.horizonYears}-Yr Horizon · ${(need.inflationRate * 100).toStringAsFixed(1)}% Inflation',
                  style: LandingTokens.tabularMetric(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: LandingTokens.tealDark,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: _buildNeedTile(cards[i])),
                ],
              ],
            )
          else if (!isMobile)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildNeedTile(cards[0])),
                    const SizedBox(width: 10),
                    Expanded(child: _buildNeedTile(cards[1])),
                    const SizedBox(width: 10),
                    Expanded(child: _buildNeedTile(cards[2])),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildNeedTile(cards[3])),
                    const SizedBox(width: 10),
                    Expanded(child: _buildNeedTile(cards[4])),
                  ],
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _buildNeedTile(cards[i]),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildNeedTile(_NeedCardData data) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            data.title,
            style: LandingTokens.eyebrow(
              color: LandingTokens.slateMuted,
            ).copyWith(fontSize: 9.5),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              data.amount,
              style: LandingTokens.tabularMetric(
                fontSize: 20,
                color: data.accent,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            data.formula,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArchetypesSection(
    List<InsurancePlanTemplate> archetypes, {
    required bool isMobile,
    required bool isDesktop,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'PLAN ARCHETYPE CHECKLISTS',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: LandingTokens.tealPrimary,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'What to Look For & Red Flags to Avoid Across All 5 Layers',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryNavy,
            ),
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < archetypes.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _buildArchetypeExpansionCard(archetypes[i], isMobile: isMobile),
          ],
        ],
      ),
    );
  }

  Widget _buildArchetypeExpansionCard(
    InsurancePlanTemplate plan, {
    required bool isMobile,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          initiallyExpanded: plan.line == InsuranceLine.termLife,
          title: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plan.timingGuidance,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: LandingTokens.border),
                  ),
                  child: Text(
                    CurrencyFormatter.formatCompactINR(plan.targetCoverRupees),
                    style: LandingTokens.tabularMetric(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryNavy,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            ],
          ),
          children: [
            Text(
              plan.rationale,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.textDark,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            if (isMobile)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildChecklistColumn(
                    heading: 'MUST-HAVE FEATURES',
                    items: plan.mustHaveFeatures,
                    icon: Icons.check_circle_rounded,
                    color: LandingTokens.emeraldReadiness,
                    bg: LandingTokens.emeraldSoft,
                    border: LandingTokens.emeraldBorder,
                  ),
                  const SizedBox(height: 10),
                  _buildChecklistColumn(
                    heading: 'AVOID RED FLAGS',
                    items: plan.avoidRedFlags,
                    icon: Icons.warning_amber_rounded,
                    color: const Color(0xFFB91C1C),
                    bg: const Color(0xFFFEF2F2),
                    border: const Color(0xFFFECACA),
                  ),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildChecklistColumn(
                      heading: 'MUST-HAVE FEATURES',
                      items: plan.mustHaveFeatures,
                      icon: Icons.check_circle_rounded,
                      color: LandingTokens.emeraldReadiness,
                      bg: LandingTokens.emeraldSoft,
                      border: LandingTokens.emeraldBorder,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildChecklistColumn(
                      heading: 'AVOID RED FLAGS',
                      items: plan.avoidRedFlags,
                      icon: Icons.warning_amber_rounded,
                      color: const Color(0xFFB91C1C),
                      bg: const Color(0xFFFEF2F2),
                      border: const Color(0xFFFECACA),
                    ),
                  ),
                ],
              ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildChecklistColumn({
    required String heading,
    required List<String> items,
    required IconData icon,
    required Color color,
    required Color bg,
    required Color border,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(icon, size: 14, color: color),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textDark,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLocalQuoteComparisonSection({
    required InsuranceNeedAssessment need,
    required List<ScoredQuoteEntry> entries,
    required bool isMobile,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LOCAL QUOTE SCORING & COMPARISON',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: LandingTokens.tealPrimary,
                      letterSpacing: 0.7,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Compare Your Saved Quotes Against Live FIRE Targets',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                ],
              ),
              FilledButton.icon(
                key: const ValueKey('add_insurance_quote_button'),
                onPressed: () => _openQuoteDialog(),
                style: FilledButton.styleFrom(
                  backgroundColor: LandingTokens.tealPrimary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Add Quote',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (entries.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: LandingTokens.canvas,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: LandingTokens.border),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.fact_check_outlined,
                    size: 28,
                    color: LandingTokens.slateMuted,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'No quotes added yet. Add quotes you receive from insurers to score target cover fit, deductible alignment, room-rent/waiting-period flags, and annual FIRE budget impact locally.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textMuted,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            )
          else if (isMobile)
            // Strict responsive guardrail: Cards on < 600dp (never DataTable)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < entries.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _buildMobileQuoteCard(entries[i]),
                ],
              ],
            )
          else
            // Tablet & Desktop (>= 600dp): Clean DataTable
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                key: const ValueKey('insurance_quotes_datatable'),
                headingRowColor: WidgetStateProperty.all(LandingTokens.canvas),
                columnSpacing: 20,
                columns: const [
                  DataColumn(label: Text('Plan Label', style: TextStyle(fontWeight: FontWeight.w700))),
                  DataColumn(label: Text('Line', style: TextStyle(fontWeight: FontWeight.w700))),
                  DataColumn(label: Text('Sum Insured', style: TextStyle(fontWeight: FontWeight.w700))),
                  DataColumn(label: Text('Annual Premium', style: TextStyle(fontWeight: FontWeight.w700))),
                  DataColumn(label: Text('Flags / Deductible', style: TextStyle(fontWeight: FontWeight.w700))),
                  DataColumn(label: Text('Local Fit Score', style: TextStyle(fontWeight: FontWeight.w700))),
                  DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.w700))),
                ],
                rows: entries.map((entry) {
                  final q = entry.quote;
                  final s = entry.score;
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          q.planLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                      ),
                      DataCell(Text(q.line.shortLabel)),
                      DataCell(
                        Text(
                          CurrencyFormatter.formatCompactINR(q.sumInsuredRupees),
                          style: LandingTokens.tabularMetric(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryNavy,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          '${CurrencyFormatter.formatINR(q.annualPremiumRupees)}/yr (${s.annualBudgetImpactPct.toStringAsFixed(1)}%)',
                          style: LandingTokens.tabularMetric(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          _flagSummary(q),
                          style: const TextStyle(fontSize: 11.5),
                        ),
                      ),
                      DataCell(_buildScoreBadge(s)),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit Quote',
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              onPressed: () => _openQuoteDialog(existing: q),
                            ),
                            IconButton(
                              tooltip: 'Delete Quote',
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: Color(0xFFB91C1C),
                              ),
                              onPressed: () =>
                                  _resolveNotifier().deleteQuote(q.id),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMobileQuoteCard(ScoredQuoteEntry entry) {
    final q = entry.quote;
    final s = entry.score;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      q.planLabel,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    Text(
                      q.line.displayName,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              _buildScoreBadge(s),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              Text(
                'Cover: ${CurrencyFormatter.formatCompactINR(q.sumInsuredRupees)}',
                style: LandingTokens.tabularMetric(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryNavy,
                  letterSpacing: 0,
                ),
              ),
              Text(
                'Premium: ${CurrencyFormatter.formatINR(q.annualPremiumRupees)}/yr (${s.annualBudgetImpactPct.toStringAsFixed(1)}%)',
                style: LandingTokens.tabularMetric(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _flagSummary(q),
            style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
          ),
          if (s.warnings.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '⚠️ ${s.warnings.first}',
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFFB45309),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => _openQuoteDialog(existing: q),
                icon: const Icon(Icons.edit_outlined, size: 15),
                label: const Text('Edit'),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB91C1C),
                ),
                onPressed: () => _resolveNotifier().deleteQuote(q.id),
                icon: const Icon(Icons.delete_outline_rounded, size: 15),
                label: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _flagSummary(UserInsuranceQuote q) {
    final parts = <String>[];
    if (q.deductibleRupees > 0) {
      parts.add('Ded: ${CurrencyFormatter.formatCompactINR(q.deductibleRupees)}');
    }
    if (q.hasRoomRentCap) parts.add('Room Cap');
    if (q.hasCoPay) parts.add('Co-Pay');
    parts.add('Wait: ${q.waitingPeriodMonths}m');
    return parts.join(' · ');
  }

  Widget _buildScoreBadge(QuoteScoreResult score) {
    final bool strong = score.totalScore >= 80;
    final bool mod = score.totalScore >= 60 && score.totalScore < 80;
    final Color fg = strong
        ? LandingTokens.emeraldReadiness
        : (mod ? const Color(0xFFB45309) : const Color(0xFFB91C1C));
    final Color bg = strong
        ? LandingTokens.emeraldSoft
        : (mod ? const Color(0xFFFEF3C7) : const Color(0xFFFEF2F2));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fg.withOpacity(0.35)),
      ),
      child: Text(
        '${score.totalScore}/100 · ${score.verdict}',
        style: LandingTokens.tabularMetric(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: fg,
          letterSpacing: 0,
        ),
      ),
    );
  }

  Widget _buildEducationalDisclaimerCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LandingTokens.border),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              size: 16,
              color: LandingTokens.tealPrimary,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              InsuranceAdvisorService.educationalDisclaimer,
              style: TextStyle(
                fontSize: 11.5,
                color: AppTheme.textMuted,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NeedCardData {
  final InsuranceLine line;
  final String title;
  final String amount;
  final String formula;
  final Color accent;

  const _NeedCardData({
    required this.line,
    required this.title,
    required this.amount,
    required this.formula,
    required this.accent,
  });
}
