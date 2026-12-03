import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/drps_models.dart';
import '../theme/app_theme.dart';

class DrpsPillarChart extends StatelessWidget {
  final DrpsResults results;

  const DrpsPillarChart({
    super.key,
    required this.results,
  });

  @override
  Widget build(BuildContext context) {
    final pillars = [
      _PillarData('D1', 'Free Corpus', results.pillar1Score, results.pillar1Max,
          const Color(0xFF047857)),
      _PillarData('D2', 'Cash Runway', results.pillar2Score, results.pillar2Max,
          const Color(0xFF2563EB)),
      _PillarData('D3', 'Medical Shield', results.pillar3Score, results.pillar3Max,
          const Color(0xFFDC2626)),
      _PillarData('D4', 'Debt & Goals', results.pillar4Score, results.pillar4Max,
          const Color(0xFF16A34A)),
      _PillarData('D5', 'Longevity', results.pillar5Score, results.pillar5Max,
          const Color(0xFFD97706)),
      _PillarData('D6', 'Legacy Plan', results.pillar6Score, results.pillar6Max,
          const Color(0xFF9333EA)),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart_rounded,
                  color: AppTheme.primaryNavy, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  '6-Dimension Readiness Profile',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'SCORED VS MAX',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // fl_chart Bar Chart
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 32,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppTheme.primaryNavy,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final p = pillars[group.x.toInt()];
                      return BarTooltipItem(
                        '${p.fullName}\n${rod.toY.toStringAsFixed(0)} / ${p.max.toStringAsFixed(0)} pts',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < pillars.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              pillars[idx].label,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryNavy,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      interval: 10,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 10,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: const Color(0xFFF1F5F9),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  for (int i = 0; i < pillars.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: pillars[i].score,
                          color: pillars[i].color,
                          width: 18,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4)),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: pillars[i].max,
                            color: const Color(0xFFF1F5F9),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Quick Pillar Legend with % Completion
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final p in pillars)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: p.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${p.label}: ${p.score.toStringAsFixed(0)}/${p.max.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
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
}

class _PillarData {
  final String label;
  final String fullName;
  final double score;
  final double max;
  final Color color;

  _PillarData(this.label, this.fullName, this.score, this.max, this.color);
}
