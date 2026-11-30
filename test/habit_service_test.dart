import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fire_calculator/models/habit_models.dart';
import 'package:fire_calculator/services/habit_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HabitService & Habit Models Test Suite', () {
    late HabitService habitService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      habitService = HabitService();
      await habitService.init();
    });

    test('1. Initializes default habits across categories for demo personas', () {
      expect(habitService.isInitialized, isTrue);
      expect(habitService.activePersonaId, equals('persona_ananya'));

      final habits = habitService.activeHabits;
      expect(habits.length, greaterThanOrEqualTo(5));

      final categories = habits.map((h) => h.category).toSet();
      expect(categories.contains(HabitCategory.run), isTrue);
      expect(categories.contains(HabitCategory.walk), isTrue);
      expect(categories.contains(HabitCategory.gym), isTrue);
      expect(categories.contains(HabitCategory.yoga), isTrue);
      expect(categories.contains(HabitCategory.reading), isTrue);
    });

    test('2. Check-in toggle updates streak and today completion percentage', () {
      final habits = habitService.activeHabits;
      final habit = habits.first;
      final today = DateTime.now();

      expect(habitService.isHabitCompletedOn(habit.id, today), isFalse);
      final initialPct = habitService.getTodayCompletionPercentage();

      // Toggle check-in done
      habitService.toggleCheckIn(habit.id, metricValue: 5.2, notes: 'Great morning run!');
      expect(habitService.isHabitCompletedOn(habit.id, today), isTrue);

      final checkIn = habitService.getCheckIn(habit.id, today);
      expect(checkIn, isNotNull);
      expect(checkIn!.metricValue, equals(5.2));
      expect(checkIn.notes, equals('Great morning run!'));

      final streak = habitService.getStreak(habit.id);
      expect(streak.isCompletedToday, isTrue);
      expect(streak.currentStreak, greaterThanOrEqualTo(1));

      final newPct = habitService.getTodayCompletionPercentage();
      expect(newPct, greaterThan(initialPct));

      // Toggle check-in undone
      habitService.toggleCheckIn(habit.id);
      expect(habitService.isHabitCompletedOn(habit.id, today), isFalse);
    });

    test('3. Detects "never miss twice" recovery condition correctly', () {
      habitService.addHabit(
        title: 'Meditation Habit',
        category: HabitCategory.custom,
        stackingRoutine: 'After I sit on my cushion',
      );

      final newHabit =
          habitService.activeHabits.firstWhere((h) => h.title == 'Meditation Habit');

      // Check-in 2 days ago (so the habit has an active history)
      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
      habitService.toggleCheckIn(newHabit.id, date: twoDaysAgo);

      // Yesterday was missed and today is not done yet -> isAtRisk is true!
      final streak = habitService.getStreak(newHabit.id);
      expect(streak.isAtRisk, isTrue);
      expect(streak.isCompletedToday, isFalse);

      // Completing today cures the at-risk state
      habitService.toggleCheckIn(newHabit.id);
      final streakAfter = habitService.getStreak(newHabit.id);
      expect(streakAfter.isAtRisk, isFalse);
      expect(streakAfter.isCompletedToday, isTrue);
    });

    test('4. Generates 12-week consistency heatmap with 84 cells', () {
      final heatmap = habitService.getHeatmapData(weeks: 12);
      expect(heatmap.length, equals(84));

      for (final day in heatmap) {
        expect(day.intensity, inInclusiveRange(0, 4));
        expect(day.dateString, matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
      }
    });

    test('5. Multi-user persona switching works seamlessly', () {
      expect(habitService.activePersonaId, equals('persona_ananya'));
      expect(habitService.currentProfile.name, equals('Ananya V.'));

      habitService.switchPersona('persona_aarav');
      expect(habitService.activePersonaId, equals('persona_aarav'));
      expect(habitService.currentProfile.name, equals('Aarav Patel'));

      habitService.switchPersona('persona_priya');
      expect(habitService.activePersonaId, equals('persona_priya'));
      expect(habitService.currentProfile.name, equals('Priya Sharma'));
    });

    test('6. Teams: Joining by invite code and high-fives in activity feed', () {
      final teams = habitService.teams;
      expect(teams.isNotEmpty, isTrue);

      final sunriseTeam = teams.firstWhere((t) => t.inviteCode == 'SUNRISE25');
      expect(sunriseTeam.name, equals('Morning Sunrise Club'));

      // Switch to Priya and join Sunrise Club via code
      habitService.switchPersona('persona_priya');
      final joined = habitService.joinTeamByCode('SUNRISE25');
      expect(joined, isTrue);

      final updatedTeam =
          habitService.teams.firstWhere((t) => t.inviteCode == 'SUNRISE25');
      expect(updatedTeam.memberIds.contains('persona_priya'), isTrue);

      // Test High-Fives on tci_2 (where Priya hasn't high-fived yet)
      final checkIns = habitService.teamCheckIns;
      expect(checkIns.isNotEmpty, isTrue);

      final targetCheckIn = checkIns.firstWhere((c) => c.id == 'tci_2');
      final initialCount = targetCheckIn.highFives.length;

      habitService.toggleHighFive(targetCheckIn.id);
      final updatedCheckIn = habitService.teamCheckIns
          .firstWhere((c) => c.id == targetCheckIn.id);
      expect(updatedCheckIn.highFives.length, equals(initialCount + 1));
      expect(updatedCheckIn.highFives.contains('Priya Sharma'), isTrue);

      // Untoggle high-five
      habitService.toggleHighFive(targetCheckIn.id);
      final unToggledCheckIn = habitService.teamCheckIns
          .firstWhere((c) => c.id == targetCheckIn.id);
      expect(unToggledCheckIn.highFives.length, equals(initialCount));
      expect(unToggledCheckIn.highFives.contains('Priya Sharma'), isFalse);
    });

    test('7. Challenges: Join challenge and log progress', () {
      final challenges = habitService.challenges;
      expect(challenges.isNotEmpty, isTrue);

      final yogaChallenge =
          challenges.firstWhere((c) => c.id == 'ch_yoga_30');
      final initialProgress =
          yogaChallenge.participantProgress['persona_ananya'] ?? 0.0;

      habitService.logChallengeProgress('ch_yoga_30', 2.0);
      final updatedChallenge = habitService.challenges
          .firstWhere((c) => c.id == 'ch_yoga_30');

      expect(updatedChallenge.participantProgress['persona_ananya'],
          equals(initialProgress + 2.0));
    });

    test('8. Profile update, JSON export, and data reset', () async {
      habitService.updateProfile(
        name: 'Ananya Champion',
        bio: 'Runner & Avid Reader',
        myWhy: 'Every morning run builds mental grit.',
      );

      expect(habitService.currentProfile.name, equals('Ananya Champion'));
      expect(habitService.currentProfile.myWhy,
          equals('Every morning run builds mental grit.'));

      // Export JSON
      final exportedJson = habitService.exportDataJson();
      expect(exportedJson, contains('activePersonaId'));
      expect(exportedJson, contains('habits'));
      expect(exportedJson, contains('checkIns'));

      // Reset
      await habitService.resetAllData();
      expect(habitService.activePersonaId, equals('persona_ananya'));
      expect(habitService.currentProfile.name, equals('Ananya V.'));
    });
  });
}
