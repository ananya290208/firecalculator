import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/habit_models.dart';
import '../../services/habit_service.dart';
import '../../theme/app_theme.dart';

class ZenModeView extends StatefulWidget {
  final HabitService habitService;
  final VoidCallback onExitZen;

  const ZenModeView({
    super.key,
    required this.habitService,
    required this.onExitZen,
  });

  @override
  State<ZenModeView> createState() => _ZenModeViewState();
}

class _ZenModeViewState extends State<ZenModeView> {
  int _currentIndex = 0;
  Timer? _timer;
  int _secondsRemaining = 20 * 60;
  bool _isTimerRunning = false;

  @override
  void initState() {
    super.initState();
    _resetTimerForCurrentHabit();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _resetTimerForCurrentHabit() {
    final remaining = widget.habitService.getRemainingHabitsToday();
    if (remaining.isNotEmpty && _currentIndex < remaining.length) {
      final h = remaining[_currentIndex];
      setState(() {
        _secondsRemaining = h.targetDurationMinutes * 60;
        _isTimerRunning = false;
      });
      _timer?.cancel();
    }
  }

  void _toggleTimer() {
    if (_isTimerRunning) {
      _timer?.cancel();
      setState(() => _isTimerRunning = false);
    } else {
      setState(() => _isTimerRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_secondsRemaining > 0) {
          setState(() => _secondsRemaining--);
        } else {
          t.cancel();
          setState(() => _isTimerRunning = false);
        }
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    _resetTimerForCurrentHabit();
  }

  String _formatTime(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final remainingHabits = widget.habitService.getRemainingHabitsToday();
    final totalHabits = widget.habitService.activeHabits.length;
    final completedCount = totalHabits - remainingHabits.length;

    // If no habits are remaining, show peaceful Zen Completion
    if (remainingHabits.isEmpty) {
      return _buildAllCompleteZenView(completedCount, totalHabits);
    }

    // Guard index bounds
    if (_currentIndex >= remainingHabits.length) {
      _currentIndex = 0;
    }
    final currentHabit = remainingHabits[_currentIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Zen Navigation Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: widget.onExitZen,
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text(
                      'Return to Today',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.textMuted,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Habit ${_currentIndex + 1} of ${remainingHabits.length} remaining',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Zen Main Focus Card
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 36),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.borderLight),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Category Icon Bubble
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: currentHabit.category.lightBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: currentHabit.category.color.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        currentHabit.category.icon,
                        color: currentHabit.category.color,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Habit Category Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: currentHabit.category.lightBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        currentHabit.category.title.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: currentHabit.category.color,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Habit Title
                    Text(
                      currentHabit.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primaryNavy,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Habit Stacking Anchor
                    if (currentHabit.stackingRoutine.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.bolt_rounded,
                                size: 16, color: Color(0xFFD97706)),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                currentHabit.stackingRoutine,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontStyle: FontStyle.italic,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),

                    // Focus Countdown Timer
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDFBF7), // Warm Neutral Zen Surface
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'CALM FOCUS TIMER',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textMuted,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _formatTime(_secondsRemaining),
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w800,
                              color: _isTimerRunning
                                  ? const Color(0xFF16A34A)
                                  : AppTheme.primaryNavy,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _toggleTimer,
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: Icon(
                                  _isTimerRunning
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                  _isTimerRunning ? 'Pause' : 'Start Focus',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 10),
                              IconButton(
                                onPressed: _resetTimer,
                                icon: const Icon(Icons.refresh_rounded, size: 20),
                                tooltip: 'Reset Timer',
                                color: AppTheme.textMuted,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Actions: Mark Done & Skip for Now
                    Row(
                      children: [
                        // Skip Button
                        Expanded(
                          flex: 1,
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                if (_currentIndex <
                                    remainingHabits.length - 1) {
                                  _currentIndex++;
                                } else {
                                  _currentIndex = 0;
                                }
                                _resetTimerForCurrentHabit();
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: const BorderSide(
                                  color: AppTheme.borderLight),
                            ),
                            child: const Text(
                              'Skip for Now',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Mark Done Button (Sage Green #16A34A)
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: () {
                              widget.habitService
                                  .toggleCheckIn(currentHabit.id);
                              setState(() {
                                if (_currentIndex >=
                                    remainingHabits.length - 1) {
                                  _currentIndex = 0;
                                }
                                _resetTimerForCurrentHabit();
                              });
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF16A34A),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            icon: const Icon(Icons.check_circle_rounded,
                                size: 20),
                            label: const Text(
                              'Mark as Done',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAllCompleteZenView(int done, int total) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 540),
          padding: const EdgeInsets.all(36),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFBBF7D0)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF16A34A).withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.spa_rounded,
                  color: Color(0xFF16A34A),
                  size: 42,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Complete Serenity',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryNavy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'All $done habits for today are checked in. You have shown up for yourself and protected your identity.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: widget.onExitZen,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryNavy,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text(
                  'Back to Habits Dashboard',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
