import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../controllers/fire_calculator_controller.dart';
import '../services/roadmap_service.dart';
import '../theme/landing_tokens.dart';
import '../utils/currency_formatter.dart';
import '../utils/file_download_helper.dart';

/// Executive One-Pager Personal Retirement & Protection Roadmap screen
/// with real PDF (.pdf) and Excel (.xlsx) downloads.
class RoadmapScreen extends StatefulWidget {
  final FireCalculatorController controller;
  final String? userName;
  final String? userEmail;
  final bool isEmbedded;

  const RoadmapScreen({
    super.key,
    required this.controller,
    this.userName,
    this.userEmail,
    this.isEmbedded = false,
  });

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  bool _isDownloadingPdf = false;
  bool _isDownloadingExcel = false;

  Future<void> _downloadPdf(PersonalRoadmap roadmap) async {
    if (_isDownloadingPdf) return;
    setState(() => _isDownloadingPdf = true);
    try {
      final bytes = await RoadmapService.buildPdfBytes(roadmap);
      final dateTag = DateFormat('yyyyMMdd').format(roadmap.generatedAt);
      final result = await FileDownloadHelper.saveFile(
        bytes: bytes,
        fileName: 'aananya_roadmap_$dateTag.pdf',
        mimeType: 'application/pdf',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF Roadmap ready: $result'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not export PDF: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloadingPdf = false);
    }
  }

  Future<void> _downloadExcel(PersonalRoadmap roadmap) async {
    if (_isDownloadingExcel) return;
    setState(() => _isDownloadingExcel = true);
    try {
      final bytes = RoadmapService.buildExcelBytes(roadmap);
      final dateTag = DateFormat('yyyyMMdd').format(roadmap.generatedAt);
      final result = await FileDownloadHelper.saveFile(
        bytes: bytes,
        fileName: 'aananya_roadmap_$dateTag.xlsx',
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Excel Roadmap ready: $result'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not export Excel: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloadingExcel = false);
    }
  }

  Widget _buildDownloadToolbar(PersonalRoadmap roadmap, {required bool isMobile}) {
    final pdfBtn = FilledButton.icon(
      key: const ValueKey('roadmap_download_pdf_button'),
      onPressed: _isDownloadingPdf ? null : () => _downloadPdf(roadmap),
      style: FilledButton.styleFrom(
        backgroundColor: LandingTokens.tealPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: _isDownloadingPdf
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.picture_as_pdf_rounded, size: 16),
      label: const Text(
        'Download PDF',
        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );

    final excelBtn = FilledButton.icon(
      key: const ValueKey('roadmap_download_excel_button'),
      onPressed: _isDownloadingExcel ? null : () => _downloadExcel(roadmap),
      style: FilledButton.styleFrom(
        backgroundColor: LandingTokens.navyPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: _isDownloadingExcel
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.table_chart_rounded, size: 16),
      label: const Text(
        'Download Excel',
        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );

    final copyBtn = OutlinedButton.icon(
      onPressed: () {
        final md = RoadmapService.toMarkdown(roadmap);
        Clipboard.setData(ClipboardData(text: md));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('One-Pager Roadmap (Markdown) copied to clipboard!'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: LandingTokens.navyPrimary,
        side: const BorderSide(color: LandingTokens.borderStrong),
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: const Icon(Icons.copy_rounded, size: 15),
      label: const Text(
        'Copy Text',
        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
    );

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        pdfBtn,
        excelBtn,
        copyBtn,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final roadmap = RoadmapService.generate(
          controller: widget.controller,
          userName: widget.userName,
          userEmail: widget.userEmail,
        );

        return Scaffold(
          backgroundColor: LandingTokens.canvas,
          appBar: widget.isEmbedded
              ? null
              : AppBar(
                  backgroundColor: LandingTokens.surface,
                  elevation: 0,
                  scrolledUnderElevation: 1,
                  surfaceTintColor: Colors.transparent,
                  title: Text(
                    'Personal One-Pager Roadmap',
                    style: LandingTokens.titleMedium(
                      color: LandingTokens.navyPrimary,
                      fontWeight: FontWeight.w800,
                    ).copyWith(fontSize: 16),
                  ),
                ),
          body: SafeArea(
            child: SelectionArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bool isMobile = constraints.maxWidth < 680;
                  final double hPad = isMobile ? 16 : 32;

                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1020),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Top Download / Export Action Strip
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: LandingTokens.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: LandingTokens.border),
                              ),
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 14,
                                runSpacing: 12,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'EXPORT YOUR PERSONAL ONE-PAGER',
                                        style: LandingTokens.eyebrow(
                                          color: LandingTokens.tealPrimary,
                                        ).copyWith(fontSize: 10.5),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Download as a print-ready PDF or 4-sheet Excel workbook',
                                        style: LandingTokens.bodyMedium(
                                          color: LandingTokens.slateSecondary,
                                        ).copyWith(fontSize: 13),
                                      ),
                                    ],
                                  ),
                                  _buildDownloadToolbar(
                                    roadmap,
                                    isMobile: isMobile,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Main Executive One-Pager Document Card
                            Container(
                              padding: EdgeInsets.all(isMobile ? 20 : 32),
                              decoration: BoxDecoration(
                                color: LandingTokens.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: LandingTokens.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildDocumentHeader(roadmap, isMobile),
                                  const SizedBox(height: 22),
                                  _buildKpiStrip(roadmap, isMobile),
                                  const SizedBox(height: 24),
                                  const Divider(
                                    color: LandingTokens.border,
                                    height: 1,
                                  ),
                                  const SizedBox(height: 22),
                                  _buildDesiAuditAndCashflow(roadmap, isMobile),
                                  const SizedBox(height: 24),
                                  const Divider(
                                    color: LandingTokens.border,
                                    height: 1,
                                  ),
                                  const SizedBox(height: 22),
                                  _buildLifeGoalsAndSipImpactSection(
                                    roadmap,
                                    isMobile,
                                  ),
                                  const SizedBox(height: 24),
                                  const Divider(
                                    color: LandingTokens.border,
                                    height: 1,
                                  ),
                                  const SizedBox(height: 22),
                                  _buildPhasedRoadmap(roadmap, isMobile),
                                  const SizedBox(height: 24),
                                  const Divider(
                                    color: LandingTokens.border,
                                    height: 1,
                                  ),
                                  const SizedBox(height: 22),
                                  _buildInsuranceSection(roadmap, isMobile),
                                  const SizedBox(height: 22),
                                  _buildDocumentFooter(),
                                ],
                              ),
                            ),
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

  Widget _buildDocumentHeader(PersonalRoadmap r, bool isMobile) {
    final dateStr = DateFormat('dd MMM yyyy').format(r.generatedAt);

    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: LandingTokens.emeraldSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LandingTokens.emeraldBorder),
      ),
      child: Column(
        crossAxisAlignment:
            isMobile ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Text(
            'DESI RETIREMENT SCORE',
            style: LandingTokens.eyebrow(
              color: LandingTokens.emeraldReadiness,
            ).copyWith(fontSize: 9.5),
          ),
          const SizedBox(height: 2),
          Text(
            '${r.desiScore} / 100 · ${r.desiTierTitle}',
            style: LandingTokens.tabularMetric(
              fontSize: 14,
              color: LandingTokens.emeraldReadiness,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'AANANYA.IN · PERSONAL ONE-PAGER ROADMAP',
          style: LandingTokens.eyebrow(color: LandingTokens.tealPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          '${r.userName} — ${r.targetYears.toStringAsFixed(0)}-Year Independence & Protection Plan',
          style: LandingTokens.headlineMedium(
            isMobile ? 400 : 1024,
            color: LandingTokens.navyPrimary,
          ).copyWith(fontSize: isMobile ? 20 : 24),
        ),
        const SizedBox(height: 4),
        Text(
          'Generated on $dateStr · Inflation ${CurrencyFormatter.formatPercentage(r.inflationRate, decimals: 1)} · Monthly Spend ${CurrencyFormatter.formatINR(r.currentMonthlyExpenses)} → ${CurrencyFormatter.formatINR(r.futureMonthlyExpenses)}/mo',
          style: LandingTokens.bodyMedium(
            color: LandingTokens.slateMuted,
          ).copyWith(fontSize: 12.5),
        ),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleBlock,
          const SizedBox(height: 14),
          badge,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: titleBlock),
        const SizedBox(width: 16),
        badge,
      ],
    );
  }

  Widget _buildKpiStrip(PersonalRoadmap r, bool isMobile) {
    final cards = [
      _kpiTile(
        label: 'PROJECTED CORPUS (YR ${r.targetYears.toStringAsFixed(0)})',
        value: CurrencyFormatter.formatCompactINR(r.projectedTotalCorpus),
        sub: 'Est. Post-Tax ${CurrencyFormatter.formatCompactINR(r.postTaxCorpus)}',
        accent: LandingTokens.navyPrimary,
      ),
      _kpiTile(
        label: '30X TARGET (3.33% SWR)',
        value: CurrencyFormatter.formatCompactINR(r.fireTarget30x),
        sub: CurrencyFormatter.formatSurplusBadge(r.surplus30x),
        accent: r.surplus30x >= 0
            ? LandingTokens.emeraldReadiness
            : const Color(0xFFB91C1C),
      ),
      _kpiTile(
        label: 'ADDITIONAL TERM COVER',
        value: r.additionalTermCoverNeeded > 0
            ? '+${CurrencyFormatter.formatCompactINR(r.additionalTermCoverNeeded)}'
            : 'Covered',
        sub: '${r.recommendedTermTenureYears}-Yr bridge to FIRE',
        accent: r.additionalTermCoverNeeded > 0
            ? const Color(0xFFB45309)
            : LandingTokens.emeraldReadiness,
      ),
      _kpiTile(
        label: 'ADDITIONAL HEALTH COVER',
        value: r.totalAdditionalHealthNeeded > 0
            ? '+${CurrencyFormatter.formatCompactINR(r.totalAdditionalHealthNeeded)}'
            : 'Covered',
        sub: 'Base + Super Top-Up gap',
        accent: r.totalAdditionalHealthNeeded > 0
            ? const Color(0xFFB45309)
            : LandingTokens.emeraldReadiness,
      ),
    ];

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 10),
              Expanded(child: cards[1]),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: cards[2]),
              const SizedBox(width: 10),
              Expanded(child: cards[3]),
            ],
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: cards[0]),
        const SizedBox(width: 12),
        Expanded(child: cards[1]),
        const SizedBox(width: 12),
        Expanded(child: cards[2]),
        const SizedBox(width: 12),
        Expanded(child: cards[3]),
      ],
    );
  }

  Widget _kpiTile({
    required String label,
    required String value,
    required String sub,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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

  Widget _buildInsuranceSection(PersonalRoadmap r, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '4. PROJECTION-BASED INSURANCE & ADDITIONAL COVER PLAN',
          style: LandingTokens.eyebrow(color: LandingTokens.navyPrimary),
        ),
        const SizedBox(height: 12),
        ...r.insuranceRows.map((row) {
          final bool gap = row.hasGap;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: LandingTokens.canvas,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: gap ? const Color(0xFFFDE68A) : LandingTokens.border,
              ),
            ),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              row.coverType,
                              style: LandingTokens.labelMedium(
                                color: LandingTokens.slateInk,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          _gapPill(row),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Existing: ${CurrencyFormatter.formatCompactINR(row.existingCover)}  ·  Target: ${CurrencyFormatter.formatCompactINR(row.targetCover)}',
                        style: LandingTokens.tabularMetric(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: LandingTokens.slateSecondary,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        row.note,
                        style: LandingTokens.bodyMedium(
                          color: LandingTokens.slateMuted,
                        ).copyWith(fontSize: 11.5),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              row.coverType,
                              style: LandingTokens.labelMedium(
                                color: LandingTokens.slateInk,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              row.note,
                              style: LandingTokens.bodyMedium(
                                color: LandingTokens.slateMuted,
                              ).copyWith(fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Existing: ${CurrencyFormatter.formatCompactINR(row.existingCover)}',
                          textAlign: TextAlign.right,
                          style: LandingTokens.tabularMetric(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: LandingTokens.slateSecondary,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Target: ${CurrencyFormatter.formatCompactINR(row.targetCover)}',
                          textAlign: TextAlign.right,
                          style: LandingTokens.tabularMetric(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: LandingTokens.navyPrimary,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      _gapPill(row),
                    ],
                  ),
          );
        }),
      ],
    );
  }

  Widget _gapPill(RoadmapInsuranceRow row) {
    final bool gap = row.hasGap;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: gap ? const Color(0xFFFEF3C7) : LandingTokens.emeraldSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: gap ? const Color(0xFFFCD34D) : LandingTokens.emeraldBorder,
        ),
      ),
      child: Text(
        gap
            ? 'Add +${CurrencyFormatter.formatCompactINR(row.additionalNeeded)}'
            : 'Covered',
        style: LandingTokens.tabularMetric(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: gap ? const Color(0xFFB45309) : LandingTokens.emeraldReadiness,
          letterSpacing: 0,
        ),
      ),
    );
  }

  Widget _buildDesiAuditAndCashflow(PersonalRoadmap r, bool isMobile) {
    final desiPane = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '1. DESI RETIREMENT 6-DIMENSION BREAKDOWN',
            style: LandingTokens.eyebrow(color: LandingTokens.navyPrimary),
          ),
          const SizedBox(height: 12),
          ...r.pillarScores.map((p) {
            final pct = p.maxScore > 0 ? p.score / p.maxScore : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: LandingTokens.bodyMedium(
                            color: LandingTokens.slateInk,
                            fontWeight: FontWeight.w600,
                          ).copyWith(fontSize: 12),
                        ),
                      ),
                      Text(
                        '${p.score}/${p.maxScore}',
                        style: LandingTokens.tabularMetric(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: LandingTokens.tealPrimary,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: pct.clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor: LandingTokens.border,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        LandingTokens.tealPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );

    final cashflowPane = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '2. CAPITAL, LIABILITIES & MILESTONES',
            style: LandingTokens.eyebrow(color: LandingTokens.navyPrimary),
          ),
          const SizedBox(height: 12),
          _kvRow(
            'Total Net Worth Today',
            CurrencyFormatter.formatCompactINR(r.totalNetWorthToday),
          ),
          _kvRow(
            'Current Liquid Corpus (MF + EPF)',
            CurrencyFormatter.formatCompactINR(r.currentLiquidCorpus),
          ),
          _kvRow(
            'Monthly Savings Engine',
            '${CurrencyFormatter.formatINR(r.monthlySipEngine)}/mo',
          ),
          _kvRow(
            '25x Target (4.0% SWR)',
            '${CurrencyFormatter.formatCompactINR(r.fireTarget25x)} (${CurrencyFormatter.formatSurplusBadge(r.surplus25x)})',
          ),
          _kvRow(
            'Post-Retirement EMI Overhang PV',
            r.postRetirementEmiMonths > 0
                ? '${CurrencyFormatter.formatCompactINR(r.postRetirementEmiPv)} (${r.postRetirementEmiMonths} mo)'
                : '₹0 (Debt-Free at FIRE)',
          ),
          _kvRow(
            'Earmarked Life Milestones',
            r.totalMilestoneExpenses > 0
                ? '${CurrencyFormatter.formatCompactINR(r.totalMilestoneExpenses)} (SIP ${CurrencyFormatter.formatINR(r.milestoneMonthlySipNeeded)}/mo)'
                : 'None added yet',
          ),
          _kvRow(
            'Est. Annual Insurance Budget',
            '${CurrencyFormatter.formatINR(r.totalAnnualPremiumOutlay)}/yr',
          ),
        ],
      ),
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          desiPane,
          const SizedBox(height: 14),
          cashflowPane,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: desiPane),
        const SizedBox(width: 16),
        Expanded(child: cashflowPane),
      ],
    );
  }

  Widget _kvRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: LandingTokens.bodyMedium(
                color: LandingTokens.slateSecondary,
              ).copyWith(fontSize: 12.5),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: LandingTokens.tabularMetric(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: LandingTokens.slateInk,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLifeGoalsAndSipImpactSection(PersonalRoadmap r, bool isMobile) {
    final bool hasShortfall = r.netSurplus30xAfterDrag < 0;
    final Color statusAccent = hasShortfall
        ? const Color(0xFFB45309)
        : LandingTokens.emeraldReadiness;
    final Color statusBg = hasShortfall
        ? const Color(0xFFFFFBEB)
        : LandingTokens.emeraldSoft;
    final Color statusBorder = hasShortfall
        ? const Color(0xFFFDE68A)
        : LandingTokens.emeraldBorder;

    final metrics = [
      _kpiTile(
        label: 'GROSS PROJECTED CORPUS',
        value: CurrencyFormatter.formatCompactINR(r.projectedTotalCorpus),
        sub: 'At Year ${r.targetYears.toStringAsFixed(0)} before goal/debt outflows',
        accent: LandingTokens.navyPrimary,
      ),
      _kpiTile(
        label: 'GOALS & DEBT ACCUMULATION DRAG',
        value: r.totalAccumulationDrag > 0
            ? '-${CurrencyFormatter.formatCompactINR(r.totalAccumulationDrag)}'
            : '₹0',
        sub:
            'Goals impact ${CurrencyFormatter.formatCompactINR(r.preRetirementGoalsCorpusDrag)} + Debt PV ${CurrencyFormatter.formatCompactINR(r.postRetirementEmiPv)}',
        accent: r.totalAccumulationDrag > 0
            ? const Color(0xFFB91C1C)
            : LandingTokens.emeraldReadiness,
      ),
      _kpiTile(
        label: 'NET CORPUS VS. 30X FIRE',
        value: CurrencyFormatter.formatCompactINR(
          r.netCorpusAfterGoalsAndLiabilities,
        ),
        sub: CurrencyFormatter.formatSurplusBadge(r.netSurplus30xAfterDrag),
        accent: statusAccent,
      ),
      _kpiTile(
        label: 'SUGGESTED MONTHLY SAVINGS',
        value: '${CurrencyFormatter.formatINR(r.recommendedTotalMonthlySip)}/mo',
        sub: r.dedicatedGoalsMonthlySip + r.extraFireMonthlySipFor30x > 0
            ? '+${CurrencyFormatter.formatINR(r.dedicatedGoalsMonthlySip + r.extraFireMonthlySipFor30x)}/mo above current engine'
            : 'Current ${CurrencyFormatter.formatINR(r.monthlySipEngine)}/mo is sufficient',
        accent: LandingTokens.tealPrimary,
      ),
    ];

    return Container(
      key: const ValueKey('roadmap_life_goals_impact_section'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              Text(
                'LIFE GOALS & LIABILITIES IMPACT ON FIRE ACCUMULATION (NOW → YEAR ${r.targetYears.toStringAsFixed(0)})',
                style: LandingTokens.eyebrow(color: LandingTokens.navyPrimary),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: statusBorder),
                ),
                child: Text(
                  hasShortfall
                      ? 'SIP / Planning Adjustment Needed'
                      : 'Comfortably On Track for 30x FIRE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (isMobile)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < metrics.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  metrics[i],
                ],
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: metrics[0]),
                const SizedBox(width: 10),
                Expanded(child: metrics[1]),
                const SizedBox(width: 10),
                Expanded(child: metrics[2]),
                const SizedBox(width: 10),
                Expanded(child: metrics[3]),
              ],
            ),
          if (r.preRetirementGoals.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'UPCOMING PRE-RETIREMENT LIFE GOALS (${r.preRetirementGoals.length})',
              style: LandingTokens.eyebrow(
                color: LandingTokens.slateMuted,
              ).copyWith(fontSize: 10),
            ),
            const SizedBox(height: 8),
            for (final g in r.preRetirementGoals)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: LandingTokens.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: LandingTokens.border),
                ),
                child: isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${g.name} · ${g.dueLabel}',
                            style: LandingTokens.labelMedium(
                              color: LandingTokens.slateInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Target: ${CurrencyFormatter.formatCompactINR(g.targetAmount)} · Dedicated Goal SIP: ${CurrencyFormatter.formatINR(g.monthlySipNeeded)}/mo · Corpus Impact: -${CurrencyFormatter.formatCompactINR(g.compoundedCorpusImpact)}',
                            style: LandingTokens.tabularMetric(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: LandingTokens.slateSecondary,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  g.name,
                                  style: LandingTokens.labelMedium(
                                    color: LandingTokens.slateInk,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${g.categoryLabel} · ${g.dueLabel}',
                                  style: LandingTokens.bodyMedium(
                                    color: LandingTokens.slateMuted,
                                  ).copyWith(fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Target: ${CurrencyFormatter.formatCompactINR(g.targetAmount)}',
                              textAlign: TextAlign.right,
                              style: LandingTokens.tabularMetric(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: LandingTokens.navyPrimary,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Goal SIP: ${CurrencyFormatter.formatINR(g.monthlySipNeeded)}/mo',
                              textAlign: TextAlign.right,
                              style: LandingTokens.tabularMetric(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: LandingTokens.tealPrimary,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Drag: -${CurrencyFormatter.formatCompactINR(g.compoundedCorpusImpact)}',
                              textAlign: TextAlign.right,
                              style: LandingTokens.tabularMetric(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFB91C1C),
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: statusBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RECOMMENDED SIP & PLANNING ADJUSTMENTS',
                  style: LandingTokens.eyebrow(
                    color: statusAccent,
                  ).copyWith(fontSize: 10),
                ),
                const SizedBox(height: 8),
                for (final note in r.planningAdjustments)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Icon(
                            Icons.arrow_right_rounded,
                            size: 16,
                            color: statusAccent,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            note,
                            style: LandingTokens.bodyMedium(
                              color: LandingTokens.slateInk,
                            ).copyWith(fontSize: 12.5, height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhasedRoadmap(PersonalRoadmap r, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '3. PHASED EXECUTION ROADMAP',
          style: LandingTokens.eyebrow(color: LandingTokens.navyPrimary),
        ),
        const SizedBox(height: 14),
        if (isMobile)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: r.phases
                .map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _phaseCard(p),
                    ))
                .toList(),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _phaseCard(r.phases[0])),
                  const SizedBox(width: 14),
                  Expanded(child: _phaseCard(r.phases[1])),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _phaseCard(r.phases[2])),
                  const SizedBox(width: 14),
                  Expanded(child: _phaseCard(r.phases[3])),
                ],
              ),
            ],
          ),
      ],
    );
  }

  Widget _phaseCard(RoadmapPhase p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: LandingTokens.navyPrimary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  p.phaseCode,
                  style: LandingTokens.tabularMetric(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  p.timeframe,
                  style: LandingTokens.labelMedium(
                    color: LandingTokens.tealPrimary,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            p.title,
            style: LandingTokens.titleMedium(
              color: LandingTokens.slateInk,
              fontWeight: FontWeight.w800,
            ).copyWith(fontSize: 15),
          ),
          const SizedBox(height: 8),
          ...p.actions.map(
            (action) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(
                      Icons.check_circle_outline_rounded,
                      size: 14,
                      color: LandingTokens.emeraldReadiness,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      action,
                      style: LandingTokens.bodyMedium(
                        color: LandingTokens.slateSecondary,
                      ).copyWith(fontSize: 12.5, height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Text(
        'Generated live on aananya.in · Disclaimer: This is my study project while I am graduating in Data Science. Projections are educational simulations and not regulated financial or insurance advice.',
        style: LandingTokens.bodyMedium(
          color: LandingTokens.slateMuted,
        ).copyWith(fontSize: 11.5),
      ),
    );
  }
}
