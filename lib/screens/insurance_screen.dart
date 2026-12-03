import 'package:flutter/material.dart';
import '../controllers/fire_calculator_controller.dart';
import '../models/insurance_models.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/currency_input_field.dart';
import '../widgets/insurance_advisor_panel.dart';
import 'roadmap_screen.dart';

class InsuranceScreen extends StatefulWidget {
  final FireCalculatorController controller;
  final VoidCallback? onNavigateToCalculator;
  final String? userName;
  final String? userEmail;

  const InsuranceScreen({
    super.key,
    required this.controller,
    this.onNavigateToCalculator,
    this.userName,
    this.userEmail,
  });

  @override
  State<InsuranceScreen> createState() => _InsuranceScreenState();
}

class _InsuranceScreenState extends State<InsuranceScreen> {
  void _openOnePagerRoadmap(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoadmapScreen(
          controller: widget.controller,
          userName: widget.userName,
          userEmail: widget.userEmail,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final results = widget.controller.insuranceResults;
        final inputs = widget.controller.insuranceInputs;

        return Scaffold(
          backgroundColor: AppTheme.bgLight,
          body: SafeArea(
            child: SelectionArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeroHeader(results, inputs),
                        const SizedBox(height: 18),
                        _buildAdditionalCoverRecommendationSection(
                            results, inputs),
                        const SizedBox(height: 20),
                        InsuranceAdvisorPanel(controller: widget.controller),
                        const SizedBox(height: 20),
                        _buildHorizonMatrixSection(results),
                        const SizedBox(height: 20),
                        _buildTermLifeStepDownSection(results, inputs),
                        const SizedBox(height: 20),
                        _buildHealthArchitectureSection(results, inputs),
                        const SizedBox(height: 20),
                        _buildDisabilityCriticalIllnessSection(results),
                        const SizedBox(height: 20),
                        _buildBlueprintCustomizer(inputs),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
            },
    );
  }

  // =========================================================================
  // TOP EXECUTIVE HERO HEADER & PROTECTION STATUS
  // =========================================================================

  Widget _buildHeroHeader(InsuranceResults results, InsuranceInputs inputs) {
    Color badgeBg;
    Color badgeColor;
    IconData badgeIcon;

    if (results.overallProtectionScore == 'Fully Protected') {
      badgeBg = const Color(0xFFDCFCE7);
      badgeColor = const Color(0xFF166534);
      badgeIcon = Icons.verified_rounded;
    } else if (results.overallProtectionScore == 'Partially Protected') {
      badgeBg = const Color(0xFFFEF3C7);
      badgeColor = const Color(0xFFB45309);
      badgeIcon = Icons.warning_amber_rounded;
    } else {
      badgeBg = const Color(0xFFFEE2E2);
      badgeColor = const Color(0xFFB91C1C);
      badgeIcon = Icons.error_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryNavy,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.health_and_safety_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'INSURANCE & RISK PROTECTION STACK',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF94A3B8),
                            letterSpacing: 0.8,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Horizon-Mapped Asset & Income Shield',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, size: 14, color: badgeColor),
                    const SizedBox(width: 6),
                    Text(
                      results.overallProtectionScore.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: badgeColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFF1E293B)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _buildHeaderStat(
                label: 'Current Liquid Corpus',
                value: CurrencyFormatter.formatCrores(
                    results.currentLiquidCorpus / 10000000.0),
                sub: '₹3.50 Cr MF + ₹50L EPF',
              ),
              _buildHeaderStat(
                label: 'Monthly Savings Engine',
                value: '₹${CurrencyFormatter.formatINR(results.monthlySavingsEngine)}/mo',
                sub: '₹90k MF SIP + ₹50k EPF',
              ),
              _buildHeaderStat(
                label: '6-Yr Compounded Inflows',
                value: CurrencyFormatter.formatCrores(
                    results.compoundedEngineValue6Yr / 10000000.0),
                sub: '₹1.01 Cr principal deposited',
              ),
              _buildHeaderStat(
                label: 'Selected FIRE Runway',
                value: '${inputs.selectedHorizonYears} Years',
                sub: 'Target: ${CurrencyFormatter.formatCrores(results.targetFireCorpusSelected / 10000000.0)}',
              ),
              FilledButton.icon(
                key: const ValueKey('open_one_pager_roadmap_button'),
                onPressed: () => _openOnePagerRoadmap(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.secondaryTeal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.description_outlined, size: 17),
                label: const Text(
                  'Generate One-Pager Roadmap',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // PROJECTION-BASED ADDITIONAL TERM & HEALTH COVER RECOMMENDATIONS
  // =========================================================================

  Widget _buildAdditionalCoverRecommendationSection(
    InsuranceResults results,
    InsuranceInputs inputs,
  ) {
    final liveYears = widget.controller.inputs.targetYears.round();
    final bool needsTerm = results.additionalTermCoverRecommended > 0;
    final bool needsHealth = results.totalAdditionalHealthCoverRecommended > 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PROJECTION-BASED ADDITIONAL COVER RECOMMENDATION',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.secondaryTeal,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Additional Term & Health Cover for Your $liveYears-Year Retirement Plan',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () => _openOnePagerRoadmap(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryNavy,
                  side: const BorderSide(color: AppTheme.borderLight),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: const Icon(Icons.article_outlined, size: 15),
                label: const Text(
                  'View One-Pager Roadmap',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool stacked = constraints.maxWidth < 760;

              final termCard = _buildCoverGapCard(
                icon: Icons.verified_user_outlined,
                category: 'ADDITIONAL TERM LIFE COVER',
                headline: results.termRecommendationHeadline,
                hasGap: needsTerm,
                actionBadge: needsTerm
                    ? 'Add +${CurrencyFormatter.formatCompactINR(results.additionalTermCoverRecommended)}'
                    : 'Sufficient Cover',
                metrics: [
                  (
                    'Existing Term Policy',
                    CurrencyFormatter.formatCompactINR(
                        inputs.existingTermLifeCover),
                  ),
                  (
                    'Projection Target (30x)',
                    CurrencyFormatter.formatCompactINR(
                        results.liveProjectedTermTarget),
                  ),
                  (
                    'Suggested Bridge Tenure',
                    '${results.recommendedTermTenureYears} Years',
                  ),
                  (
                    'Est. Additional Premium',
                    needsTerm
                        ? '~${CurrencyFormatter.formatINR(results.estimatedAdditionalTermPremiumAnnual)}/yr'
                        : '₹0/yr',
                  ),
                ],
                rationale: results.termRecommendationRationale,
              );

              final healthCard = _buildCoverGapCard(
                icon: Icons.local_hospital_outlined,
                category: 'ADDITIONAL HEALTH INSURANCE COVER',
                headline: results.healthRecommendationHeadline,
                hasGap: needsHealth,
                actionBadge: needsHealth
                    ? 'Add +${CurrencyFormatter.formatCompactINR(results.totalAdditionalHealthCoverRecommended)}'
                    : 'Retirement Ready',
                metrics: [
                  (
                    'Existing Base + Top-Up',
                    '${CurrencyFormatter.formatCompactINR(inputs.existingHealthBaseCover)} + ${CurrencyFormatter.formatCompactINR(inputs.existingSuperTopUpCover)}',
                  ),
                  (
                    'Projected Base Target',
                    CurrencyFormatter.formatCompactINR(
                        results.liveProjectedHealthBaseTarget),
                  ),
                  (
                    'Projected Super Top-Up',
                    CurrencyFormatter.formatCompactINR(
                        results.liveProjectedHealthSuperTopUpTarget),
                  ),
                  (
                    'Est. Additional Premium',
                    needsHealth
                        ? '~${CurrencyFormatter.formatINR(results.estimatedAdditionalHealthPremiumAnnual)}/yr'
                        : '₹0/yr',
                  ),
                ],
                rationale: results.healthRecommendationRationale,
              );

              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    termCard,
                    const SizedBox(height: 14),
                    healthCard,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: termCard),
                  const SizedBox(width: 16),
                  Expanded(child: healthCard),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCoverGapCard({
    required IconData icon,
    required String category,
    required String headline,
    required bool hasGap,
    required String actionBadge,
    required List<(String, String)> metrics,
    required String rationale,
  }) {
    final Color borderColor =
        hasGap ? const Color(0xFFFDE68A) : const Color(0xFFBBF7D0);
    final Color badgeBg =
        hasGap ? const Color(0xFFFEF3C7) : const Color(0xFFDCFCE7);
    final Color badgeFg =
        hasGap ? const Color(0xFFB45309) : const Color(0xFF166534);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: AppTheme.primaryNavy),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  actionBadge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            headline,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryNavy,
            ),
          ),
          const SizedBox(height: 10),
          ...metrics.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      m.$1,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      m.$2,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Divider(color: AppTheme.borderLight, height: 1),
          const SizedBox(height: 8),
          Text(
            rationale,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textMuted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderStat({
    required String label,
    required String value,
    required String sub,
  }) {
    return Container(
      constraints: const BoxConstraints(minWidth: 160),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            sub,
            style: const TextStyle(
              fontSize: 9.5,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // SECTION 1: HORIZON VS REQUIRED INSURANCE PROTECTION MATRIX
  // =========================================================================

  Widget _buildHorizonMatrixSection(InsuranceResults results) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1. FIRE HORIZON VS. REQUIRED INSURANCE PROTECTION MATRIX',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'As investable corpus expands from ₹4.00 Cr to ₹10.47 Cr, insurance shifts from income/debt protection to health/corpus preservation.',
                      style: TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.bgLight,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: const Text(
                  '6% CPI Inflated',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Responsive Table / Matrix of the 4 Horizons
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth >= 780;

              if (isWide) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                    columnSpacing: 20,
                    dataRowMinHeight: 76,
                    dataRowMaxHeight: 88,
                    columns: const [
                      DataColumn(label: Text('Horizon & Corpus', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5))),
                      DataColumn(label: Text('Expense Runway', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5))),
                      DataColumn(label: Text('25x / 30x Targets', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5))),
                      DataColumn(label: Text('Core Insurance Priority & Strategy', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5))),
                    ],
                    rows: results.horizonSnapshots.map((s) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(s.label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppTheme.primaryNavy)),
                                const SizedBox(height: 2),
                                Text(
                                  'Corpus: ${CurrencyFormatter.formatCrores(s.projectedCorpus / 10000000.0)}',
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: AppTheme.primaryGreen),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Base: ₹${CurrencyFormatter.formatINR(s.monthlyExpenseBase)}/mo', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text('Upper: ₹${CurrencyFormatter.formatINR(s.monthlyExpenseUpper)}/mo', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.accentAmber)),
                              ],
                            ),
                          ),
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Base: ${CurrencyFormatter.formatCrores(s.fireTarget25xBase / 10000000.0)} / ${CurrencyFormatter.formatCrores(s.fireTarget30xBase / 10000000.0)}', style: const TextStyle(fontSize: 11)),
                                const SizedBox(height: 2),
                                Text('Upper: ${CurrencyFormatter.formatCrores(s.fireTarget25xUpper / 10000000.0)} / ${CurrencyFormatter.formatCrores(s.fireTarget30xUpper / 10000000.0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                          DataCell(
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 380),
                              child: Text(
                                s.corePriority,
                                style: const TextStyle(fontSize: 11, height: 1.35, color: AppTheme.textDark),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                );
              }

              // Card-based view for narrower mobile screens
              return Column(
                children: results.horizonSnapshots.map((s) => _buildMobileHorizonCard(s)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMobileHorizonCard(HorizonInsuranceSnapshot s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(s.label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppTheme.primaryNavy)),
              Text('Corpus: ${CurrencyFormatter.formatCrores(s.projectedCorpus / 10000000.0)}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppTheme.primaryGreen)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Base: ₹${CurrencyFormatter.formatINR(s.monthlyExpenseBase)}/mo (25x: ${CurrencyFormatter.formatCrores(s.fireTarget25xBase / 10000000.0)})', style: const TextStyle(fontSize: 11.5)),
          Text('Upper: ₹${CurrencyFormatter.formatINR(s.monthlyExpenseUpper)}/mo (30x: ${CurrencyFormatter.formatCrores(s.fireTarget30xUpper / 10000000.0)})', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(s.corePriority, style: const TextStyle(fontSize: 11, height: 1.35, color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  // =========================================================================
  // SECTION 2A: TERM LIFE COVER FORMULA (DYNAMIC STEP-DOWN)
  // =========================================================================

  Widget _buildTermLifeStepDownSection(
      InsuranceResults results, InsuranceInputs inputs) {
    final bool hasGap = results.netTermLifeGap > 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '2A. TERM LIFE COVER FORMULA (DYNAMIC STEP-DOWN)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Term Cover = max(0, Target FIRE Corpus - Liquid Corpus) + Outstanding Loans + Dependent Milestones',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: hasGap ? const Color(0xFFFEF3C7) : const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  hasGap
                      ? 'Gap: ${CurrencyFormatter.formatCrores(results.netTermLifeGap / 10000000.0)}'
                      : 'Fully Covered',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: hasGap ? const Color(0xFFB45309) : const Color(0xFF166534),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Math Breakdown Container
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              children: [
                _buildFormulaComponent(
                  label: 'Lifestyle Gap to Target',
                  value: CurrencyFormatter.formatCrores(
                      results.lifestyleGapSelected / 10000000.0),
                  sub: 'Target - Liquid Corpus',
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text('+', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                ),
                _buildFormulaComponent(
                  label: 'Active Loan Balances',
                  value: CurrencyFormatter.formatCrores(
                      results.totalActiveLiabilities / 10000000.0),
                  sub: 'From Liabilities Module',
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text('+', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                ),
                _buildFormulaComponent(
                  label: 'Dependent Milestones',
                  value: CurrencyFormatter.formatCrores(
                      results.totalDependentMilestones / 10000000.0),
                  sub: 'Education & Marriage',
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text('=', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                ),
                _buildFormulaComponent(
                  label: 'Total Required Term',
                  value: CurrencyFormatter.formatCrores(
                      results.recommendedTermLifeCover / 10000000.0),
                  sub: 'Existing: ${CurrencyFormatter.formatCrores(inputs.existingTermLifeCover / 10000000.0)}',
                  isHighlight: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Step Down Trajectory Insight
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.trending_down_rounded, size: 18, color: AppTheme.primaryNavy),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Dynamic Step-Down Trajectory: At Year 0, term cover peaks to protect your family from lifestyle disruption & debt. By Year 6–7, as liquid corpus hits ₹9.39 Cr–₹10.47 Cr, you reach Full Corpus Autonomy and term life can step down to zero or minimal legacy amounts.',
                    style: TextStyle(fontSize: 11.5, color: AppTheme.textDark, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormulaComponent({
    required String label,
    required String value,
    required String sub,
    bool isHighlight = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: isHighlight ? AppTheme.primaryNavy : AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 1),
        Text(sub, style: const TextStyle(fontSize: 9.5, color: AppTheme.textMuted)),
      ],
    );
  }

  // =========================================================================
  // SECTION 2B: HEALTH INSURANCE ARCHITECTURE (3 LAYERS)
  // =========================================================================

  Widget _buildHealthArchitectureSection(
      InsuranceResults results, InsuranceInputs inputs) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '2B. HEALTH INSURANCE ARCHITECTURE (BASE + SUPER TOP-UP)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Multi-layered medical shield to protect your ₹5.40 Cr–₹9.02 Cr equity mutual fund bucket from medical inflation.',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '3-Layer Stack',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 3-Tier Layer Cards
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth >= 720;

              final layers = [
                _buildHealthLayerCard(
                  layer: 'LAYER 1: INDEPENDENT BASE POLICY',
                  cover: CurrencyFormatter.formatCrores(
                      results.recommendedBaseHealthCover / 10000000.0),
                  color: AppTheme.primaryNavy,
                  title: '₹10L–₹15L Family Floater',
                  desc:
                      'Acquire outside employer cover 3–4 years prior to retirement. Ensures 24–36 month pre-existing disease (PED) waiting periods elapse before corporate exit.',
                  existing:
                      'Existing: ${CurrencyFormatter.formatCrores(inputs.existingHealthBaseCover / 10000000.0)}',
                ),
                _buildHealthLayerCard(
                  layer: 'LAYER 2: AGGREGATE SUPER TOP-UP',
                  cover: CurrencyFormatter.formatCrores(
                      results.recommendedSuperTopUpCover / 10000000.0),
                  color: AppTheme.primaryGreen,
                  title: '₹25L–₹50L High-Deductible Top-Up',
                  desc:
                      'Annual aggregate deductible matched to your base cover. Protects equity compounding bucket from catastrophic hospital bills at extremely cost-effective premiums (~₹10.5k/yr).',
                  existing:
                      'Existing: ${CurrencyFormatter.formatCrores(inputs.existingSuperTopUpCover / 10000000.0)}',
                ),
                _buildHealthLayerCard(
                  layer: 'LAYER 3: EXPENSE BUDGET INTEGRATION',
                  cover: '₹${CurrencyFormatter.formatINR(results.monthlyHealthcareImpact)}/mo',
                  color: AppTheme.accentAmber,
                  title: 'Perpetual FIRE Medical Reserve',
                  desc:
                      'Combines annual premiums (~₹38.5k) + ₹1.5L/yr out-of-pocket medical buffer directly into monthly living expenses. Sized to add ${CurrencyFormatter.formatCrores(results.additionalFireCorpusRequired30x / 10000000.0)} at 30x.',
                  existing:
                      'Annual Budget: ₹${CurrencyFormatter.formatINR(results.totalAnnualHealthcareBudget)}/yr',
                ),
              ];

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: layers[0]),
                    const SizedBox(width: 12),
                    Expanded(child: layers[1]),
                    const SizedBox(width: 12),
                    Expanded(child: layers[2]),
                  ],
                );
              }

              return Column(
                children: layers.map((l) => Padding(padding: const EdgeInsets.only(bottom: 12), child: l)).toList(),
              );
            },
          ),
          const SizedBox(height: 14),

          // Pre-Existing Disease (PED) Waiting Period Warning
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined, size: 20, color: AppTheme.accentAmber),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    results.pedWaitingPeriodGuidance,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF92400E), height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthLayerCard({
    required String layer,
    required String cover,
    required Color color,
    required String title,
    required String desc,
    required String existing,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(layer, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: color, letterSpacing: 0.6)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.primaryNavy)),
          const SizedBox(height: 2),
          Text(cover, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 6),
          Text(desc, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted, height: 1.35)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Text(existing, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // SECTION 2C: DISABILITY & CRITICAL ILLNESS (PROTECTING SAVINGS ENGINE)
  // =========================================================================

  Widget _buildDisabilityCriticalIllnessSection(InsuranceResults results) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '2C. DISABILITY & CRITICAL ILLNESS (PROTECTING THE ₹1.40L/MO ACCUMULATION ENGINE)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryNavy,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Over 6 years, your ₹90k/mo MF SIP + ₹50k/mo EPF contributes ₹1.01 Cr of principal and compounds to ~₹1.89 Cr of your final corpus.',
            style: TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 14),

          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth >= 640;

              final cards = [
                _buildProtectionCard(
                  icon: Icons.personal_injury_outlined,
                  color: AppTheme.primaryNavy,
                  title: 'Personal Accident (PA) with Permanent Disability',
                  recommended: CurrencyFormatter.formatCrores(
                      results.recommendedPersonalAccidentCover / 10000000.0),
                  desc:
                      'Sized to 5x annual expenses + active debt. Protects against total/partial disablement to keep wealth accumulation on track.',
                ),
                _buildProtectionCard(
                  icon: Icons.healing_rounded,
                  color: AppTheme.primaryGreen,
                  title: 'Critical Illness (CI) Lump-Sum Rider',
                  recommended: CurrencyFormatter.formatCrores(
                      results.recommendedCriticalIllnessCover / 10000000.0),
                  desc:
                      'Sized to 3–5 years living expenses (~₹60L–₹1.20 Cr). Disburses lump sum on diagnosis (cancer, stroke, cardiac) to keep SIPs uninterrupted without selling equities.',
                ),
              ];

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: cards[0]),
                    const SizedBox(width: 14),
                    Expanded(child: cards[1]),
                  ],
                );
              }

              return Column(
                children: [
                  cards[0],
                  const SizedBox(height: 12),
                  cards[1],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProtectionCard({
    required IconData icon,
    required Color color,
    required String title,
    required String recommended,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppTheme.primaryNavy)),
                const SizedBox(height: 2),
                Text('Recommended: $recommended', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: color)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // SECTION 3: INTERACTIVE BLUEPRINT CUSTOMIZER (STRICTLY 2 CONTROLS PER ROW)
  // =========================================================================

  Widget _buildBlueprintCustomizer(InsuranceInputs inputs) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '3. CUSTOMIZE YOUR EXACT INSURANCE BLUEPRINT',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Fine-tune your horizon, active dependents, and existing policies to calculate exact policy numbers.',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                icon: const Icon(Icons.refresh_rounded, size: 14),
                label: const Text('Reset Defaults', style: TextStyle(fontSize: 11)),
                onPressed: () {
                  widget.controller.updateInsuranceInputs(const InsuranceInputs());
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Two controls per row on Desktop / Tablet
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth >= 680;

              final fields = [
                // 1. Target Horizon Selector
                _buildHorizonSelectorField(inputs),
                // 2. Expense Baseline Scenario
                _buildExpenseScenarioField(inputs),
                // 3. Existing Term Life Cover
                CurrencyInputField(
                  label: 'Existing Term Life Cover (₹)',
                  guidance: 'Your current active personal term life sum insured',
                  initialValue: inputs.existingTermLifeCover,
                  type: InputType.currency,
                  quickChips: const [10000000.0, 15000000.0, 20000000.0, 30000000.0],
                  onChanged: (val) {
                    widget.controller.updateInsuranceInputs(
                      inputs.copyWith(existingTermLifeCover: val),
                    );
                  },
                ),
                // 4. Existing Base Health Cover
                CurrencyInputField(
                  label: 'Existing Base Health Floater (₹)',
                  guidance: 'Personal independent health insurance sum insured outside employer',
                  initialValue: inputs.existingHealthBaseCover,
                  type: InputType.currency,
                  quickChips: const [500000.0, 1000000.0, 1500000.0, 2500000.0],
                  onChanged: (val) {
                    widget.controller.updateInsuranceInputs(
                      inputs.copyWith(existingHealthBaseCover: val),
                    );
                  },
                ),
                // 5. Existing Super Top-Up Cover
                CurrencyInputField(
                  label: 'Existing Super Top-Up Cover (₹)',
                  guidance: 'High-deductible aggregate super top-up policy',
                  initialValue: inputs.existingSuperTopUpCover,
                  type: InputType.currency,
                  quickChips: const [1500000.0, 2500000.0, 5000000.0, 10000000.0],
                  onChanged: (val) {
                    widget.controller.updateInsuranceInputs(
                      inputs.copyWith(existingSuperTopUpCover: val),
                    );
                  },
                ),
                // 6. Existing Critical Illness Cover
                CurrencyInputField(
                  label: 'Existing Critical Illness / PA Cover (₹)',
                  guidance: 'Active lump-sum critical illness or personal accident policies',
                  initialValue: inputs.existingCriticalIllnessCover,
                  type: InputType.currency,
                  quickChips: const [1000000.0, 2500000.0, 5000000.0, 10000000.0],
                  onChanged: (val) {
                    widget.controller.updateInsuranceInputs(
                      inputs.copyWith(existingCriticalIllnessCover: val),
                    );
                  },
                ),
              ];

              if (isWide) {
                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: fields[0]),
                        const SizedBox(width: 18),
                        Expanded(child: fields[1]),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: fields[2]),
                        const SizedBox(width: 18),
                        Expanded(child: fields[3]),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: fields[4]),
                        const SizedBox(width: 18),
                        Expanded(child: fields[5]),
                      ],
                    ),
                  ],
                );
              }

              return Column(
                children: fields
                    .map((f) => Padding(padding: const EdgeInsets.only(bottom: 14), child: f))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHorizonSelectorField(InsuranceInputs inputs) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Target FIRE Horizon Runway',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primaryNavy),
          ),
          const SizedBox(height: 2),
          const Text(
            'Select horizon to evaluate lifestyle gap and dynamic term step-down',
            style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [3, 6, 7].map((yr) {
              final isSel = inputs.selectedHorizonYears == yr;
              return ChoiceChip(
                label: Text('$yr Years Runway', style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.w700 : FontWeight.w500)),
                selected: isSel,
                selectedColor: AppTheme.primaryNavy,
                labelStyle: TextStyle(color: isSel ? Colors.white : AppTheme.textDark),
                onSelected: (_) {
                  widget.controller.updateInsuranceInputs(
                    inputs.copyWith(selectedHorizonYears: yr),
                  );
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseScenarioField(InsuranceInputs inputs) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lifestyle Sizing Scenario',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primaryNavy),
          ),
          const SizedBox(height: 2),
          const Text(
            'Base (₹1.25L/mo) vs. Upper (₹2.00L/mo) 30x FIRE benchmark',
            style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                label: const Text('Upper (₹2.00L/mo)', style: TextStyle(fontSize: 11)),
                selected: inputs.expenseScenario == ExpenseScenarioType.upper,
                selectedColor: AppTheme.primaryGreen,
                labelStyle: TextStyle(
                    color: inputs.expenseScenario == ExpenseScenarioType.upper
                        ? Colors.white
                        : AppTheme.textDark,
                    fontWeight: FontWeight.w700),
                onSelected: (_) {
                  widget.controller.updateInsuranceInputs(
                    inputs.copyWith(expenseScenario: ExpenseScenarioType.upper),
                  );
                },
              ),
              ChoiceChip(
                label: const Text('Base (₹1.25L/mo)', style: TextStyle(fontSize: 11)),
                selected: inputs.expenseScenario == ExpenseScenarioType.base,
                selectedColor: AppTheme.primaryNavy,
                labelStyle: TextStyle(
                    color: inputs.expenseScenario == ExpenseScenarioType.base
                        ? Colors.white
                        : AppTheme.textDark,
                    fontWeight: FontWeight.w700),
                onSelected: (_) {
                  widget.controller.updateInsuranceInputs(
                    inputs.copyWith(expenseScenario: ExpenseScenarioType.base),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
