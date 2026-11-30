import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fire_calculator/models/habit_models.dart';
import 'package:fire_calculator/services/auth_service.dart';
import 'package:fire_calculator/services/habit_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HabitService & Unified User Management Test Suite', () {
    late AuthService authService;
    late HabitService habitService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      authService = AuthService();
      await authService.init();

      habitService = HabitService(authService: authService);
      await habitService.init();
    });

    test('1. Habits section starts completely wiped clean (0 default data)', () {
      expect(habitService.isInitialized, isTrue);
      // Clean slate: 0 habits, 0 check-ins, 0 teams, 0 challenges
      expect(habitService.activeHabits.isEmpty, isTrue);
      expect(habitService.currentCheckIns.isEmpty, isTrue);
      expect(habitService.teams.isEmpty, isTrue);
      expect(habitService.challenges.isEmpty, isTrue);
    });

    test('2. Unified User Management: active user shared between auth and habits', () async {
      await authService.register(
        name: 'Sachin V.',
        email: 'sachin@example.com',
        password: 'password123',
        bio: 'Portfolio & Wealth Planner',
        myWhy: 'Daily discipline compounds wealth and health.',
      );

      expect(authService.isLoggedIn, isTrue);
      expect(habitService.currentUser.name, equals('Sachin V.'));
      expect(habitService.currentUser.email, equals('sachin@example.com'));
      expect(habitService.activeUserId, equals('user_sachin_example_com'));
    });

    test('3. Create custom habits and toggle check-in for active user', () {
      habitService.addHabit(
        title: 'Morning 5km Run',
        category: HabitCategory.run,
        stackingRoutine: 'After I lace my running shoes at 6:30 AM',
        targetDurationMinutes: 30,
        targetMetricValue: 5.0,
        targetMetricUnit: 'km',
      );

      final habits = habitService.activeHabits;
      expect(habits.length, equals(1));
      expect(habits.first.title, equals('Morning 5km Run'));
      expect(habits.first.userId, equals(habitService.activeUserId));

      final today = DateTime.now();
      expect(habitService.isHabitCompletedOn(habits.first.id, today), isFalse);

      habitService.toggleCheckIn(
        habits.first.id,
        metricValue: 5.2,
        notes: 'Paced 5.2 km through the neighborhood!',
      );

      expect(habitService.isHabitCompletedOn(habits.first.id, today), isTrue);
      final checkIn = habitService.getCheckIn(habits.first.id, today);
      expect(checkIn, isNotNull);
      expect(checkIn!.metricValue, equals(5.2));
      expect(checkIn.notes, equals('Paced 5.2 km through the neighborhood!'));

      final streak = habitService.getStreak(habits.first.id);
      expect(streak.isCompletedToday, isTrue);
      expect(streak.currentStreak, equals(1));
    });

    test('4. Detects "never miss twice" recovery condition correctly', () {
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

    test('5. Generates 12-week consistency heatmap with 84 cells', () {
      final heatmap = habitService.getHeatmapData(weeks: 12);
      expect(heatmap.length, equals(84));

      for (final day in heatmap) {
        expect(day.intensity, inInclusiveRange(0, 4));
        expect(day.dateString, matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
      }
    });

    test('6. Group Challenges: Create with selected platform users and log progress', () async {
      // Add members to platform directory
      final memberA = await authService.createDirectoryMember(
        name: 'Aarav Patel',
        email: 'aarav@example.com',
      );
      final memberB = await authService.createDirectoryMember(
        name: 'Priya Sharma',
        email: 'priya@example.com',
      );

      expect(authService.allUsers.any((u) => u.name == 'Aarav Patel'), isTrue);

      // Create group challenge inviting Aarav and Priya
      final challenge = habitService.createGroupChallenge(
        title: '30-Day Yoga & Mobility',
        description: 'Daily 20 mins stretching',
        category: HabitCategory.yoga,
        targetMetric: 30.0,
        metricUnit: 'Days',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
        participantIds: [memberA.id, memberB.id],
      );

      expect(habitService.challenges.length, equals(1));
      expect(challenge.participantIds.contains(memberA.id), isTrue);
      expect(challenge.participantIds.contains(memberB.id), isTrue);
      expect(challenge.participantIds.contains(habitService.activeUserId), isTrue);

      // Log progress
      habitService.logChallengeProgress(challenge.id, 5.0);
      final updated = habitService.challenges.first;
      expect(updated.participantProgress[habitService.activeUserId], equals(5.0));
    });

    test('7. Teams: Create with platform users, post note, and toggle high-fives', () async {
      final peer = await authService.createDirectoryMember(
        name: 'Team Mate',
        email: 'teammate@example.com',
      );

      final team = habitService.createTeam(
        name: 'Sunrise Runners',
        description: 'Morning running squad',
        focusArea: 'Running & Cardio',
        initialMemberIds: [peer.id],
      );

      expect(habitService.teams.length, equals(1));
      expect(team.memberIds.contains(peer.id), isTrue);
      expect(team.memberIds.contains(habitService.activeUserId), isTrue);

      // Post note to team
      habitService.postCustomTeamCheckIn(
        teamId: team.id,
        habitTitle: 'Morning 5k',
        category: HabitCategory.run,
        note: 'Paced 5km at sunrise!',
      );

      expect(habitService.teamCheckIns.length, equals(1));
      final note = habitService.teamCheckIns.first;

      // Toggle high five
      habitService.toggleHighFive(note.id);
      final updatedNote = habitService.teamCheckIns.first;
      expect(updatedNote.highFives.contains(habitService.currentUser.name), isTrue);
    });

    test('8. Reset all habit data leaves habits, check-ins, and teams clean', () async {
      habitService.addHabit(
        title: 'Evening Walk',
        category: HabitCategory.walk,
        stackingRoutine: 'After dinner',
      );
      expect(habitService.activeHabits.isNotEmpty, isTrue);

      await habitService.resetAllData();
      expect(habitService.activeHabits.isEmpty, isTrue);
      expect(habitService.currentCheckIns.isEmpty, isTrue);
      expect(habitService.teams.isEmpty, isTrue);
      expect(habitService.challenges.isEmpty, isTrue);
    });
  });
}
