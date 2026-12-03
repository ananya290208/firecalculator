import 'package:flutter/material.dart';
import '../../../core/insurance_advisor.dart';
import '../../../theme/landing_tokens.dart';
import '../../../utils/currency_formatter.dart';

/// Editorial "Insurance Shield" / "Protection Layer" section on `aananya.in`
/// powered directly by the shared pure-Dart [InsuranceAdvisorService].
class LandingInsuranceShieldSection extends StatefulWidget {
  final double viewportWidth;
  final VoidCallback onOpenInsuranceAdvisor;

  const LandingInsuranceShieldSection({
    super.key,
    required this.viewportWidth,
    required this.onOpenInsuranceAdvisor,
  });

  @override
  State<LandingInsuranceShieldSection> createState() =>
      _LandingInsuranceShieldSectionState();
}

class _LandingInsuranceShieldSectionState
    extends State<LandingInsuranceShieldSection> {
  late final List<HorizonInsuranceSnapshot> _snapshots;
  int _selectedIdx = 1; // Default to 6-Year Horizon

  @override
  void initState() {
    super.initState();
    _snapshots = InsuranceAdvisorService.buildHorizonSnapshots();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = LandingTokens.isDesktop(widget.viewportWidth);
    final bool isTablet = LandingTokens.isTablet(widget.viewportWidth);
    final bool isMobile = LandingTokens.isMobile(widget.viewportWidth);
    final double vPad =
        LandingTokens.sectionVerticalPadding(widget.viewportWidth);

    final snapshot = _snapshots[_selectedIdx];
    final need = snapshot.assessment;
    final archetypes = InsuranceAdvisorService.buildPlanArchetypes(need);

    return Container(
      decoration: const BoxDecoration(
        color: LandingTokens.canvas,
        border: Border(
          top: BorderSide(color: LandingTokens.border, width: 1),
        ),
      ),
      child: LandingSectionContainer(
        viewportWidth: widget.viewportWidth,
        verticalPadding: EdgeInsets.symmetric(vertical: vPad),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double innerWidth = constraints.maxWidth;
            final bool compact = innerWidth < 600;
            final bool wide = innerWidth >= 1024;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Section Heading + Interactive 3/6/7-Yr Horizon Toggle
                _buildHeaderRow(
                  compact: compact,
                  isMobile: isMobile,
                  snapshot: snapshot,
                ),
                const SizedBox(height: 24),

                // Live Preview Banner: FIRE Horizon -> Protection Need Summary
                _buildPreviewCard(
                  snapshot: snapshot,
                  need: need,
                  compact: compact,
                  wide: wide,
                ),
                const SizedBox(height: 22),

                // 5 Protection Archetypes Grid (Responsive <600 1-col, 600-1023 2-col, >=1024 3+2)
                _buildArchetypeGrid(
                  archetypes: archetypes,
                  isDesktop: isDesktop || wide,
                  isTablet: isTablet && !wide,
                ),
                const SizedBox(height: 18),

                // Educational Disclaimer Footer Strip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: LandingTokens.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: LandingTokens.border, width: 1),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: LandingTokens.tealPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          InsuranceAdvisorService.educationalDisclaimer,
                          style: LandingTokens.bodyMedium(
                            color: LandingTokens.slateMuted,
                          ).copyWith(fontSize: 12, height: 1.45),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderRow({
    required bool compact,
    required bool isMobile,
    required HorizonInsuranceSnapshot snapshot,
  }) {
    final copyColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PROTECTION LAYER · INSURANCE SHIELD',
          style: LandingTokens.eyebrow(),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Text(
            'Size every insurance layer directly from your FIRE math.',
            style: LandingTokens.headlineMedium(widget.viewportWidth),
          ),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 660),
          child: Text(
            'See how 3, 6, and 7-year horizons, 6% inflation, MF + EPF compounding, and active SIP/EMI obligations translate into five clear protection archetypes—shared identically between web and app.',
            style: LandingTokens.bodyLarge(
              fontSize: isMobile ? 14.5 : 16,
            ),
          ),
        ),
      ],
    );

    final horizonToggle = Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: LandingTokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LandingTokens.border, width: 1),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: List.generate(_snapshots.length, (i) {
          final yr = _snapshots[i].horizonYears;
          final bool active = i == _selectedIdx;
          return ChoiceChip(
            key: ValueKey('landing_insurance_horizon_${yr}yr'),
            selected: active,
            showCheckmark: false,
            backgroundColor: LandingTokens.canvas,
            selectedColor: LandingTokens.navyPrimary,
            side: BorderSide(
              color: active ? LandingTokens.navyPrimary : LandingTokens.border,
            ),
            label: Text(
              '$yr-Yr FIRE',
              style: LandingTokens.tabularMetric(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : LandingTokens.slateInk,
                letterSpacing: 0,
              ),
            ),
            onSelected: (_) => setState(() => _selectedIdx = i),
          );
        }),
      ),
    );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          copyColumn,
          const SizedBox(height: 16),
          horizonToggle,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: copyColumn),
        const SizedBox(width: 24),
        horizonToggle,
      ],
    );
  }

  Widget _buildPreviewCard({
    required HorizonInsuranceSnapshot snapshot,
    required InsuranceNeedAssessment need,
    required bool compact,
    required bool wide,
  }) {
    final metrics = [
      _ShieldMetricTile(
        label: 'TERM LIFE BRIDGE',
        value: need.isTermSelfInsured
            ? 'Self-Insured'
            : CurrencyFormatter.formatCompactINR(need.termLifeGapRupees),
        sub: 'Target − Corpus + Loans',
        accent: LandingTokens.navyPrimary,
      ),
      _ShieldMetricTile(
        label: 'RETAIL BASE HEALTH',
        value: CurrencyFormatter.formatCompactINR(need.healthBaseTargetRupees),
        sub: 'Start 3+ yrs pre-FIRE',
        accent: LandingTokens.tealPrimary,
      ),
      _ShieldMetricTile(
        label: 'SUPER TOP-UP',
        value: CurrencyFormatter.formatCompactINR(need.superTopUpTargetRupees),
        sub: 'Aggregate annual shield',
        accent: LandingTokens.tealDark,
      ),
      _ShieldMetricTile(
        label: 'INCOME / SIP SHIELD',
        value: CurrencyFormatter.formatCompactINR(
          need.incomeProtectionTargetRupees,
        ),
        sub: '36-mo Spend + SIP + EMI',
        accent: const Color(0xFFB45309),
      ),
      _ShieldMetricTile(
        label: 'LIQUID MED BUFFER',
        value: CurrencyFormatter.formatCompactINR(
          need.medicalLiquidityBufferRupees,
        ),
        sub: '30-mo low-volatility cash',
        accent: LandingTokens.emeraldReadiness,
      ),
    ];

    return Container(
      padding: EdgeInsets.all(compact ? 18 : 24),
      decoration: BoxDecoration(
        color: LandingTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LandingTokens.border, width: 1),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ILLUSTRATIVE ${snapshot.horizonYears}-YEAR FIRE PROTECTION SNAPSHOT',
                    style: LandingTokens.eyebrow(
                      color: LandingTokens.tealPrimary,
                    ).copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹1,25,000/mo spend · 6% inflation · MF + EPF compounding → ${CurrencyFormatter.formatCompactINR(snapshot.projectedCorpusRupees)} projected corpus',
                    style: LandingTokens.bodyMedium(
                      color: LandingTokens.slateSecondary,
                    ).copyWith(fontSize: 13),
                  ),
                ],
              ),
              FilledButton.icon(
                key: const ValueKey('landing_open_insurance_advisor_button'),
                onPressed: widget.onOpenInsuranceAdvisor,
                style: FilledButton.styleFrom(
                  backgroundColor: LandingTokens.tealPrimary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: Size(compact ? double.infinity : 0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.health_and_safety_outlined, size: 18),
                label: Text(
                  'Open Insurance Advisor',
                  style: LandingTokens.labelMedium(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < metrics.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(child: metrics[i]),
                ],
              ],
            )
          else if (!compact)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: metrics[0]),
                    const SizedBox(width: 12),
                    Expanded(child: metrics[1]),
                    const SizedBox(width: 12),
                    Expanded(child: metrics[2]),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: metrics[3]),
                    const SizedBox(width: 12),
                    Expanded(child: metrics[4]),
                  ],
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < metrics.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  metrics[i],
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildArchetypeGrid({
    required List<InsurancePlanTemplate> archetypes,
    required bool isDesktop,
    required bool isTablet,
  }) {
    final cards = archetypes
        .map((plan) => _LandingArchetypeCard(plan: plan))
        .toList();

    if (isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 16),
              Expanded(child: cards[1]),
              const SizedBox(width: 16),
              Expanded(child: cards[2]),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: cards[3]),
              const SizedBox(width: 16),
              Expanded(child: cards[4]),
            ],
          ),
        ],
      );
    }

    if (isTablet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 16),
              Expanded(child: cards[1]),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: cards[2]),
              const SizedBox(width: 16),
              Expanded(child: cards[3]),
            ],
          ),
          const SizedBox(height: 16),
          cards[4],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          cards[i],
        ],
      ],
    );
  }
}

class _ShieldMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color accent;

  const _ShieldMetricTile({
    required this.label,
    required this.value,
    required this.sub,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LandingTokens.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: LandingTokens.eyebrow(
              color: LandingTokens.slateMuted,
            ).copyWith(fontSize: 9.5),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: LandingTokens.tabularMetric(
                fontSize: 20,
                color: accent,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            style: LandingTokens.bodyMedium(
              color: LandingTokens.slateMuted,
            ).copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _LandingArchetypeCard extends StatelessWidget {
  final InsurancePlanTemplate plan;

  const _LandingArchetypeCard({required this.plan});

  IconData get _icon {
    switch (plan.line) {
      case InsuranceLine.termLife:
        return Icons.verified_user_outlined;
      case InsuranceLine.healthBase:
        return Icons.local_hospital_outlined;
      case InsuranceLine.healthSuperTopUp:
        return Icons.layers_outlined;
      case InsuranceLine.disabilityCriticalIllness:
        return Icons.work_history_outlined;
      case InsuranceLine.assetLiabilityBuffer:
        return Icons.account_balance_wallet_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: LandingTokens.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LandingTokens.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: LandingTokens.tealSoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: LandingTokens.tealBorder),
                ),
                child: Icon(_icon, size: 17, color: LandingTokens.tealPrimary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  plan.archetypeBadge,
                  style: LandingTokens.eyebrow(
                    color: LandingTokens.slateMuted,
                  ).copyWith(fontSize: 10),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  CurrencyFormatter.formatCompactINR(plan.targetCoverRupees),
                  style: LandingTokens.tabularMetric(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: LandingTokens.navyPrimary,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            plan.title,
            style: LandingTokens.titleMedium(
              color: LandingTokens.slateInk,
              fontWeight: FontWeight.w800,
            ).copyWith(fontSize: 15.5),
          ),
          const SizedBox(height: 6),
          Text(
            plan.rationale,
            style: LandingTokens.bodyMedium(
              color: LandingTokens.slateSecondary,
            ).copyWith(fontSize: 12.5, height: 1.45),
          ),
          const SizedBox(height: 12),
          const Divider(color: LandingTokens.border, height: 1),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.check_circle_outline_rounded,
                  size: 14,
                  color: LandingTokens.emeraldReadiness,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  plan.mustHaveFeatures.first,
                  style: LandingTokens.bodyMedium(
                    color: LandingTokens.slateInk,
                  ).copyWith(fontSize: 12, height: 1.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.cancel_outlined,
                  size: 14,
                  color: Color(0xFFB91C1C),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Avoid: ${plan.avoidRedFlags.first}',
                  style: LandingTokens.bodyMedium(
                    color: LandingTokens.slateMuted,
                  ).copyWith(fontSize: 12, height: 1.4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
