import 'package:flutter/material.dart';
import '../../models/habit_models.dart';
import '../../services/habit_service.dart';
import '../../theme/app_theme.dart';

class ProgressView extends StatefulWidget {
  final HabitService habitService;

  const ProgressView({super.key, required this.habitService});

  @override
  State<ProgressView> createState() => _ProgressViewState();
}

class _ProgressViewState extends State<ProgressView> {
  ConsistencyDay? _selectedDay;

  Color _getIntensityColor(int intensity) {
    switch (intensity) {
      case 1:
        return const Color(0xFFDCFCE7); // Light Sage
      case 2:
        return const Color(0xFF86EFAC); // Medium Sage
      case 3:
        return const Color(0xFF22C55E); // Rich Green
      case 4:
        return const Color(0xFF15803D); // Deep Forest Green
      default:
        return const Color(0xFFF1F5F9); // Empty / Zero
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.habitService;
    final habits = service.activeHabits;
    final heatmapDays = service.getHeatmapData(weeks: 12);

    int maxActiveStreak = 0;
    int maxBestStreak = 0;
    int totalCheckInsAllTime = 0;

    for (final h in habits) {
      final s = service.getStreak(h.id);
      if (s.currentStreak > maxActiveStreak) {
        maxActiveStreak = s.currentStreak;
      }
      if (s.bestStreak > maxBestStreak) {
        maxBestStreak = s.bestStreak;
      }
      totalCheckInsAllTime += s.totalCheckIns;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Overview Stats Row
              _buildStatsRow(
                activeStreak: maxActiveStreak,
                bestStreak: maxBestStreak,
                totalCheckIns: totalCheckInsAllTime,
                activeHabitsCount: habits.length,
              ),
              const SizedBox(height: 20),

              // 2. 12-Week Consistency Heatmap Card
              _buildHeatmapCard(heatmapDays),
              const SizedBox(height: 20),

              // 3. Habit-by-Habit Consistency Breakdown
              const Text(
                'HABIT-BY-HABIT BREAKDOWN',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 12),
              if (habits.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: const Center(
                    child: Text(
                      'No habits created yet. Start by adding a habit in the Today tab.',
                      style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                    ),
                  ),
                ),
              ] else ...[
                ...habits.map((h) => _buildHabitProgressCard(h, service)),
              ],

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow({
    required int activeStreak,
    required int bestStreak,
    required int totalCheckIns,
    required int activeHabitsCount,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isCompact = constraints.maxWidth < 600;

        final statCards = [
          _buildStatCard(
            title: 'CURRENT STREAK',
            value: '$activeStreak Days',
            icon: Icons.local_fire_department_rounded,
            color: const Color(0xFFEA580C),
            subtext: 'Consecutive consistency',
          ),
          _buildStatCard(
            title: 'BEST RECORD',
            value: '$bestStreak Days',
            icon: Icons.emoji_events_rounded,
            color: const Color(0xFFD97706),
            subtext: 'All-time personal record',
          ),
          _buildStatCard(
            title: 'TOTAL CHECK-INS',
            value: '$totalCheckIns',
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF16A34A),
            subtext: 'Across all active habits',
          ),
          _buildStatCard(
            title: 'ACTIVE HABITS',
            value: '$activeHabitsCount',
            icon: Icons.spa_rounded,
            color: const Color(0xFF0F766E),
            subtext: 'Daily routines tracked',
          ),
        ];

        if (isCompact) {
          return GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.45,
            children: statCards,
          );
        }

        return Row(
          children: statCards
              .map((card) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: card,
                    ),
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtext,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryNavy,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmapCard(List<ConsistencyDay> heatmapDays) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.calendar_view_week_rounded,
                      size: 18, color: Color(0xFF16A34A)),
                  SizedBox(width: 8),
                  Text(
                    '12-Week Consistency Heatmap',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                ],
              ),
              // Heatmap Legend
              Row(
                children: [
                  const Text('Less',
                      style: TextStyle(fontSize: 10.5, color: AppTheme.textMuted)),
                  const SizedBox(width: 4),
                  ...[0, 1, 2, 3, 4].map(
                    (lvl) => Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: _getIntensityColor(lvl),
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: Colors.black.withOpacity(0.04),
                          width: 0.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('More',
                      style: TextStyle(fontSize: 10.5, color: AppTheme.textMuted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Visual representation of daily habit completions over the past 84 days.',
            style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 18),

          // Scrollable Grid for narrow viewports
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Day Labels (Mon, Wed, Fri)
                const Padding(
                  padding: EdgeInsets.only(right: 8, top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Mon',
                          style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
                      SizedBox(height: 22),
                      Text('Wed',
                          style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
                      SizedBox(height: 22),
                      Text('Fri',
                          style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
                      SizedBox(height: 22),
                      Text('Sun',
                          style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
                    ],
                  ),
                ),

                // 12 Weeks Columns
                Row(
                  children: List.generate(12, (colIdx) {
                    final weekSlice =
                        heatmapDays.skip(colIdx * 7).take(7).toList();
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.5),
                      child: Column(
                        children: weekSlice.map((day) {
                          final isSelected =
                              _selectedDay?.dateString == day.dateString;
                          return InkWell(
                            onTap: () {
                              setState(() => _selectedDay = day);
                            },
                            borderRadius: BorderRadius.circular(4),
                            child: Container(
                              width: 16,
                              height: 16,
                              margin: const EdgeInsets.symmetric(vertical: 2.5),
                              decoration: BoxDecoration(
                                color: _getIntensityColor(day.intensity),
                                borderRadius: BorderRadius.circular(3.5),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primaryNavy
                                      : Colors.black.withOpacity(0.04),
                                  width: isSelected ? 1.5 : 0.5,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          // Selected Day Detail Box (if clicked)
          if (_selectedDay != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      size: 15, color: Color(0xFF16A34A)),
                  const SizedBox(width: 8),
                  Text(
                    '${_selectedDay!.dateString}: ${_selectedDay!.completedCount} of ${_selectedDay!.totalHabits} habits completed',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => setState(() => _selectedDay = null),
                    child: const Icon(Icons.close_rounded,
                        size: 14, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHabitProgressCard(Habit habit, HabitService service) {
    final streak = service.getStreak(habit.id);
    final int checkIns = streak.totalCheckIns;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: habit.category.lightBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              habit.category.icon,
              size: 20,
              color: habit.category.color,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  habit.stackingRoutine.isNotEmpty
                      ? habit.stackingRoutine
                      : 'Target: ${habit.targetFrequency} • ${habit.targetDurationMinutes} mins',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Streaks & Stats
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🔥 ', style: TextStyle(fontSize: 11)),
                  Text(
                    '${streak.currentStreak}d current',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFC2410C),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'Best: ${streak.bestStreak}d • $checkIns total',
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
