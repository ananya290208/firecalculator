import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/fire_calculator_controller.dart';
import '../models/insurance_models.dart';
import '../services/insurance_service.dart';
import '../theme/app_theme.dart';
import '../theme/landing_tokens.dart';
import '../utils/currency_formatter.dart';
import '../widgets/currency_input_field.dart';
import 'roadmap_screen.dart';

/// Focused, zero-fluff 2-step Insurance Planner wired directly to live FIRE state.
///
/// Step 1: Required Insurance Cover (4 auto-computed cards from FIRE inputs)
/// Step 2: Existing Insurance Covers -> Live Net Gap / Surplus comparison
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
  late final TextEditingController _termEndController;

  @override
  void initState() {
    super.initState();
    _termEndController = TextEditingController(
      text: widget.controller.insuranceInputs.termPolicyEndAgeOrYear.toString(),
    );
  }

  @override
  void dispose() {
    _termEndController.dispose();
    super.dispose();
  }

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
        final inputs = widget.controller.insuranceInputs;
        final results = widget.controller.insuranceResults;

        final syncedEnd = inputs.termPolicyEndAgeOrYear.toString();
        if (_termEndController.text != syncedEnd &&
            !FocusScope.of(context).hasFocus) {
          _termEndController.text = syncedEnd;
        }

        return Scaffold(
          backgroundColor: LandingTokens.canvas,
          body: SafeArea(
            child: SelectionArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double width = constraints.maxWidth;
                  final bool isMobile = width < 600;
                  final bool isDesktop = width >= 1024;
                  final double hPad = isMobile ? 14 : 24;

                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 18),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildTopSummaryHeader(
                              context,
                              inputs: inputs,
                              results: results,
                              isMobile: isMobile,
                            ),
                            const SizedBox(height: 18),
                            if (isDesktop)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: _buildStep1RequiredSection(
                                      inputs: inputs,
                                      results: results,
                                      isMobile: false,
                                      isTablet: false,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    flex: 6,
                                    child: _buildStep2ExistingAndGapSection(
                                      inputs: inputs,
                                      results: results,
                                      isMobile: false,
                                    ),
                                  ),
                                ],
                              )
                            else
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildStep1RequiredSection(
                                    inputs: inputs,
                                    results: results,
                                    isMobile: isMobile,
                                    isTablet: !isMobile,
                                  ),
                                  const SizedBox(height: 18),
                                  _buildStep2ExistingAndGapSection(
                                    inputs: inputs,
                                    results: results,
                                    isMobile: isMobile,
                                  ),
                                ],
                              ),
                            const SizedBox(height: 16),
                            _buildEstimateFooterNote(),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  // ===========================================================================
  // COMPACT TOP HEADER BAR (LIVE FIRE CONTEXT + TARGET TOGGLE)
  // ===========================================================================

  Widget _buildTopSummaryHeader(
    BuildContext context, {
    required InsuranceInputs inputs,
    required InsuranceResults results,
    required bool isMobile,
  }) {
    final bool covered = results.isFullyCovered;
    final Color statusFg =
        covered ? LandingTokens.emeraldReadiness : const Color(0xFFB91C1C);
    final Color statusBg =
        covered ? LandingTokens.emeraldSoft : const Color(0xFFFEF2F2);
    final Color statusBorder =
        covered ? LandingTokens.emeraldBorder : const Color(0xFFFECACA);

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: LandingTokens.surfaceSubtle,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: LandingTokens.border),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'INSURANCE PLANNER',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Step 1: What You Need  →  Step 2: Net Gap / Surplus',
                    style: TextStyle(
                      fontSize: isMobile ? 15.5 : 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: statusBorder),
                    ),
                    child: Text(
                      covered
                          ? 'ALL 5 LAYERS COVERED'
                          : '${results.shortfallCount} SHORTFALL${results.shortfallCount == 1 ? '' : 'S'}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: statusFg,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    key: const ValueKey('open_one_pager_roadmap_button'),
                    onPressed: () => _openOnePagerRoadmap(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: LandingTokens.tealPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.description_outlined, size: 15),
                    label: const Text(
                      'One-Pager Roadmap',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: AppTheme.borderLight, height: 1),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _headerContextChip(
                'Horizon',
                '${results.horizonYears} Yrs',
              ),
              _headerContextChip(
                'Current Corpus',
                CurrencyFormatter.formatCompactINR(
                  results.currentInvestableCorpus,
                ),
              ),
              _headerContextChip(
                inputs.use30xTarget ? 'Target (30x)' : 'Target (25x)',
                CurrencyFormatter.formatCompactINR(results.targetFireCorpus),
              ),
              _headerContextChip(
                'Future Spend',
                '${CurrencyFormatter.formatINR(results.futureMonthlyExpenses)}/mo',
              ),
              _headerContextChip(
                'Loans',
                CurrencyFormatter.formatCompactINR(
                  results.outstandingLoanPrincipal,
                ),
              ),
              // 25x / 30x Target Switcher
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _targetTogglePill(
                      label: '30x Target',
                      selected: inputs.use30xTarget,
                      onTap: () => widget.controller
                          .updateInsuranceField(use30xTarget: true),
                    ),
                    _targetTogglePill(
                      label: '25x Target',
                      selected: !inputs.use30xTarget,
                      onTap: () => widget.controller
                          .updateInsuranceField(use30xTarget: false),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerContextChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: LandingTokens.tabularMetric(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _targetTogglePill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(3),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? LandingTokens.navyPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppTheme.textMuted,
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // STEP 1: REQUIRED INSURANCE COVER (4 AUTO-COMPUTED CARDS)
  // ===========================================================================

  Widget _buildStep1RequiredSection({
    required InsuranceInputs inputs,
    required InsuranceResults results,
    required bool isMobile,
    required bool isTablet,
  }) {
    final cards = [
      _buildRequiredCard(
        key: const ValueKey('step1_term_life_card'),
        indexLabel: '1. TERM LIFE COVER NEEDED',
        amountText: results.requiredTermLifeCover <= 0
            ? '₹0 (Self-Insured)'
            : CurrencyFormatter.formatCompactINR(results.requiredTermLifeCover),
        exactRupees: CurrencyFormatter.formatINR(results.requiredTermLifeCover),
        accent: AppTheme.primaryNavy,
        icon: Icons.verified_user_outlined,
        breakdownLines: [
          'Corpus Gap: ${CurrencyFormatter.formatCompactINR((results.targetFireCorpus - results.currentInvestableCorpus).clamp(0.0, double.infinity))}  +  Loans: ${CurrencyFormatter.formatCompactINR(results.outstandingLoanPrincipal)}  +  Ring-Fenced Goals: ${CurrencyFormatter.formatCompactINR(results.ringFencedLifeGoals)}',
        ],
        footnote: results.termStepDownNote,
      ),
      _buildRequiredCard(
        key: const ValueKey('step1_health_card'),
        indexLabel: '2. HEALTH INSURANCE NEEDED (BASE + SUPER TOP-UP)',
        amountText:
            CurrencyFormatter.formatCompactINR(results.requiredHealthTotalCover),
        exactRupees:
            'Base ${CurrencyFormatter.formatINR(results.requiredHealthBaseCover)} + Super Top-Up ${CurrencyFormatter.formatINR(results.requiredHealthSuperTopUpCover)}',
        accent: LandingTokens.tealPrimary,
        icon: Icons.local_hospital_outlined,
        breakdownLines: const [
          'Base Family Floater: ₹15,00,000 (independent retail policy outside employer cover)',
          'Aggregate Super Top-Up: ₹35,00,000 (deductible matched to ₹15L base to protect equity MF corpus)',
        ],
      ),
      _buildRequiredCard(
        key: const ValueKey('step1_disability_ci_card'),
        indexLabel: '3. DISABILITY & CRITICAL ILLNESS SHIELD NEEDED',
        amountText: CurrencyFormatter.formatCompactINR(
          results.requiredDisabilityCiCover,
        ),
        exactRupees:
            CurrencyFormatter.formatINR(results.requiredDisabilityCiCover),
        accent: const Color(0xFFB45309),
        icon: Icons.shield_outlined,
        breakdownLines: [
          '36 months × (${CurrencyFormatter.formatINR(results.futureMonthlyExpenses)} Spend + ${CurrencyFormatter.formatINR(results.activeMonthlyEmi)} EMI + ${CurrencyFormatter.formatINR(results.monthlySipAndEpf)} SIP/EPF)',
        ],
        footnote:
            'Protects 3 years of living costs, EMIs, and MF/EPF compounding before FIRE.',
      ),
      _buildRequiredCard(
        key: const ValueKey('step1_emi_medical_reserve_card'),
        indexLabel: '4. POST-FIRE EMI & MEDICAL LIQUIDITY RESERVE NEEDED',
        amountText: CurrencyFormatter.formatCompactINR(
          results.requiredEmiMedicalReserve,
        ),
        exactRupees:
            CurrencyFormatter.formatINR(results.requiredEmiMedicalReserve),
        accent: LandingTokens.emeraldReadiness,
        icon: Icons.account_balance_wallet_outlined,
        breakdownLines: [
          'Post-FIRE EMI PV: ${CurrencyFormatter.formatCompactINR(results.postFireOverlappingEmiPv)}  +  30-mo Expenses: ${CurrencyFormatter.formatCompactINR(results.futureMonthlyExpenses * 30)}',
        ],
        footnote:
            'Held in low-volatility debt / arbitrage bucket for overlapping EMIs & medical deductibles.',
      ),
    ];

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: LandingTokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _stepPill('STEP 1', LandingTokens.navyPrimary),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Required Insurance Cover (Auto-Computed)',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (isTablet)
            Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: cards[0]),
                    const SizedBox(width: 12),
                    Expanded(child: cards[1]),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: cards[2]),
                    const SizedBox(width: 12),
                    Expanded(child: cards[3]),
                  ],
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  cards[i],
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildRequiredCard({
    Key? key,
    required String indexLabel,
    required String amountText,
    required String exactRupees,
    required Color accent,
    required IconData icon,
    required List<String> breakdownLines,
    String? footnote,
  }) {
    return Container(
      key: key,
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
          Row(
            children: [
              Icon(icon, size: 16, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  indexLabel,
                  style: LandingTokens.eyebrow(
                    color: LandingTokens.slateMuted,
                  ).copyWith(fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amountText,
              style: LandingTokens.tabularMetric(
                fontSize: 24,
                color: accent,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              exactRupees,
              style: LandingTokens.tabularMetric(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: LandingTokens.slateSecondary,
                letterSpacing: 0,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Divider(color: LandingTokens.border, height: 1),
          const SizedBox(height: 8),
          for (final line in breakdownLines)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                line,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppTheme.textDark,
                  height: 1.35,
                ),
              ),
            ),
          if (footnote != null) ...[
            const SizedBox(height: 4),
            Text(
              footnote,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: accent,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===========================================================================
  // STEP 2: ENTER EXISTING COVERS + LIVE NET GAP / SURPLUS COMPARISON
  // ===========================================================================

  Widget _buildStep2ExistingAndGapSection({
    required InsuranceInputs inputs,
    required InsuranceResults results,
    required bool isMobile,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 2A. Existing Cover Inputs Card
        Container(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          decoration: BoxDecoration(
            color: LandingTokens.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: LandingTokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _stepPill('STEP 2', LandingTokens.tealPrimary),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Enter Existing Insurance Covers',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Term Life Cover + Policy End Year/Age
              _buildTwoFieldRow(
                isMobile: isMobile,
                left: CurrencyInputField(
                  label: 'Existing Personal Term Life Cover (₹)',
                  guidance: 'Pure personal term sum assured (excluding employer cover)',
                  initialValue: inputs.existingTermLifeCover,
                  type: InputType.currency,
                  step: 2500000,
                  min: 0,
                  max: 250000000,
                  onChanged: (v) => widget.controller
                      .updateInsuranceField(existingTermLifeCover: v),
                ),
                right: _buildTermEndField(inputs),
              ),
              const SizedBox(height: 12),

              // Health Base + Super Top-Up
              _buildTwoFieldRow(
                isMobile: isMobile,
                left: CurrencyInputField(
                  label: 'Existing Personal Health Base Cover (₹)',
                  guidance: 'Standalone retail family floater outside employer plan',
                  initialValue: inputs.existingHealthBaseCover,
                  type: InputType.currency,
                  step: 500000,
                  min: 0,
                  max: 20000000,
                  onChanged: (v) => widget.controller
                      .updateInsuranceField(existingHealthBaseCover: v),
                ),
                right: CurrencyInputField(
                  label: 'Existing Health Super Top-Up (₹)',
                  guidance: 'Aggregate super top-up sum insured above base cover',
                  initialValue: inputs.existingSuperTopUpCover,
                  type: InputType.currency,
                  step: 500000,
                  min: 0,
                  max: 50000000,
                  onChanged: (v) => widget.controller
                      .updateInsuranceField(existingSuperTopUpCover: v),
                ),
              ),
              const SizedBox(height: 8),
              _buildSwitchRow(
                key: const ValueKey('employer_health_cover_switch'),
                title: 'Employer group health cover is also active',
                subtitle:
                    'Informational only — retail base + super top-up still tracked independently.',
                value: inputs.hasEmployerHealthCover,
                onChanged: (v) => widget.controller
                    .updateInsuranceField(hasEmployerHealthCover: v),
              ),
              const SizedBox(height: 12),

              // Personal Accident + Critical Illness
              _buildTwoFieldRow(
                isMobile: isMobile,
                left: CurrencyInputField(
                  label: 'Existing Personal Accident / Disability (₹)',
                  guidance: 'Standalone accident disability lump-sum cover',
                  initialValue: inputs.existingPersonalAccidentCover,
                  type: InputType.currency,
                  step: 500000,
                  min: 0,
                  max: 100000000,
                  onChanged: (v) => widget.controller
                      .updateInsuranceField(existingPersonalAccidentCover: v),
                ),
                right: CurrencyInputField(
                  label: 'Existing Critical Illness Cover (₹)',
                  guidance: 'Standalone diagnosis lump-sum critical illness cover',
                  initialValue: inputs.existingCriticalIllnessCover,
                  type: InputType.currency,
                  step: 500000,
                  min: 0,
                  max: 50000000,
                  onChanged: (v) => widget.controller
                      .updateInsuranceField(existingCriticalIllnessCover: v),
                ),
              ),
              const SizedBox(height: 12),

              // Liquid / Debt Medical Buffer + Link Toggle
              CurrencyInputField(
                label: 'Existing Liquid / Debt Medical Buffer (₹)',
                guidance: inputs.linkDebtBucketToMedicalBuffer
                    ? 'Added on top of linked 7% debt/arbitrage bucket (Total: ${CurrencyFormatter.formatCompactINR(results.effectiveLiquidMedicalBuffer)})'
                    : 'Manual liquid / debt reserve set aside for post-FIRE EMIs & medical buffer',
                initialValue: inputs.existingLiquidMedicalBuffer,
                type: InputType.currency,
                step: 200000,
                min: 0,
                max: 100000000,
                onChanged: (v) => widget.controller
                    .updateInsuranceField(existingLiquidMedicalBuffer: v),
              ),
              const SizedBox(height: 8),
              _buildSwitchRow(
                key: const ValueKey('link_debt_bucket_switch'),
                title: 'Link existing 7% debt / arbitrage bucket',
                subtitle:
                    'Automatically counts your debt/arbitrage bucket toward the Post-FIRE EMI & Medical Reserve.',
                value: inputs.linkDebtBucketToMedicalBuffer,
                onChanged: (v) => widget.controller
                    .updateInsuranceField(linkDebtBucketToMedicalBuffer: v),
              ),
              const SizedBox(height: 12),
              const Divider(color: LandingTokens.border, height: 1),
              const SizedBox(height: 12),

              // Annual Retail Premiums + Add to FIRE Expense Baseline Toggle
              CurrencyInputField(
                label: 'Annual Retail Insurance Premiums (₹/yr)',
                guidance:
                    'Monthly equivalent: ${CurrencyFormatter.formatINR(inputs.monthlyRetailPremiumEquivalent)}/mo',
                initialValue: inputs.annualRetailInsurancePremium,
                type: InputType.currency,
                step: 6000,
                min: 0,
                max: 2000000,
                onChanged: (v) => widget.controller
                    .updateInsuranceField(annualRetailInsurancePremium: v),
              ),
              const SizedBox(height: 8),
              _buildSwitchRow(
                key: const ValueKey('include_premiums_in_fire_switch'),
                title: 'Add annual retail premiums to FIRE monthly expenses',
                subtitle: inputs.includePremiumsInFireExpenses
                    ? 'Active: +${CurrencyFormatter.formatINR(inputs.monthlyRetailPremiumEquivalent)}/mo included in live FIRE baseline.'
                    : 'Optional: fold retail term & health renewals directly into your FIRE monthly spend.',
                value: inputs.includePremiumsInFireExpenses,
                onChanged: (v) => widget.controller
                    .updateInsuranceField(includePremiumsInFireExpenses: v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2B. Live Net Gap / Surplus Comparison Output
        Container(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          decoration: BoxDecoration(
            color: LandingTokens.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: LandingTokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'LIVE NET GAP / SURPLUS',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: LandingTokens.tealPrimary,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Required Cover vs. Existing Cover',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryNavy,
                ),
              ),
              const SizedBox(height: 14),
              if (isMobile)
                // Strict responsive guardrail: Stacked cards on < 600dp (never DataTable)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = 0; i < results.gapRows.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      _buildMobileGapCard(results.gapRows[i]),
                    ],
                  ],
                )
              else
                // Tablet & Desktop (>= 600dp): Clean DataTable
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    key: const ValueKey('insurance_gap_datatable'),
                    headingRowColor:
                        WidgetStateProperty.all(LandingTokens.canvas),
                    columnSpacing: 18,
                    dataRowMinHeight: 54,
                    dataRowMaxHeight: 68,
                    columns: const [
                      DataColumn(
                        label: Text(
                          'Cover Layer',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      DataColumn(
                        numeric: true,
                        label: Text(
                          'Required',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      DataColumn(
                        numeric: true,
                        label: Text(
                          'Existing',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Net Shortfall / Surplus',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                    rows: results.gapRows.map((row) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  row.label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                    color: AppTheme.primaryNavy,
                                  ),
                                ),
                                Text(
                                  row.subtitle,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                CurrencyFormatter.formatCompactINR(
                                  row.requiredCover,
                                ),
                                style: LandingTokens.tabularMetric(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryNavy,
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                CurrencyFormatter.formatCompactINR(
                                  row.existingCover,
                                ),
                                style: LandingTokens.tabularMetric(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textDark,
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                          ),
                          DataCell(_buildGapStatusBadge(row)),
                        ],
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTermEndField(InsuranceInputs inputs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Term Policy End Age / Year',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryNavy,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          key: const ValueKey('term_policy_end_field'),
          controller: _termEndController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: LandingTokens.tabularMetric(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryNavy,
            letterSpacing: 0,
          ),
          decoration: InputDecoration(
            hintText: 'e.g. 60 or 2036',
            isDense: true,
            filled: true,
            fillColor: LandingTokens.canvas,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: LandingTokens.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: LandingTokens.border),
            ),
          ),
          onChanged: (raw) {
            final parsed = int.tryParse(raw.trim());
            if (parsed != null && parsed > 0) {
              widget.controller
                  .updateInsuranceField(termPolicyEndAgeOrYear: parsed);
            }
          },
        ),
      ],
    );
  }

  Widget _buildTwoFieldRow({
    required bool isMobile,
    required Widget left,
    required Widget right,
  }) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          left,
          const SizedBox(height: 12),
          right,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 14),
        Expanded(child: right),
      ],
    );
  }

  Widget _buildSwitchRow({
    Key? key,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: SwitchListTile(
          key: key,
          dense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          activeThumbColor: LandingTokens.tealPrimary,
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryNavy,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textMuted,
              height: 1.3,
            ),
          ),
          value: value,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildMobileGapCard(InsuranceGapRow row) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: row.hasShortfall
              ? const Color(0xFFFECACA)
              : LandingTokens.emeraldBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.label,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      row.subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildGapStatusBadge(row),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'REQUIRED',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        CurrencyFormatter.formatCompactINR(row.requiredCover),
                        style: LandingTokens.tabularMetric(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryNavy,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'EXISTING',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        CurrencyFormatter.formatCompactINR(row.existingCover),
                        style: LandingTokens.tabularMetric(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGapStatusBadge(InsuranceGapRow row) {
    final bool shortfall = row.hasShortfall;
    final Color fg =
        shortfall ? const Color(0xFFB91C1C) : LandingTokens.emeraldReadiness;
    final Color bg =
        shortfall ? const Color(0xFFFEF2F2) : LandingTokens.emeraldSoft;
    final Color border =
        shortfall ? const Color(0xFFFECACA) : LandingTokens.emeraldBorder;

    final String text = shortfall
        ? 'Shortfall ${CurrencyFormatter.formatCompactINR(row.shortfallAmount)}'
        : (row.surplusAmount > 0
            ? 'Surplus +${CurrencyFormatter.formatCompactINR(row.surplusAmount)}'
            : 'Covered');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          style: LandingTokens.tabularMetric(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: fg,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }

  Widget _stepPill(String label, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _buildEstimateFooterNote() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        InsuranceService.planningEstimateNote,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 11.5,
          color: AppTheme.textMuted,
          height: 1.4,
        ),
      ),
    );
  }
}
