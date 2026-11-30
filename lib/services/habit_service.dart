import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit_models.dart';

class HabitService extends ChangeNotifier {
  static const String _keyHabits = 'goodhabits_habits_v1';
  static const String _keyCheckIns = 'goodhabits_checkins_v1';
  static const String _keyTeams = 'goodhabits_teams_v1';
  static const String _keyTeamCheckIns = 'goodhabits_team_checkins_v1';
  static const String _keyChallenges = 'goodhabits_challenges_v1';
  static const String _keyActivePersonaId = 'goodhabits_active_persona_id';
  static const String _keyProfiles = 'goodhabits_profiles_v1';

  // Demo Personas for immediate multi-user testing
  static final List<HabitUserProfile> demoPersonas = [
    HabitUserProfile(
      id: 'persona_ananya',
      name: 'Ananya V.',
      email: 'ananya@aananya.in',
      bio: 'Marathon runner, reader, and mindfulness practitioner.',
      myWhy:
          'Building quiet physical endurance, calm mental clarity, and daily reading consistency.',
      avatarInitials: 'AV',
      joinedAt: DateTime(2025, 1, 1),
    ),
    HabitUserProfile(
      id: 'persona_aarav',
      name: 'Aarav Patel',
      email: 'aarav@aananya.in',
      bio: 'Functional strength, yoga mobility & daily movement enthusiast.',
      myWhy:
          'To cultivate physical resilience, injury-free joints, and focused energy every morning.',
      avatarInitials: 'AP',
      joinedAt: DateTime(2025, 2, 10),
    ),
    HabitUserProfile(
      id: 'persona_priya',
      name: 'Priya Sharma',
      email: 'priya@aananya.in',
      bio: '10k steps walker, avid non-fiction reader & meditation lover.',
      myWhy:
          'Compound interest applies to habits: showing up for 20 mindful minutes every single day.',
      avatarInitials: 'PS',
      joinedAt: DateTime(2025, 3, 5),
    ),
  ];

  List<Habit> _habits = [];
  List<HabitCheckIn> _checkIns = [];
  List<Team> _teams = [];
  List<TeamCheckIn> _teamCheckIns = [];
  List<HabitChallenge> _challenges = [];
  final Map<String, HabitUserProfile> _profiles = {};
  String _activePersonaId = 'persona_ananya';
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  String get activePersonaId => _activePersonaId;
  HabitUserProfile get currentProfile =>
      _profiles[_activePersonaId] ?? demoPersonas.first;
  List<HabitUserProfile> get allPersonas => demoPersonas;

  List<Habit> get activeHabits => _habits
      .where((h) => !h.archived && h.userId == _activePersonaId)
      .toList();

  List<HabitCheckIn> get currentCheckIns =>
      _checkIns.where((c) => c.userId == _activePersonaId).toList();

  List<Team> get teams => List.unmodifiable(_teams);
  List<TeamCheckIn> get teamCheckIns => List.unmodifiable(_teamCheckIns);
  List<HabitChallenge> get challenges => List.unmodifiable(_challenges);

  HabitService() {
    init();
  }

  static String formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    _activePersonaId = prefs.getString(_keyActivePersonaId) ?? 'persona_ananya';

    // Profiles map
    for (final p in demoPersonas) {
      _profiles[p.id] = p;
    }
    final storedProfilesJson = prefs.getStringList(_keyProfiles);
    if (storedProfilesJson != null && storedProfilesJson.isNotEmpty) {
      for (final str in storedProfilesJson) {
        try {
          final p = HabitUserProfile.fromMap(
              jsonDecode(str) as Map<String, dynamic>);
          _profiles[p.id] = p;
        } catch (_) {}
      }
    }

    // Load Habits
    final storedHabits = prefs.getStringList(_keyHabits);
    if (storedHabits != null && storedHabits.isNotEmpty) {
      _habits = storedHabits
          .map((s) => Habit.fromMap(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } else {
      _seedDefaultHabits();
    }

    // Load CheckIns
    final storedCheckIns = prefs.getStringList(_keyCheckIns);
    if (storedCheckIns != null && storedCheckIns.isNotEmpty) {
      _checkIns = storedCheckIns
          .map((s) => HabitCheckIn.fromMap(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } else {
      _seedDefaultCheckIns();
    }

    // Load Teams
    final storedTeams = prefs.getStringList(_keyTeams);
    if (storedTeams != null && storedTeams.isNotEmpty) {
      _teams = storedTeams
          .map((s) => Team.fromMap(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } else {
      _seedDefaultTeams();
    }

    // Load Team CheckIns
    final storedTeamCheckIns = prefs.getStringList(_keyTeamCheckIns);
    if (storedTeamCheckIns != null && storedTeamCheckIns.isNotEmpty) {
      _teamCheckIns = storedTeamCheckIns
          .map((s) =>
              TeamCheckIn.fromMap(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } else {
      _seedDefaultTeamCheckIns();
    }

    // Load Challenges
    final storedChallenges = prefs.getStringList(_keyChallenges);
    if (storedChallenges != null && storedChallenges.isNotEmpty) {
      _challenges = storedChallenges
          .map((s) =>
              HabitChallenge.fromMap(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } else {
      _seedDefaultChallenges();
    }

    _isInitialized = true;
    notifyListeners();
  }

  void switchPersona(String personaId) {
    if (_profiles.containsKey(personaId)) {
      _activePersonaId = personaId;
      _saveActivePersona();
      notifyListeners();
    }
  }

  void syncWithAuthUser({required String name, required String email}) {
    if (email.isEmpty) return;
    final userId = 'user_${email.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';
    if (!_profiles.containsKey(userId)) {
      final initials = name.trim().isNotEmpty
          ? name
              .trim()
              .split(' ')
              .map((w) => w.isNotEmpty ? w[0] : '')
              .take(2)
              .join()
              .toUpperCase()
          : 'U';
      _profiles[userId] = HabitUserProfile(
        id: userId,
        name: name.isNotEmpty ? name : 'User',
        email: email,
        bio: 'Living with intention and building consistent daily habits.',
        myWhy:
            'Small atomic habits compound into extraordinary life-long results.',
        avatarInitials: initials.isEmpty ? 'U' : initials,
        joinedAt: DateTime.now(),
      );
      // Give initial habits if empty
      _seedHabitsForUser(userId);
    }
    _activePersonaId = userId;
    _saveProfiles();
    _saveActivePersona();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Check-In and Streak Logic
  // ---------------------------------------------------------------------------

  bool isHabitCompletedOn(String habitId, DateTime date) {
    final ds = formatDate(date);
    return _checkIns.any((c) =>
        c.habitId == habitId &&
        c.userId == _activePersonaId &&
        c.dateString == ds &&
        c.completed);
  }

  HabitCheckIn? getCheckIn(String habitId, DateTime date) {
    final ds = formatDate(date);
    final idx = _checkIns.indexWhere((c) =>
        c.habitId == habitId &&
        c.userId == _activePersonaId &&
        c.dateString == ds);
    return idx != -1 ? _checkIns[idx] : null;
  }

  void toggleCheckIn(String habitId,
      {DateTime? date, double? metricValue, String? notes}) {
    final targetDate = date ?? DateTime.now();
    final ds = formatDate(targetDate);

    final existingIndex = _checkIns.indexWhere((c) =>
        c.habitId == habitId &&
        c.userId == _activePersonaId &&
        c.dateString == ds);

    if (existingIndex != -1) {
      final existing = _checkIns[existingIndex];
      if (existing.completed) {
        _checkIns.removeAt(existingIndex);
      } else {
        _checkIns[existingIndex] = HabitCheckIn(
          id: existing.id,
          habitId: habitId,
          userId: _activePersonaId,
          dateString: ds,
          completed: true,
          metricValue: metricValue ?? existing.metricValue,
          metricUnit: existing.metricUnit,
          notes: notes ?? existing.notes,
          completedAt: DateTime.now(),
        );
      }
    } else {
      final habit = _habits.firstWhere((h) => h.id == habitId);
      final newCheckIn = HabitCheckIn(
        id: 'chk_${DateTime.now().millisecondsSinceEpoch}_$habitId',
        habitId: habitId,
        userId: _activePersonaId,
        dateString: ds,
        completed: true,
        metricValue: metricValue ?? habit.targetMetricValue,
        metricUnit: habit.targetMetricUnit ?? habit.category.defaultUnit,
        notes: notes,
        completedAt: DateTime.now(),
      );
      _checkIns.add(newCheckIn);

      // Auto-post to team feed if member of any team
      _maybeAutoPostTeamCheckIn(habit, notes, metricValue);
    }

    _saveCheckIns();
    notifyListeners();
  }

  void _maybeAutoPostTeamCheckIn(
      Habit habit, String? notes, double? metricVal) {
    final myTeams =
        _teams.where((t) => t.memberIds.contains(_activePersonaId)).toList();
    if (myTeams.isEmpty) return;

    final profile = currentProfile;
    final metricStr = metricVal != null
        ? ' ($metricVal ${habit.targetMetricUnit ?? habit.category.defaultUnit})'
        : '';
    final noteText = notes != null && notes.isNotEmpty
        ? notes
        : 'Completed ${habit.title}$metricStr!';

    for (final team in myTeams) {
      _teamCheckIns.insert(
        0,
        TeamCheckIn(
          id: 'tci_${DateTime.now().millisecondsSinceEpoch}_${team.id}',
          teamId: team.id,
          userId: profile.id,
          userName: profile.name,
          habitTitle: habit.title,
          category: habit.category,
          note: noteText,
          timestamp: DateTime.now(),
          highFives: [],
        ),
      );
    }
    _saveTeamCheckIns();
  }

  HabitStreak getStreak(String habitId) {
    final userCheckIns = _checkIns
        .where((c) =>
            c.habitId == habitId &&
            c.userId == _activePersonaId &&
            c.completed)
        .toList();

    if (userCheckIns.isEmpty) {
      return const HabitStreak(
        currentStreak: 0,
        bestStreak: 0,
        totalCheckIns: 0,
        isCompletedToday: false,
        isAtRisk: false,
      );
    }

    final datesSet = userCheckIns.map((c) => c.dateString).toSet();
    final today = DateTime.now();
    final todayStr = formatDate(today);
    final yesterday = today.subtract(const Duration(days: 1));
    final yesterdayStr = formatDate(yesterday);

    final bool completedToday = datesSet.contains(todayStr);
    final bool completedYesterday = datesSet.contains(yesterdayStr);

    // "Never miss twice" nudge: Yesterday was missed AND today is not yet done!
    final bool isAtRisk = !completedToday && !completedYesterday;

    // Calculate current streak
    int currentStreak = 0;
    DateTime cursor = completedToday ? today : yesterday;
    while (datesSet.contains(formatDate(cursor))) {
      currentStreak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    // Calculate best streak
    final sortedDates = datesSet.map((s) => DateTime.parse(s)).toList()
      ..sort();
    int bestStreak = 0;
    int tempStreak = 0;
    DateTime? prevDate;

    for (final d in sortedDates) {
      if (prevDate == null) {
        tempStreak = 1;
      } else {
        final diff = d.difference(prevDate).inDays;
        if (diff == 1) {
          tempStreak++;
        } else if (diff > 1) {
          tempStreak = 1;
        }
      }
      bestStreak = max(bestStreak, tempStreak);
      prevDate = d;
    }

    return HabitStreak(
      currentStreak: currentStreak,
      bestStreak: max(bestStreak, currentStreak),
      totalCheckIns: userCheckIns.length,
      isCompletedToday: completedToday,
      isAtRisk: isAtRisk,
    );
  }

  // ---------------------------------------------------------------------------
  // Today's Stats & Zen Mode Helper
  // ---------------------------------------------------------------------------

  List<Habit> getRemainingHabitsToday() {
    final today = DateTime.now();
    return activeHabits
        .where((h) => !isHabitCompletedOn(h.id, today))
        .toList();
  }

  List<Habit> getCompletedHabitsToday() {
    final today = DateTime.now();
    return activeHabits
        .where((h) => isHabitCompletedOn(h.id, today))
        .toList();
  }

  double getTodayCompletionPercentage() {
    final total = activeHabits.length;
    if (total == 0) return 0.0;
    final done = getCompletedHabitsToday().length;
    return done / total;
  }

  // ---------------------------------------------------------------------------
  // Consistency Heatmap (12 Weeks / 84 Days)
  // ---------------------------------------------------------------------------

  List<ConsistencyDay> getHeatmapData({int weeks = 12}) {
    final daysCount = weeks * 7;
    final today = DateTime.now();
    final todayNormalized = DateTime(today.year, today.month, today.day);

    // Compute start date aligned with Monday
    final startDay =
        todayNormalized.subtract(Duration(days: daysCount - 1));

    final totalHabits = max(1, activeHabits.length);
    final days = <ConsistencyDay>[];

    for (int i = 0; i < daysCount; i++) {
      final date = startDay.add(Duration(days: i));
      final ds = formatDate(date);

      final completedOnDate = activeHabits
          .where((h) => _checkIns.any((c) =>
              c.habitId == h.id &&
              c.userId == _activePersonaId &&
              c.dateString == ds &&
              c.completed))
          .length;

      int intensity = 0;
      if (completedOnDate > 0) {
        final ratio = completedOnDate / totalHabits;
        if (ratio >= 0.8) {
          intensity = 4;
        } else if (ratio >= 0.5) {
          intensity = 3;
        } else if (ratio >= 0.25) {
          intensity = 2;
        } else {
          intensity = 1;
        }
      }

      days.add(ConsistencyDay(
        date: date,
        dateString: ds,
        completedCount: completedOnDate,
        totalHabits: totalHabits,
        intensity: intensity,
      ));
    }

    return days;
  }

  // ---------------------------------------------------------------------------
  // Habit Management (CRUD)
  // ---------------------------------------------------------------------------

  void addHabit({
    required String title,
    required HabitCategory category,
    required String stackingRoutine,
    String targetFrequency = 'Daily',
    int targetDurationMinutes = 20,
    double? targetMetricValue,
    String? targetMetricUnit,
  }) {
    final newHabit = Habit(
      id: 'h_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      category: category,
      stackingRoutine: stackingRoutine.trim(),
      targetFrequency: targetFrequency,
      targetDurationMinutes: targetDurationMinutes,
      targetMetricValue: targetMetricValue,
      targetMetricUnit: targetMetricUnit ?? category.defaultUnit,
      createdAt: DateTime.now(),
      userId: _activePersonaId,
    );
    _habits.add(newHabit);
    _saveHabits();
    notifyListeners();
  }

  void updateHabit(Habit habit) {
    final idx = _habits.indexWhere((h) => h.id == habit.id);
    if (idx != -1) {
      _habits[idx] = habit;
      _saveHabits();
      notifyListeners();
    }
  }

  void archiveHabit(String habitId) {
    final idx = _habits.indexWhere((h) => h.id == habitId);
    if (idx != -1) {
      _habits[idx] = _habits[idx].copyWith(archived: true);
      _saveHabits();
      notifyListeners();
    }
  }

  void deleteHabit(String habitId) {
    _habits.removeWhere((h) => h.id == habitId);
    _checkIns.removeWhere((c) => c.habitId == habitId);
    _saveHabits();
    _saveCheckIns();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Teams & Social Feed
  // ---------------------------------------------------------------------------

  bool joinTeamByCode(String code) {
    final cleanCode = code.trim().toUpperCase();
    final idx = _teams.indexWhere(
        (t) => t.inviteCode.toUpperCase() == cleanCode);
    if (idx == -1) return false;

    final team = _teams[idx];
    if (!team.memberIds.contains(_activePersonaId)) {
      final updatedMembers = List<String>.from(team.memberIds)
        ..add(_activePersonaId);
      _teams[idx] = Team(
        id: team.id,
        name: team.name,
        description: team.description,
        focusArea: team.focusArea,
        inviteCode: team.inviteCode,
        memberIds: updatedMembers,
        createdBy: team.createdBy,
        createdAt: team.createdAt,
      );
      _saveTeams();
      notifyListeners();
    }
    return true;
  }

  Team createTeam({
    required String name,
    required String description,
    required String focusArea,
  }) {
    final randomCode =
        '${name.replaceAll(RegExp(r'[^a-zA-Z]'), '').takeChars(4).toUpperCase()}${Random().nextInt(900) + 100}';
    final newTeam = Team(
      id: 'team_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      description: description.trim(),
      focusArea: focusArea,
      inviteCode: randomCode,
      memberIds: [_activePersonaId],
      createdBy: _activePersonaId,
      createdAt: DateTime.now(),
    );
    _teams.add(newTeam);
    _saveTeams();
    notifyListeners();
    return newTeam;
  }

  void postCustomTeamCheckIn({
    required String teamId,
    required String habitTitle,
    required HabitCategory category,
    required String note,
  }) {
    final profile = currentProfile;
    final checkIn = TeamCheckIn(
      id: 'tci_${DateTime.now().millisecondsSinceEpoch}',
      teamId: teamId,
      userId: profile.id,
      userName: profile.name,
      habitTitle: habitTitle,
      category: category,
      note: note,
      timestamp: DateTime.now(),
      highFives: [],
    );
    _teamCheckIns.insert(0, checkIn);
    _saveTeamCheckIns();
    notifyListeners();
  }

  void toggleHighFive(String checkInId) {
    final idx = _teamCheckIns.indexWhere((c) => c.id == checkInId);
    if (idx == -1) return;

    final checkIn = _teamCheckIns[idx];
    final profile = currentProfile;
    final currentHighFives = List<String>.from(checkIn.highFives);

    if (currentHighFives.contains(profile.name)) {
      currentHighFives.remove(profile.name);
    } else {
      currentHighFives.add(profile.name);
    }

    _teamCheckIns[idx] = checkIn.copyWith(highFives: currentHighFives);
    _saveTeamCheckIns();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Challenges
  // ---------------------------------------------------------------------------

  void joinChallenge(String challengeId) {
    final idx = _challenges.indexWhere((c) => c.id == challengeId);
    if (idx == -1) return;

    final ch = _challenges[idx];
    if (!ch.participantIds.contains(_activePersonaId)) {
      final updatedParticipants = List<String>.from(ch.participantIds)
        ..add(_activePersonaId);
      final updatedProgress = Map<String, double>.from(ch.participantProgress);
      updatedProgress[_activePersonaId] = 0.0;

      _challenges[idx] = ch.copyWith(
        participantIds: updatedParticipants,
        participantProgress: updatedProgress,
      );
      _saveChallenges();
      notifyListeners();
    }
  }

  void logChallengeProgress(String challengeId, double delta) {
    final idx = _challenges.indexWhere((c) => c.id == challengeId);
    if (idx == -1) return;

    final ch = _challenges[idx];
    final updatedProgress = Map<String, double>.from(ch.participantProgress);
    final current = updatedProgress[_activePersonaId] ?? 0.0;
    updatedProgress[_activePersonaId] =
        min(ch.targetMetric, current + delta);

    _challenges[idx] = ch.copyWith(
      participantProgress: updatedProgress,
    );
    _saveChallenges();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Profile, Motivation & Settings
  // ---------------------------------------------------------------------------

  void updateProfile({
    required String name,
    required String bio,
    required String myWhy,
  }) {
    final p = currentProfile;
    final initials = name.trim().isNotEmpty
        ? name
            .trim()
            .split(' ')
            .map((w) => w.isNotEmpty ? w[0] : '')
            .take(2)
            .join()
            .toUpperCase()
        : 'U';
    _profiles[_activePersonaId] = p.copyWith(
      name: name.trim(),
      bio: bio.trim(),
      myWhy: myWhy.trim(),
      avatarInitials: initials,
    );
    _saveProfiles();
    notifyListeners();
  }

  String exportDataJson() {
    final data = {
      'exportedAt': DateTime.now().toIso8601String(),
      'activePersonaId': _activePersonaId,
      'habits': _habits.map((h) => h.toMap()).toList(),
      'checkIns': _checkIns.map((c) => c.toMap()).toList(),
      'teams': _teams.map((t) => t.toMap()).toList(),
      'challenges': _challenges.map((c) => c.toMap()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<void> resetAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyHabits);
    await prefs.remove(_keyCheckIns);
    await prefs.remove(_keyTeams);
    await prefs.remove(_keyTeamCheckIns);
    await prefs.remove(_keyChallenges);
    await prefs.remove(_keyProfiles);

    _habits.clear();
    _checkIns.clear();
    _teams.clear();
    _teamCheckIns.clear();
    _challenges.clear();
    _profiles.clear();

    for (final p in demoPersonas) {
      _profiles[p.id] = p;
    }
    _activePersonaId = 'persona_ananya';

    _seedDefaultHabits();
    _seedDefaultCheckIns();
    _seedDefaultTeams();
    _seedDefaultTeamCheckIns();
    _seedDefaultChallenges();

    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Seed Defaults
  // ---------------------------------------------------------------------------

  void _seedDefaultHabits() {
    _seedHabitsForUser('persona_ananya');
    _seedHabitsForUser('persona_aarav');
    _seedHabitsForUser('persona_priya');
    _saveHabits();
  }

  void _seedHabitsForUser(String userId) {
    _habits.addAll([
      Habit(
        id: 'h_run_$userId',
        title: 'Morning 5km Run',
        category: HabitCategory.run,
        stackingRoutine: 'After I lace my running shoes at 6:30 AM',
        targetFrequency: 'Daily',
        targetDurationMinutes: 30,
        targetMetricValue: 5.0,
        targetMetricUnit: 'km',
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        userId: userId,
      ),
      Habit(
        id: 'h_walk_$userId',
        title: 'Post-Lunch 10k Steps Walk',
        category: HabitCategory.walk,
        stackingRoutine: 'After I complete lunch at 1:30 PM',
        targetFrequency: 'Daily',
        targetDurationMinutes: 40,
        targetMetricValue: 10000,
        targetMetricUnit: 'steps',
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        userId: userId,
      ),
      Habit(
        id: 'h_gym_$userId',
        title: 'Strength & Core Gym Session',
        category: HabitCategory.gym,
        stackingRoutine: 'After I close my work laptop at 6:00 PM',
        targetFrequency: 'Weekdays',
        targetDurationMinutes: 45,
        targetMetricValue: 45,
        targetMetricUnit: 'min',
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        userId: userId,
      ),
      Habit(
        id: 'h_yoga_$userId',
        title: 'Vinyasa Yoga & Breathwork',
        category: HabitCategory.yoga,
        stackingRoutine: 'After I roll out my yoga mat upon waking',
        targetFrequency: 'Daily',
        targetDurationMinutes: 25,
        targetMetricValue: 25,
        targetMetricUnit: 'min',
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        userId: userId,
      ),
      Habit(
        id: 'h_read_$userId',
        title: 'Read 20 Pages of a Book',
        category: HabitCategory.reading,
        stackingRoutine: 'After I brew my evening herbal tea at 9:00 PM',
        targetFrequency: 'Daily',
        targetDurationMinutes: 30,
        targetMetricValue: 20.0,
        targetMetricUnit: 'pages',
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        userId: userId,
      ),
    ]);
  }

  void _seedDefaultCheckIns() {
    final today = DateTime.now();
    // Pre-populate realistic consistency history over past 30 days for Ananya
    for (int i = 1; i <= 30; i++) {
      final date = today.subtract(Duration(days: i));
      final ds = formatDate(date);

      // Give realistic streaks: most days done, occasional misses to illustrate "never miss twice"
      if (i % 7 != 0) {
        _checkIns.add(HabitCheckIn(
          id: 'ci_run_$i',
          habitId: 'h_run_persona_ananya',
          userId: 'persona_ananya',
          dateString: ds,
          completed: true,
          metricValue: 5.0,
          metricUnit: 'km',
          completedAt: date,
        ));
      }
      if (i % 5 != 0) {
        _checkIns.add(HabitCheckIn(
          id: 'ci_read_$i',
          habitId: 'h_read_persona_ananya',
          userId: 'persona_ananya',
          dateString: ds,
          completed: true,
          metricValue: 20.0,
          metricUnit: 'pages',
          completedAt: date,
        ));
      }
      if (i % 3 != 0) {
        _checkIns.add(HabitCheckIn(
          id: 'ci_yoga_$i',
          habitId: 'h_yoga_persona_ananya',
          userId: 'persona_ananya',
          dateString: ds,
          completed: true,
          metricValue: 25.0,
          metricUnit: 'min',
          completedAt: date,
        ));
      }
    }
    _saveCheckIns();
  }

  void _seedDefaultTeams() {
    _teams = [
      Team(
        id: 'team_sunrise',
        name: 'Morning Sunrise Club',
        description:
            'Early risers committed to sunrise running, brisk walking, and morning movement.',
        focusArea: 'Running & Cardio',
        inviteCode: 'SUNRISE25',
        memberIds: ['persona_ananya', 'persona_aarav'],
        createdBy: 'persona_ananya',
        createdAt: DateTime.now().subtract(const Duration(days: 45)),
      ),
      Team(
        id: 'team_zenfit',
        name: 'Mind, Body & Strength',
        description:
            'A calm accountability space balancing heavy strength training with daily mobility and yoga.',
        focusArea: 'Yoga & Gym',
        inviteCode: 'ZENFIT',
        memberIds: ['persona_ananya', 'persona_aarav', 'persona_priya'],
        createdBy: 'persona_aarav',
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      Team(
        id: 'team_readers',
        name: 'Curious Minds Reading Society',
        description:
            'Daily reading accountability. 20 pages a day adds up to 30+ life-changing books a year.',
        focusArea: 'Reading & Knowledge',
        inviteCode: 'READMORE',
        memberIds: ['persona_ananya', 'persona_priya'],
        createdBy: 'persona_priya',
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
      ),
    ];
    _saveTeams();
  }

  void _seedDefaultTeamCheckIns() {
    final now = DateTime.now();
    _teamCheckIns = [
      TeamCheckIn(
        id: 'tci_1',
        teamId: 'team_sunrise',
        userId: 'persona_ananya',
        userName: 'Ananya V.',
        habitTitle: 'Morning 5km Run',
        category: HabitCategory.run,
        note: 'Paced 5.2 km through the neighborhood at 6:30 AM! Fresh crisp morning air 🏃‍♀️',
        timestamp: now.subtract(const Duration(hours: 3)),
        highFives: ['Aarav Patel', 'Priya Sharma'],
      ),
      TeamCheckIn(
        id: 'tci_2',
        teamId: 'team_zenfit',
        userId: 'persona_aarav',
        userName: 'Aarav Patel',
        habitTitle: 'Strength & Core Gym Session',
        category: HabitCategory.gym,
        note: 'Completed heavy deadlifts and 15 mins mobility work. Feeling energized! 🏋️‍♂️',
        timestamp: now.subtract(const Duration(hours: 5)),
        highFives: ['Ananya V.'],
      ),
      TeamCheckIn(
        id: 'tci_3',
        teamId: 'team_readers',
        userId: 'persona_priya',
        userName: 'Priya Sharma',
        habitTitle: 'Read 20 Pages of a Book',
        category: HabitCategory.reading,
        note: 'Finished Chapter 4 of Atomic Habits. "You do not rise to the level of your goals, you fall to the level of your systems." 📖',
        timestamp: now.subtract(const Duration(hours: 7)),
        highFives: ['Ananya V.', 'Aarav Patel'],
      ),
    ];
    _saveTeamCheckIns();
  }

  void _seedDefaultChallenges() {
    final now = DateTime.now();
    _challenges = [
      HabitChallenge(
        id: 'ch_yoga_30',
        title: '30-Day Yoga & Mobility Challenge',
        description:
            'Commit to 20+ minutes of daily stretching, breathwork, and asanas for supple joints and mental calm.',
        category: HabitCategory.yoga,
        startDate: now.subtract(const Duration(days: 14)),
        endDate: now.add(const Duration(days: 16)),
        targetMetric: 30.0,
        metricUnit: 'Days',
        participantIds: ['persona_ananya', 'persona_aarav', 'persona_priya'],
        participantProgress: {
          'persona_ananya': 12.0,
          'persona_aarav': 14.0,
          'persona_priya': 13.0,
        },
      ),
      HabitChallenge(
        id: 'ch_100k_run_walk',
        title: '100km Monthly Walk & Run Challenge',
        description:
            'Accumulate 100 kilometers of forward outdoor movement this month through running and brisk walking.',
        category: HabitCategory.run,
        startDate: DateTime(now.year, now.month, 1),
        endDate: DateTime(now.year, now.month + 1, 0),
        targetMetric: 100.0,
        metricUnit: 'km',
        participantIds: ['persona_ananya', 'persona_aarav', 'persona_priya'],
        participantProgress: {
          'persona_ananya': 64.5,
          'persona_aarav': 48.0,
          'persona_priya': 72.0,
        },
      ),
      HabitChallenge(
        id: 'ch_reading_books',
        title: 'Daily Deep Reading Quest',
        description:
            'Read 20 pages every single day without phone notifications. Track pages read toward the 600-page monthly summit.',
        category: HabitCategory.reading,
        startDate: DateTime(now.year, now.month, 1),
        endDate: DateTime(now.year, now.month + 1, 0),
        targetMetric: 600.0,
        metricUnit: 'Pages',
        participantIds: ['persona_ananya', 'persona_priya'],
        participantProgress: {
          'persona_ananya': 380.0,
          'persona_priya': 440.0,
        },
      ),
    ];
    _saveChallenges();
  }

  // ---------------------------------------------------------------------------
  // Persistence Helpers
  // ---------------------------------------------------------------------------

  Future<void> _saveHabits() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _keyHabits, _habits.map((h) => jsonEncode(h.toMap())).toList());
  }

  Future<void> _saveCheckIns() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _keyCheckIns, _checkIns.map((c) => jsonEncode(c.toMap())).toList());
  }

  Future<void> _saveTeams() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _keyTeams, _teams.map((t) => jsonEncode(t.toMap())).toList());
  }

  Future<void> _saveTeamCheckIns() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyTeamCheckIns,
        _teamCheckIns.map((c) => jsonEncode(c.toMap())).toList());
  }

  Future<void> _saveChallenges() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyChallenges,
        _challenges.map((c) => jsonEncode(c.toMap())).toList());
  }

  Future<void> _saveProfiles() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyProfiles,
        _profiles.values.map((p) => jsonEncode(p.toMap())).toList());
  }

  Future<void> _saveActivePersona() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyActivePersonaId, _activePersonaId);
  }
}

extension _StringExt on String {
  String takeChars(int n) => length <= n ? this : substring(0, n);
}
