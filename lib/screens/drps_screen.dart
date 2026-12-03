import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/fire_calculator_controller.dart';
import '../models/drps_models.dart';
import '../theme/app_theme.dart';
import '../widgets/currency_input_field.dart';
import '../widgets/drps_pillar_chart.dart';

class DrpsScreen extends StatefulWidget {
  final FireCalculatorController controller;
  final VoidCallback? onNavigateToCalculator;

  const DrpsScreen({
    super.key,
    required this.controller,
    this.onNavigateToCalculator,
  });

  @override
  State<DrpsScreen> createState() => _DrpsScreenState();
}

class _DrpsScreenState extends State<DrpsScreen> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final results = widget.controller.drpsResults;
        final inputs = widget.controller.drpsInputs;

        return Scaffold(
          backgroundColor: AppTheme.bgLight,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeaderBanner(results),
                      const SizedBox(height: 20),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final bool isDesktop = constraints.maxWidth >= 1024;
                          if (isDesktop) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Left Pane (40%): Gauge, Tier Badge, Top 3 Action Items
                                SizedBox(
                                  width: (constraints.maxWidth - 20) * 0.40,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _buildGaugeCard(results),
                                      const SizedBox(height: 18),
                                      DrpsPillarChart(results: results),
                                      const SizedBox(height: 18),
                                      _buildActionItemsCard(results),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 20),
                                // Right Pane (60%): 6 Interactive Pillar Cards
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _buildPillar1Card(results, inputs),
                                      const SizedBox(height: 16),
                                      _buildPillar2Card(results, inputs),
                                      const SizedBox(height: 16),
                                      _buildPillar3Card(results, inputs),
                                      const SizedBox(height: 16),
                                      _buildPillar4Card(results, inputs),
                                      const SizedBox(height: 16),
                                      _buildPillar5Card(results, inputs),
                                      const SizedBox(height: 16),
                                      _buildPillar6Card(results, inputs),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          } else {
                            // Mobile / Tablet (< 1024dp): Vertical Stack
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildGaugeCard(results),
                                const SizedBox(height: 18),
                                DrpsPillarChart(results: results),
                                const SizedBox(height: 18),
                                _buildActionItemsCard(results),
                                const SizedBox(height: 18),
                                _buildPillar1Card(results, inputs),
                                const SizedBox(height: 16),
                                _buildPillar2Card(results, inputs),
                                const SizedBox(height: 16),
                                _buildPillar3Card(results, inputs),
                                const SizedBox(height: 16),
                                _buildPillar4Card(results, inputs),
                                const SizedBox(height: 16),
                                _buildPillar5Card(results, inputs),
                                const SizedBox(height: 16),
                                _buildPillar6Card(results, inputs),
                              ],
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 30),
                    ],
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
  // 1. TOP HEADER BANNER
  // =========================================================================

  Widget _buildHeaderBanner(DrpsResults results) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryNavy,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.4)),
            ),
            child: const Icon(
              Icons.speed_rounded,
              color: AppTheme.primaryGreen,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'DESI RETIREMENT READINESS INDEX',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppTheme.primaryGreen),
                      ),
                      child: const Text(
                        '100-POINT CHECK',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryGreen,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Measuring Indian household retirement strength across corpus depth, cash runway, medical shield, debt freedom, longevity & legacy.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1E293B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                          side: const BorderSide(color: Color(0xFF334155)),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.download_rounded, size: 14),
                      label: const Text('Export CSV',
                          style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        final csv = widget.controller.exportScenarioCsv();
                        _showDataDialog(
                          title: 'Exported FIRE & Desi Retirement CSV',
                          content: csv,
                          isJson: false,
                        );
                      },
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1E293B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                          side: const BorderSide(color: Color(0xFF334155)),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.code_rounded, size: 14),
                      label: const Text('Export JSON',
                          style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        final json = widget.controller.exportScenarioJson();
                        _showDataDialog(
                          title: 'Exported Scenario JSON',
                          content: json,
                          isJson: true,
                        );
                      },
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.upload_file_rounded, size: 14),
                      label: const Text('Import Scenario',
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold)),
                      onPressed: () => _showImportDialog(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDataDialog({
    required String title,
    required String content,
    required bool isJson,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        content: SizedBox(
          width: 550,
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                content,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: Color(0xFFE2E8F0),
                  height: 1.4,
                ),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryNavy),
            icon: const Icon(Icons.copy_rounded, size: 14),
            label: const Text('Copy to Clipboard'),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: content));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      '${isJson ? 'JSON' : 'CSV'} copied to clipboard!'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showImportDialog() {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import FIRE & Desi Retirement Scenario',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        content: SizedBox(
          width: 550,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Paste previously exported scenario JSON below:',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: textController,
                maxLines: 8,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                decoration: InputDecoration(
                  hintText: '{\n  "version": "1.0",\n  "fireInputs": { ... }\n}',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppTheme.borderLight),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryGreen),
            icon: const Icon(Icons.check_rounded, size: 16),
            label: const Text('Apply Scenario'),
            onPressed: () {
              final text = textController.text.trim();
              if (text.isEmpty) return;
              final success = widget.controller.importScenarioJson(text);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success
                      ? 'Scenario imported successfully!'
                      : 'Failed to import: invalid JSON format.'),
                  backgroundColor: success
                      ? const Color(0xFF047857)
                      : const Color(0xFFDC2626),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 2. CIRCULAR GAUGE CARD & READINESS TIER
  // =========================================================================

  Widget _buildGaugeCard(DrpsResults results) {
    final tier = results.tier;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Readiness Index',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryNavy,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: tier.bgColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: tier.color.withOpacity(0.3)),
                ),
                child: Text(
                  '${results.totalScore.toStringAsFixed(0)} / 100',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: tier.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Circular Canvas Gauge
          Center(
            child: SizedBox(
              width: 180,
              height: 180,
              child: CustomPaint(
                painter: DrpsGaugePainter(
                  score: results.totalScore,
                  color: tier.color,
                  backgroundColor: const Color(0xFFF1F5F9),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        results.totalScore.toStringAsFixed(0),
                        style: TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          color: tier.color,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'OUT OF 100',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textMuted,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Tier Badge Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: tier.bgColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: tier.color.withOpacity(0.35)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      tier == DrpsTier.fortress
                          ? Icons.shield_rounded
                          : tier == DrpsTier.substantiallyPrepared
                              ? Icons.verified_user_rounded
                              : tier == DrpsTier.partiallyShielded
                                  ? Icons.warning_amber_rounded
                                  : Icons.error_outline_rounded,
                      size: 18,
                      color: tier.color,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      tier.title.toUpperCase(),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: tier.color,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  tier.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: tier.color.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 3. TOP 3 ACTION ITEMS TO REACH 90+
  // =========================================================================

  Widget _buildActionItemsCard(DrpsResults results) {
    final actions = results.topRecommendations;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lightbulb_rounded,
                color: Color(0xFFD97706),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Priority Steps to Reach 90+',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
              if (results.totalScore >= 90)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFF047857)),
                  ),
                  child: const Text(
                    'ALL-WEATHER READY',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF047857),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Focused adjustments to close weak spots and strengthen long-term household independence:',
            style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 14),
          if (actions.isEmpty || results.totalScore >= 98) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.stars_rounded, color: Color(0xFF047857), size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Well built! All 6 readiness dimensions are solidly covered across corpus depth, market buffers, medical protection, longevity, and legacy planning.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF065F46),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            for (int i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _buildSingleActionItem(actions[i]),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSingleActionItem(DrpsActionItem item) {
    Color badgeColor;
    Color badgeBg;
    if (item.priority == 1) {
      badgeColor = const Color(0xFFDC2626);
      badgeBg = const Color(0xFFFEF2F2);
    } else if (item.priority == 2) {
      badgeColor = const Color(0xFFD97706);
      badgeBg = const Color(0xFFFFFBEB);
    } else {
      badgeColor = const Color(0xFF2563EB);
      badgeBg = const Color(0xFFEFF6FF);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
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
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: badgeColor.withOpacity(0.3)),
                ),
                child: Text(
                  item.priorityLabel,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: badgeColor,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Text(
                  '+${item.scoreBoost} PTS',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF047857),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryNavy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.description,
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

  // =========================================================================
  // 4. PILLAR 1: NET UNENCUMBERED CORPUS & SWR (30 PTS)
  // =========================================================================

  Widget _buildPillar1Card(DrpsResults results, DrpsInputs inputs) {
    final double netCorpus = results.netUnencumberedCorpus;
    final double multiple = results.netCorpusMultiple;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.account_balance_rounded,
                  color: AppTheme.primaryGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dimension 1: Free Corpus & Withdrawal Margin',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    Text(
                      'Projected investable wealth after setting aside family milestones & post-exit loan balance',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              _buildPillarScoreBadge(results.pillar1Score, results.pillar1Max),
            ],
          ),
          const SizedBox(height: 14),
          // Formula breakdown metrics
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Free Retirement Corpus:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    Text(
                      '₹${(netCorpus / 10000000.0).toStringAsFixed(2)} Cr',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Total Corpus (₹${(results.totalProjectedCorpus / 10000000.0).toStringAsFixed(2)} Cr) - Goals (₹${(results.ringFencedGoalsAmount / 100000.0).toStringAsFixed(1)}L) - Post-FIRE EMI PV (₹${(results.postFireEmiPv / 100000.0).toStringAsFixed(1)}L)',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
                const Divider(height: 16),
                Row(
                  children: [
                    _buildMultiplePill('Current Multiple', '${multiple.toStringAsFixed(1)}x',
                        multiple >= 30 ? const Color(0xFF047857) : (multiple >= 25 ? const Color(0xFF0F766E) : const Color(0xFFD97706))),
                    const SizedBox(width: 8),
                    _buildMultiplePill('30x Target (+30 pts)', multiple >= 30 ? 'Achieved' : 'Needed',
                        multiple >= 30 ? const Color(0xFF047857) : AppTheme.textMuted),
                    const SizedBox(width: 8),
                    _buildMultiplePill('25x Target (+22 pts)', multiple >= 25 ? 'Achieved' : 'Needed',
                        multiple >= 25 ? const Color(0xFF0F766E) : AppTheme.textMuted),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Editable Earmarked Family/Goal Reserve Input
          CurrencyInputField(
            label: 'Earmarked Family & Goal Reserve (₹)',
            guidance:
                'Funds set aside for education, weddings, or family commitments (defaults from Milestones)',
            initialValue: results.ringFencedGoalsAmount,
            type: InputType.currency,
            step: 500000,
            min: 0,
            max: 50000000,
            onChanged: (val) {
              widget.controller.updateDrpsField(manualRingFencedGoals: val);
            },
          ),
          if (inputs.manualRingFencedGoals != null) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.refresh_rounded, size: 14),
                label: const Text(
                  'Reset to Milestones Default',
                  style: TextStyle(fontSize: 11),
                ),
                onPressed: () {
                  widget.controller
                      .updateDrpsField(manualRingFencedGoals: null);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =========================================================================
  // 5. PILLAR 2: SEQUENCE-OF-RETURNS & BUCKET LIQUIDITY (20 PTS)
  // =========================================================================

  Widget _buildPillar2Card(DrpsResults results, DrpsInputs inputs) {
    final double yrs = results.yearsCovered;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  color: Color(0xFF2563EB),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dimension 2: Cashflow Runway & Market Cushion',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    Text(
                      'Low-volatility cash & debt reserve to avoid selling equity during market dips',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              _buildPillarScoreBadge(results.pillar2Score, results.pillar2Max),
            ],
          ),
          const SizedBox(height: 14),
          // Metric row
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Cash Runway Covered:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    Text(
                      '${yrs.toStringAsFixed(1)} Years of Living Expenses',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: yrs >= 3.0
                            ? const Color(0xFF047857)
                            : (yrs >= 1.5
                                ? const Color(0xFFD97706)
                                : const Color(0xFFDC2626)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Current Debt/Arbitrage: ₹${(results.debtBucketBalance / 100000.0).toStringAsFixed(1)}L',
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textMuted),
                    ),
                    Text(
                      '3-Year Target: ₹${(results.target3YearsAmount / 100000.0).toStringAsFixed(1)}L',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                  ],
                ),
                if (results.debtBucketShortfall > 0) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Text(
                      '⚠️ Shortfall of ₹${(results.debtBucketShortfall / 100000.0).toStringAsFixed(1)}L to reach a full 3.0-year cash cushion (+20 pts).',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Editable Liquid / Debt Cushion Balance
          CurrencyInputField(
            label: 'Liquid / Debt Cushion Balance (₹)',
            guidance:
                'Cash, liquid funds, arbitrage, and fixed deposits held as a living-expense cushion',
            initialValue: results.debtBucketBalance,
            type: InputType.currency,
            step: 200000,
            min: 0,
            max: 30000000,
            onChanged: (val) {
              widget.controller.updateDrpsField(manualDebtBucketBalance: val);
            },
          ),
          if (inputs.manualDebtBucketBalance != null) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.refresh_rounded, size: 14),
                label: const Text(
                  'Reset to Assets Default',
                  style: TextStyle(fontSize: 11),
                ),
                onPressed: () {
                  widget.controller
                      .updateDrpsField(manualDebtBucketBalance: null);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =========================================================================
  // 6. PILLAR 3: THREE-LAYER HEALTHCARE DEFENSE (20 PTS)
  // =========================================================================

  Widget _buildPillar3Card(DrpsResults results, DrpsInputs inputs) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.health_and_safety_rounded,
                  color: Color(0xFFDC2626),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dimension 3: Medical & Family Health Shield',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    Text(
                      'Standalone retail floater, catastrophic top-up & dedicated annual medical reserve',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              _buildPillarScoreBadge(results.pillar3Score, results.pillar3Max),
            ],
          ),
          const SizedBox(height: 14),
          _buildToggleTile(
            title: 'Standalone Retail Family Floater beyond employer cover (+8 pts)',
            subtitle:
                'Started >= 3 years before work exit so 24–36 month waiting periods finish while still employed.',
            value: inputs.hasIndependentHealthCover,
            onChanged: (val) {
              widget.controller.updateDrpsField(hasIndependentHealthCover: val);
            },
          ),
          const SizedBox(height: 8),
          _buildToggleTile(
            title: 'High-Limit Super Top-Up >= ₹25L Sum Insured (+6 pts)',
            subtitle:
                'Annual deductible aligned to your base floater to guard savings against major hospital bills.',
            value: inputs.hasSuperTopUp25L,
            onChanged: (val) {
              widget.controller.updateDrpsField(hasSuperTopUp25L: val);
            },
          ),
          const SizedBox(height: 8),
          _buildToggleTile(
            title: 'Annual Medical Reserve & Premiums factored in budget (+6 pts)',
            subtitle:
                'Ongoing renewal premiums plus ₹1L–₹1.5L/yr out-of-pocket medical reserve built into expenses.',
            value: inputs.hasDedicatedMedicalBuffer,
            onChanged: (val) {
              widget.controller.updateDrpsField(hasDedicatedMedicalBuffer: val);
            },
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 7. PILLAR 4: DEBT & HOUSEHOLD CLAIMS RING-FENCE (10 PTS)
  // =========================================================================

  Widget _buildPillar4Card(DrpsResults results, DrpsInputs inputs) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.money_off_rounded,
                  color: Color(0xFF16A34A),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dimension 4: Debt-Free Exit & Family Goals',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    Text(
                      'Clearing EMIs before retirement and separating dependent family milestones',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              _buildPillarScoreBadge(results.pillar4Score, results.pillar4Max),
            ],
          ),
          const SizedBox(height: 14),
          // Auto-computed Status Card for EMIs
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: results.hasZeroPostFireEmis
                  ? const Color(0xFFECFDF5)
                  : const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: results.hasZeroPostFireEmis
                    ? const Color(0xFFA7F3D0)
                    : const Color(0xFFFECACA),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  results.hasZeroPostFireEmis
                      ? Icons.check_circle_rounded
                      : Icons.error_outline_rounded,
                  color: results.hasZeroPostFireEmis
                      ? const Color(0xFF047857)
                      : const Color(0xFFDC2626),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        results.hasZeroPostFireEmis
                            ? 'Debt-Free Retirement Transition (+5 pts Auto-Awarded)'
                            : 'Active Loan EMIs Past Target Year (0 / 5 pts)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: results.hasZeroPostFireEmis
                              ? const Color(0xFF047857)
                              : const Color(0xFFDC2626),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        results.hasZeroPostFireEmis
                            ? 'All home/vehicle loans amortize before your retirement date (or PV is subtracted).'
                            : '${results.postFireEmiMonths} months of post-retirement EMIs remain (PV ₹${(results.postFireEmiPv / 100000.0).toStringAsFixed(1)}L). Pre-pay before FIRE.',
                        style: TextStyle(
                          fontSize: 11,
                          color: results.hasZeroPostFireEmis
                              ? const Color(0xFF065F46)
                              : const Color(0xFF991B1B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _buildToggleTile(
            title: 'Parents & children milestones separated from retirement pool (+5 pts)',
            subtitle:
                'Essential family goals (higher education, weddings, parent care) funded separately from living corpus.',
            value: inputs.hasRingFencedMilestones,
            onChanged: (val) {
              widget.controller.updateDrpsField(hasRingFencedMilestones: val);
            },
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 8. PILLAR 5: LONGEVITY, INFLATION & SPOUSAL HORIZON (10 PTS)
  // =========================================================================

  Widget _buildPillar5Card(DrpsResults results, DrpsInputs inputs) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.trending_up_rounded,
                  color: Color(0xFFD97706),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dimension 5: Inflation & Multi-Decade Horizon',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    Text(
                      'Stress-testing Indian living cost escalation (>= 6%) and joint spousal life span',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              _buildPillarScoreBadge(results.pillar5Score, results.pillar5Max),
            ],
          ),
          const SizedBox(height: 14),
          // Auto-computed Status Card for Inflation
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: results.hasAdequateInflationRate
                  ? const Color(0xFFECFDF5)
                  : const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: results.hasAdequateInflationRate
                    ? const Color(0xFFA7F3D0)
                    : const Color(0xFFFECACA),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  results.hasAdequateInflationRate
                      ? Icons.check_circle_rounded
                      : Icons.warning_amber_rounded,
                  color: results.hasAdequateInflationRate
                      ? const Color(0xFF047857)
                      : const Color(0xFFDC2626),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        results.hasAdequateInflationRate
                            ? 'Adequate Inflation Assumption (+5 pts Auto-Awarded)'
                            : 'Under-Modeled Inflation Assumption (0 / 5 pts)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: results.hasAdequateInflationRate
                              ? const Color(0xFF047857)
                              : const Color(0xFFDC2626),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        results.hasAdequateInflationRate
                            ? 'Modeled at ${(results.inflationRate * 100).toStringAsFixed(1)}% p.a. (>= 6.0%), capturing Indian metro living cost escalation.'
                            : 'Modeled at ${(results.inflationRate * 100).toStringAsFixed(1)}% p.a. (< 6.0%). Increase inflation in Calculator to >= 6% for realism.',
                        style: TextStyle(
                          fontSize: 11,
                          color: results.hasAdequateInflationRate
                              ? const Color(0xFF065F46)
                              : const Color(0xFF991B1B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _buildToggleTile(
            title: 'Spousal longevity & joint cashflow modeled to age 85+ (+5 pts)',
            subtitle:
                'Cashflow modeled across both spouses to age 85+, factoring late-life health costs and survivor needs.',
            value: inputs.hasSpousalLongevityModeled,
            onChanged: (val) {
              widget.controller.updateDrpsField(hasSpousalLongevityModeled: val);
            },
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 9. PILLAR 6: ESTATE, NOMINATION & PURPOSE HYGIENE (10 PTS)
  // =========================================================================

  Widget _buildPillar6Card(DrpsResults results, DrpsInputs inputs) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.assignment_turned_in_rounded,
                  color: Color(0xFF9333EA),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dimension 6: Legacy Paperwork & Next-Chapter Plan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    Text(
                      'Smooth asset handover for family and a fulfilling post-career routine',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              _buildPillarScoreBadge(results.pillar6Score, results.pillar6Max),
            ],
          ),
          const SizedBox(height: 14),
          _buildToggleTile(
            title: 'All MF/EPF/Bank nominations & Will updated (+5 pts)',
            subtitle:
                '100% legal nominees verified across all folios and accounts, backed by a registered Will.',
            value: inputs.hasUpdatedNominationsAndWill,
            onChanged: (val) {
              widget.controller
                  .updateDrpsField(hasUpdatedNominationsAndWill: val);
            },
          ),
          const SizedBox(height: 8),
          _buildToggleTile(
            title: 'Post-career routine & personal engagement plan ready (+5 pts)',
            subtitle:
                'Advisory work, mentoring, fitness habits, and personal projects sketched out for life after work.',
            value: inputs.hasPostFirePurposePlan,
            onChanged: (val) {
              widget.controller.updateDrpsField(hasPostFirePurposePlan: val);
            },
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // HELPER WIDGETS
  // =========================================================================

  Widget _buildPillarScoreBadge(double score, double max) {
    final bool isFull = score >= max;
    final Color color = isFull
        ? const Color(0xFF047857)
        : (score >= (max * 0.7)
            ? const Color(0xFF0F766E)
            : const Color(0xFFD97706));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        '${score.toStringAsFixed(0)} / ${max.toStringAsFixed(0)} PTS',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Widget _buildMultiplePill(String title, String val, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              val,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: value ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: value ? const Color(0xFFA7F3D0) : AppTheme.borderLight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: CheckboxListTile(
          value: value,
          onChanged: (newVal) => onChanged(newVal ?? false),
          activeColor: const Color(0xFF047857),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: value ? const Color(0xFF065F46) : AppTheme.primaryNavy,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: value ? const Color(0xFF047857) : AppTheme.textMuted,
                height: 1.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// DRPS CIRCULAR GAUGE PAINTER
// ===========================================================================

class DrpsGaugePainter extends CustomPainter {
  final double score;
  final Color color;
  final Color backgroundColor;

  DrpsGaugePainter({
    required this.score,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 12;

    const startAngle = 135.0 * (pi / 180.0);
    const sweepTotalAngle = 270.0 * (pi / 180.0);

    // Background track
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepTotalAngle,
      false,
      bgPaint,
    );

    // Active progress arc
    final double progressFraction = (score / 100.0).clamp(0.0, 1.0);
    final double sweepProgressAngle = sweepTotalAngle * progressFraction;

    if (sweepProgressAngle > 0) {
      final activePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepProgressAngle,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant DrpsGaugePainter oldDelegate) {
    return oldDelegate.score != score ||
        oldDelegate.color != color ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
