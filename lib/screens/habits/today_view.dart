import 'package:flutter/material.dart';
import '../../models/habit_models.dart';
import '../../services/habit_service.dart';
import '../../theme/app_theme.dart';
import 'add_habit_dialog.dart';

class TodayView extends StatefulWidget {
  final HabitService habitService;
  final VoidCallback onNavigateToZen;

  const TodayView({
    super.key,
    required this.habitService,
    required this.onNavigateToZen,
  });

  @override
  State<TodayView> createState() => _TodayViewState();
}

class _TodayViewState extends State<TodayView> {
  HabitCategory? _selectedCategoryFilter;

  @override
  Widget build(BuildContext context) {
    final service = widget.habitService;
    final allHabits = service.activeHabits;
    final today = DateTime.now();

    final filteredHabits = _selectedCategoryFilter == null
        ? allHabits
        : allHabits
            .where((h) => h.category == _selectedCategoryFilter)
            .toList();

    final completedCount =
        allHabits.where((h) => service.isHabitCompletedOn(h.id, today)).length;
    final totalCount = allHabits.length;
    final double completionRate =
        totalCount > 0 ? (completedCount / totalCount) : 0.0;

    // Check for "never miss twice" recovery candidates
    final atRiskHabits = allHabits.where((h) {
      final s = service.getStreak(h.id);
      return s.isAtRisk;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Daily Completion Summary Card
              _buildDailyProgressHero(
                completedCount: completedCount,
                totalCount: totalCount,
                rate: completionRate,
              ),
              const SizedBox(height: 16),

              // 2. Gentle "Never Miss Twice" Recovery Banner (if any)
              if (atRiskHabits.isNotEmpty) ...[
                _buildNeverMissTwiceBanner(atRiskHabits),
                const SizedBox(height: 16),
              ],

              // 3. Category Filter Chips & Header Actions
              _buildCategoryFilters(allHabits),
              const SizedBox(height: 16),

              // 4. Habits List
              if (filteredHabits.isEmpty) ...[
                _buildEmptyState(),
              ] else ...[
                ...filteredHabits.map((h) => _buildHabitCard(h, today)),
              ],

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyProgressHero({
    required int completedCount,
    required int totalCount,
    required double rate,
  }) {
    final int pct = (rate * 100).round();
    final bool allDone = totalCount > 0 && completedCount == totalCount;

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
      child: Row(
        children: [
          // Circular Progress Indicator
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: rate,
                  strokeWidth: 7,
                  backgroundColor: const Color(0xFFF1F5F9),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF16A34A),
                  ),
                ),
                Text(
                  '$pct%',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          // Motivational Text & Zen Mode Button
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      allDone ? 'Daily Ritual Complete! 🌿' : 'Today’s Consistency',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  allDone
                      ? 'All $totalCount habits finished. Enjoy your peace of mind.'
                      : '$completedCount of $totalCount habits checked in. Focus on showing up, not perfection.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textMuted,
                    height: 1.3,
                  ),
                ),
                if (!allDone && totalCount > 0) ...[
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: widget.onNavigateToZen,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.self_improvement_rounded,
                              size: 15, color: Color(0xFF16A34A)),
                          SizedBox(width: 5),
                          Text(
                            'Step into Zen Mode (1 habit at a time) →',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNeverMissTwiceBanner(List<Habit> atRiskHabits) {
    final names = atRiskHabits.map((h) => h.title).take(2).join(', ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB), // Soft Warm Amber
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.healing_rounded,
              color: Color(0xFFD97706),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gentle Reminder: Never Miss Twice',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Yesterday was a rest on "$names". The golden rule of atomic habits: missing once is an accident, missing twice is the start of a new habit. Show up for just 5 minutes today!',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFFB45309),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters(List<Habit> allHabits) {
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  label: 'All (${allHabits.length})',
                  isSelected: _selectedCategoryFilter == null,
                  onTap: () => setState(() => _selectedCategoryFilter = null),
                ),
                ...HabitCategory.values.map((cat) {
                  final count =
                      allHabits.where((h) => h.category == cat).length;
                  if (count == 0 && _selectedCategoryFilter != cat) {
                    return const SizedBox.shrink();
                  }
                  return _buildFilterChip(
                    label: '${cat.title} ($count)',
                    icon: cat.icon,
                    isSelected: _selectedCategoryFilter == cat,
                    onTap: () => setState(() => _selectedCategoryFilter = cat),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: _showAddHabitDialog,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          icon: const Icon(Icons.add_rounded, size: 16),
          label: const Text(
            'New Habit',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    IconData? icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryNavy : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppTheme.primaryNavy : AppTheme.borderLight,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 13,
                  color: isSelected ? Colors.white : AppTheme.textMuted,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppTheme.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHabitCard(Habit habit, DateTime today) {
    final service = widget.habitService;
    final isDone = service.isHabitCompletedOn(habit.id, today);
    final streak = service.getStreak(habit.id);
    final checkIn = service.getCheckIn(habit.id, today);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDone ? const Color(0xFFBBF7D0) : AppTheme.borderLight,
          width: isDone ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          service.toggleCheckIn(habit.id);
        },
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // One-Tap Check-In Circle Button
              InkWell(
                onTap: () => service.toggleCheckIn(habit.id),
                borderRadius: BorderRadius.circular(24),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isDone
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFF8FAFC),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDone
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFCBD5E1),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: isDone
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 22)
                        : Icon(habit.category.icon,
                            color: const Color(0xFF94A3B8), size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Habit Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title & Category Badge
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            habit.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: isDone
                                  ? const Color(0xFF64748B)
                                  : AppTheme.textDark,
                              decoration: isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: habit.category.lightBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: habit.category.color.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(habit.category.icon,
                                  size: 11, color: habit.category.color),
                              const SizedBox(width: 4),
                              Text(
                                habit.category.title,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: habit.category.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Actions Menu
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_horiz_rounded,
                              size: 18, color: AppTheme.textMuted),
                          padding: EdgeInsets.zero,
                          onSelected: (val) {
                            if (val == 'edit') {
                              _showEditHabitDialog(habit);
                            } else if (val == 'delete') {
                              service.deleteHabit(habit.id);
                            } else if (val == 'log') {
                              _showLogDetailsDialog(habit, checkIn);
                            }
                          },
                          itemBuilder: (ctx) => [
                            const PopupMenuItem(
                              value: 'log',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_note_rounded,
                                      size: 16, color: Color(0xFF16A34A)),
                                  SizedBox(width: 8),
                                  Text('Log Details & Notes',
                                      style: TextStyle(fontSize: 13)),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined,
                                      size: 16, color: AppTheme.textDark),
                                  SizedBox(width: 8),
                                  Text('Edit Habit',
                                      style: TextStyle(fontSize: 13)),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_outline_rounded,
                                      size: 16, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Delete Habit',
                                      style: TextStyle(
                                          fontSize: 13, color: Colors.red)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Habit Stacking Anchor
                    if (habit.stackingRoutine.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.bolt_rounded,
                              size: 13, color: Color(0xFFD97706)),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              habit.stackingRoutine,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontStyle: FontStyle.italic,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 10),

                    // Metrics, Streaks & Optional Check-in Note
                    Row(
                      children: [
                        // Streak Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: streak.currentStreak > 0
                                ? const Color(0xFFFFF7ED)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: streak.currentStreak > 0
                                  ? const Color(0xFFFED7AA)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                streak.currentStreak > 0 ? '🔥' : '🌱',
                                style: const TextStyle(fontSize: 10),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${streak.currentStreak} day streak',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: streak.currentStreak > 0
                                      ? const Color(0xFFC2410C)
                                      : AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Duration / Target metric pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppTheme.borderLight),
                          ),
                          child: Text(
                            habit.targetMetricValue != null
                                ? '${habit.targetMetricValue} ${habit.targetMetricUnit}'
                                : '${habit.targetDurationMinutes} mins',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ),

                        // Best streak pill
                        if (streak.bestStreak > 0) ...[
                          const SizedBox(width: 8),
                          Text(
                            'Best: ${streak.bestStreak}d',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ],
                    ),

                    // Logged note or metric value if present
                    if (checkIn != null &&
                        ((checkIn.notes?.isNotEmpty ?? false) ||
                            checkIn.metricValue != null)) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFDCFCE7)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded,
                                size: 13, color: Color(0xFF16A34A)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                checkIn.notes != null &&
                                        checkIn.notes!.isNotEmpty
                                    ? checkIn.notes!
                                    : 'Logged ${checkIn.metricValue ?? ''} ${checkIn.metricUnit ?? ''}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF15803D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        children: [
          const Icon(Icons.spa_outlined, size: 48, color: Color(0xFF16A34A)),
          const SizedBox(height: 14),
          Text(
            _selectedCategoryFilter == null
                ? 'No Habits Yet'
                : 'No Habits in this Category Yet',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryNavy,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Create your first atomic habit to begin building quiet, daily momentum.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _showAddHabitDialog,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Add a Habit'),
          ),
        ],
      ),
    );
  }

  void _showAddHabitDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AddHabitDialog(
        onSave: ({
          required String title,
          required HabitCategory category,
          required String stackingRoutine,
          required String targetFrequency,
          required int targetDurationMinutes,
          double? targetMetricValue,
          String? targetMetricUnit,
        }) {
          widget.habitService.addHabit(
            title: title,
            category: category,
            stackingRoutine: stackingRoutine,
            targetFrequency: targetFrequency,
            targetDurationMinutes: targetDurationMinutes,
            targetMetricValue: targetMetricValue,
            targetMetricUnit: targetMetricUnit,
          );
        },
      ),
    );
  }

  void _showEditHabitDialog(Habit habit) {
    showDialog(
      context: context,
      builder: (ctx) => AddHabitDialog(
        existingHabit: habit,
        onSave: ({
          required String title,
          required HabitCategory category,
          required String stackingRoutine,
          required String targetFrequency,
          required int targetDurationMinutes,
          double? targetMetricValue,
          String? targetMetricUnit,
        }) {
          widget.habitService.updateHabit(
            habit.copyWith(
              title: title,
              category: category,
              stackingRoutine: stackingRoutine,
              targetFrequency: targetFrequency,
              targetDurationMinutes: targetDurationMinutes,
              targetMetricValue: targetMetricValue,
              targetMetricUnit: targetMetricUnit,
            ),
          );
        },
      ),
    );
  }

  void _showLogDetailsDialog(Habit habit, HabitCheckIn? existingCheckIn) {
    final metricCtrl = TextEditingController(
      text: existingCheckIn?.metricValue != null
          ? existingCheckIn!.metricValue.toString()
          : (habit.targetMetricValue?.toString() ?? ''),
    );
    final noteCtrl =
        TextEditingController(text: existingCheckIn?.notes ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          'Log Details for "${habit.title}"',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Metric (${habit.targetMetricUnit ?? habit.category.defaultUnit}):',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: metricCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                hintText: 'e.g. 5.2 or 30',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Reflection / Note (shared with team):',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: noteCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'e.g. Felt great! Cool morning air, listened to chapter 5.',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final val = double.tryParse(metricCtrl.text.trim());
              final note = noteCtrl.text.trim();
              widget.habitService.toggleCheckIn(
                habit.id,
                metricValue: val,
                notes: note.isNotEmpty ? note : null,
              );
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
            ),
            child: const Text('Save & Check-In'),
          ),
        ],
      ),
    );
  }
}
