import 'package:flutter/material.dart';
import '../../models/habit_models.dart';
import '../../theme/app_theme.dart';

class AddHabitDialog extends StatefulWidget {
  final Habit? existingHabit;
  final Function({
    required String title,
    required HabitCategory category,
    required String stackingRoutine,
    required String targetFrequency,
    required int targetDurationMinutes,
    double? targetMetricValue,
    String? targetMetricUnit,
  }) onSave;

  const AddHabitDialog({
    super.key,
    this.existingHabit,
    required this.onSave,
  });

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _stackingController;
  late final TextEditingController _durationController;
  late final TextEditingController _metricValueController;
  late final TextEditingController _metricUnitController;

  late HabitCategory _selectedCategory;
  late String _selectedFrequency;

  @override
  void initState() {
    super.initState();
    final h = widget.existingHabit;
    _selectedCategory = h?.category ?? HabitCategory.run;
    _selectedFrequency = h?.targetFrequency ?? 'Daily';

    _titleController = TextEditingController(text: h?.title ?? '');
    _stackingController = TextEditingController(
      text: h?.stackingRoutine ?? _selectedCategory.defaultStackRoutine,
    );
    _durationController = TextEditingController(
      text: (h?.targetDurationMinutes ?? 25).toString(),
    );
    _metricValueController = TextEditingController(
      text: h?.targetMetricValue != null
          ? h!.targetMetricValue!.toString()
          : (_selectedCategory == HabitCategory.run
              ? '5.0'
              : (_selectedCategory == HabitCategory.reading ? '20' : '')),
    );
    _metricUnitController = TextEditingController(
      text: h?.targetMetricUnit ?? _selectedCategory.defaultUnit,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _stackingController.dispose();
    _durationController.dispose();
    _metricValueController.dispose();
    _metricUnitController.dispose();
    super.dispose();
  }

  void _onCategoryChanged(HabitCategory cat) {
    setState(() {
      _selectedCategory = cat;
      if (_titleController.text.trim().isEmpty) {
        switch (cat) {
          case HabitCategory.run:
            _titleController.text = 'Morning 5km Run';
            break;
          case HabitCategory.walk:
            _titleController.text = 'Evening 10k Steps Walk';
            break;
          case HabitCategory.gym:
            _titleController.text = 'Strength & Core Workout';
            break;
          case HabitCategory.yoga:
            _titleController.text = 'Vinyasa Yoga & Breathwork';
            break;
          case HabitCategory.reading:
            _titleController.text = 'Read 20 Pages of a Book';
            break;
          case HabitCategory.custom:
            _titleController.text = '';
            break;
        }
      }
      if (_stackingController.text.trim().isEmpty ||
          _stackingController.text == HabitCategory.run.defaultStackRoutine ||
          _stackingController.text == HabitCategory.walk.defaultStackRoutine ||
          _stackingController.text == HabitCategory.gym.defaultStackRoutine ||
          _stackingController.text == HabitCategory.yoga.defaultStackRoutine ||
          _stackingController.text == HabitCategory.reading.defaultStackRoutine) {
        _stackingController.text = cat.defaultStackRoutine;
      }
      _metricUnitController.text = cat.defaultUnit;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingHabit != null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.spa_rounded,
                      color: Color(0xFF16A34A),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEdit ? 'Edit Habit' : 'Create New Habit',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                        const Text(
                          'Design an atomic daily routine for lasting consistency.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Category Selector
              const Text(
                'CATEGORY',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: HabitCategory.values.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return InkWell(
                    onTap: () => _onCategoryChanged(cat),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? cat.color : cat.lightBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? cat.color
                              : AppTheme.borderLight,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            cat.icon,
                            size: 16,
                            color: isSelected ? Colors.white : cat.color,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            cat.title,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? Colors.white : AppTheme.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // Habit Title
              const Text(
                'HABIT TITLE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'e.g. Morning 5km Run, Vinyasa Yoga Flow',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppTheme.borderLight),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 18),

              // Habit Stacking Anchor
              Row(
                children: [
                  const Icon(Icons.bolt_rounded,
                      size: 16, color: Color(0xFFD97706)),
                  const SizedBox(width: 4),
                  const Text(
                    'HABIT STACKING PROMPT',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textMuted,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Attach this habit to an existing daily trigger: "After I [routine], I will [habit]"',
                style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _stackingController,
                decoration: InputDecoration(
                  hintText: 'e.g. After I pour my morning espresso...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppTheme.borderLight),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 18),

              // Frequency & Duration
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'FREQUENCY',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textMuted,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _selectedFrequency,
                          items: ['Daily', 'Weekdays', 'Weekends']
                              .map((f) => DropdownMenuItem(
                                    value: f,
                                    child: Text(f,
                                        style: const TextStyle(fontSize: 13)),
                                  ))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedFrequency = v ?? 'Daily'),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: AppTheme.borderLight),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DURATION (MINS)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textMuted,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _durationController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '25',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: AppTheme.borderLight),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Optional Target Metric (e.g. 5.0 km, 20 pages)
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TARGET METRIC (OPTIONAL)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textMuted,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _metricValueController,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            hintText: 'e.g. 5.0, 20, 10000',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: AppTheme.borderLight),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'UNIT',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textMuted,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _metricUnitController,
                          decoration: InputDecoration(
                            hintText: 'km / pages',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: AppTheme.borderLight),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel',
                        style: TextStyle(color: AppTheme.textMuted)),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: () {
                      final title = _titleController.text.trim();
                      if (title.isEmpty) return;

                      final duration =
                          int.tryParse(_durationController.text.trim()) ?? 20;
                      final metricVal =
                          double.tryParse(_metricValueController.text.trim());
                      final metricUnit = _metricUnitController.text.trim().isNotEmpty
                          ? _metricUnitController.text.trim()
                          : _selectedCategory.defaultUnit;

                      widget.onSave(
                        title: title,
                        category: _selectedCategory,
                        stackingRoutine: _stackingController.text.trim(),
                        targetFrequency: _selectedFrequency,
                        targetDurationMinutes: duration,
                        targetMetricValue: metricVal,
                        targetMetricUnit: metricUnit,
                      );
                      Navigator.pop(context);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: Text(
                      isEdit ? 'Save Changes' : 'Create Habit',
                      style: const TextStyle(fontWeight: FontWeight.w700),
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
}
