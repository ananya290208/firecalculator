import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/supabase_config.dart';
import '../models/habit_models.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

class HabitService extends ChangeNotifier {
  static const String _keyHabits = 'goodhabits_habits_v2';
  static const String _keyCheckIns = 'goodhabits_checkins_v2';
  static const String _keyTeams = 'goodhabits_teams_v2';
  static const String _keyTeamCheckIns = 'goodhabits_team_checkins_v2';
  static const String _keyChallenges = 'goodhabits_challenges_v2';

  // Legacy keys to wipe clean
  static const List<String> _legacyKeysToWipe = [
    'goodhabits_habits_v1',
    'goodhabits_checkins_v1',
    'goodhabits_teams_v1',
    'goodhabits_team_checkins_v1',
    'goodhabits_challenges_v1',
    'goodhabits_profiles_v1',
    'goodhabits_active_persona_id',
  ];

  final AuthService? authService;

  List<Habit> _habits = [];
  List<HabitCheckIn> _checkIns = [];
  List<Team> _teams = [];
  List<TeamCheckIn> _teamCheckIns = [];
  List<HabitChallenge> _challenges = [];
  bool _isInitialized = false;
  bool _isSyncing = false;
  String? _lastSyncedCloudUid;

  bool get isInitialized => _isInitialized;
  bool get isSyncing => _isSyncing;
  bool get isCloudActive =>
      SupabaseConfig.client?.auth.currentUser != null &&
      authService?.isCloudAuthenticated == true;

  String get activeUserId =>
      authService?.currentUserId ?? 'user_default';

  AppUser get currentUser =>
      authService?.currentUser ??
      AppUser(
        id: activeUserId,
        name: authService?.userName.isNotEmpty == true
            ? authService!.userName
            : 'Default User',
        email: authService?.userEmail ?? '',
        avatarInitials: AppUser.computeInitials(
            authService?.userName ?? 'Default User'),
        registeredAt: DateTime.now(),
      );

  List<Habit> get activeHabits =>
      _habits.where((h) => !h.archived && h.userId == activeUserId).toList();

  List<HabitCheckIn> get currentCheckIns =>
      _checkIns.where((c) => c.userId == activeUserId).toList();

  List<Team> get teams => List.unmodifiable(_teams);
  List<TeamCheckIn> get teamCheckIns => List.unmodifiable(_teamCheckIns);
  List<HabitChallenge> get challenges => List.unmodifiable(_challenges);

  HabitService({this.authService}) {
    authService?.addListener(_onAuthChanged);
    init();
  }

  void _onAuthChanged() {
    final cloudUid = SupabaseConfig.client?.auth.currentUser?.id;
    if (isCloudActive && cloudUid != null && cloudUid != _lastSyncedCloudUid) {
      syncFromCloud();
    } else if (!isCloudActive) {
      _lastSyncedCloudUid = null;
    }
    notifyListeners();
  }

  static String formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Wipe out all legacy demo/mock data
    for (final legacyKey in _legacyKeysToWipe) {
      if (prefs.containsKey(legacyKey)) {
        await prefs.remove(legacyKey);
      }
    }

    // 2. Load Real Habits (starts completely empty if new)
    final storedHabits = prefs.getStringList(_keyHabits);
    if (storedHabits != null && storedHabits.isNotEmpty) {
      _habits = storedHabits
          .map((s) => Habit.fromMap(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } else {
      _habits = [];
    }

    // 3. Load CheckIns
    final storedCheckIns = prefs.getStringList(_keyCheckIns);
    if (storedCheckIns != null && storedCheckIns.isNotEmpty) {
      _checkIns = storedCheckIns
          .map((s) => HabitCheckIn.fromMap(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } else {
      _checkIns = [];
    }

    // 4. Load Teams
    final storedTeams = prefs.getStringList(_keyTeams);
    if (storedTeams != null && storedTeams.isNotEmpty) {
      _teams = storedTeams
          .map((s) => Team.fromMap(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } else {
      _teams = [];
    }

    // 5. Load Team CheckIns
    final storedTeamCheckIns = prefs.getStringList(_keyTeamCheckIns);
    if (storedTeamCheckIns != null && storedTeamCheckIns.isNotEmpty) {
      _teamCheckIns = storedTeamCheckIns
          .map((s) =>
              TeamCheckIn.fromMap(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } else {
      _teamCheckIns = [];
    }

    // 6. Load Challenges
    final storedChallenges = prefs.getStringList(_keyChallenges);
    if (storedChallenges != null && storedChallenges.isNotEmpty) {
      _challenges = storedChallenges
          .map((s) =>
              HabitChallenge.fromMap(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } else {
      _challenges = [];
    }

    _isInitialized = true;
    notifyListeners();

    if (isCloudActive) {
      await syncFromCloud();
    }
  }

  /// Pulls the user's habits/check-ins plus shared multi-user teams,
  /// accountability feed, and group challenges from Supabase.
  Future<void> syncFromCloud() async {
    final supabase = SupabaseConfig.client;
    final uid = supabase?.auth.currentUser?.id;
    if (supabase == null || uid == null || !isCloudActive) return;

    _isSyncing = true;
    _lastSyncedCloudUid = uid;
    notifyListeners();

    try {
      await authService?.refreshDirectory();

      // 1. Personal habits
      final habitRows = await supabase
          .from('habits')
          .select()
          .eq('user_id', uid)
          .order('created_at', ascending: true);

      final cloudHabits = habitRows.map<Habit>((r) {
        final row = Map<String, dynamic>.from(r);
        return Habit(
          id: row['id'] as String,
          title: row['title'] as String? ?? 'Habit',
          category: HabitCategory.values.firstWhere(
            (c) => c.name == (row['category'] as String?),
            orElse: () => HabitCategory.custom,
          ),
          stackingRoutine: row['stacking_routine'] as String? ?? '',
          targetFrequency: row['target_frequency'] as String? ?? 'Daily',
          targetDurationMinutes:
              (row['target_duration_minutes'] as num?)?.toInt() ?? 20,
          targetMetricValue: (row['target_metric_value'] as num?)?.toDouble(),
          targetMetricUnit: row['target_metric_unit'] as String?,
          createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
              DateTime.now(),
          archived: row['is_archived'] as bool? ?? false,
          userId: row['user_id'] as String? ?? uid,
        );
      }).toList();

      // 2. Personal check-ins
      final checkInRows = await supabase
          .from('habit_check_ins')
          .select()
          .eq('user_id', uid);

      final cloudCheckIns = checkInRows.map<HabitCheckIn>((r) {
        final row = Map<String, dynamic>.from(r);
        return HabitCheckIn(
          id: row['id'] as String,
          habitId: row['habit_id'] as String,
          userId: row['user_id'] as String? ?? uid,
          dateString: row['date_string'] as String,
          completed: row['completed'] as bool? ?? true,
          metricValue: (row['metric_value'] as num?)?.toDouble(),
          metricUnit: row['metric_unit'] as String?,
          notes: row['notes'] as String?,
          completedAt:
              DateTime.tryParse(row['completed_at'] as String? ?? '') ??
                  DateTime.now(),
        );
      }).toList();

      // 3. Shared Teams
      final teamRows = await supabase
          .from('teams')
          .select()
          .order('created_at', ascending: false);

      final cloudTeams = teamRows.map<Team>((r) {
        final row = Map<String, dynamic>.from(r);
        return Team(
          id: row['id'] as String,
          name: row['name'] as String? ?? 'Team',
          description: row['description'] as String? ?? '',
          focusArea: row['focus_area'] as String? ?? 'All Habits',
          inviteCode: row['invite_code'] as String? ?? '',
          memberIds: List<String>.from(row['member_ids'] as List? ?? []),
          createdBy: row['created_by'] as String? ?? '',
          createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
              DateTime.now(),
        );
      }).toList();

      // 4. Shared Team Accountability Feed
      final feedRows = await supabase
          .from('team_check_ins')
          .select()
          .order('timestamp', ascending: false)
          .limit(100);

      final cloudFeed = feedRows.map<TeamCheckIn>((r) {
        final row = Map<String, dynamic>.from(r);
        return TeamCheckIn(
          id: row['id'] as String,
          teamId: row['team_id'] as String,
          userId: row['user_id'] as String? ?? '',
          userName: row['user_name'] as String? ?? 'Member',
          habitTitle: row['habit_title'] as String? ?? 'Habit',
          category: HabitCategory.values.firstWhere(
            (c) => c.name == (row['category'] as String?),
            orElse: () => HabitCategory.custom,
          ),
          note: row['note'] as String? ?? '',
          timestamp: DateTime.tryParse(row['timestamp'] as String? ?? '') ??
              DateTime.now(),
          highFives: List<String>.from(row['high_fives'] as List? ?? []),
        );
      }).toList();

      // 5. Shared Group Challenges
      final challengeRows = await supabase
          .from('challenges')
          .select()
          .order('created_at', ascending: false);

      final cloudChallenges = challengeRows.map<HabitChallenge>((r) {
        final row = Map<String, dynamic>.from(r);
        final rawProgress =
            (row['participant_progress'] as Map?) ?? <String, dynamic>{};
        final progressMap = <String, double>{};
        rawProgress.forEach((key, val) {
          if (val is num) {
            progressMap[key.toString()] = val.toDouble();
          }
        });

        return HabitChallenge(
          id: row['id'] as String,
          title: row['title'] as String? ?? 'Challenge',
          description: row['description'] as String? ?? '',
          category: HabitCategory.values.firstWhere(
            (c) => c.name == (row['category'] as String?),
            orElse: () => HabitCategory.custom,
          ),
          startDate: DateTime.tryParse(row['start_date'] as String? ?? '') ??
              DateTime.now(),
          endDate: DateTime.tryParse(row['end_date'] as String? ?? '') ??
              DateTime.now().add(const Duration(days: 30)),
          targetMetric: (row['target_metric'] as num?)?.toDouble() ?? 30.0,
          metricUnit: row['metric_unit'] as String? ?? 'days',
          participantIds:
              List<String>.from(row['participant_ids'] as List? ?? []),
          participantProgress: progressMap,
        );
      }).toList();

      _habits = cloudHabits;
      _checkIns = cloudCheckIns;
      _teams = cloudTeams;
      _teamCheckIns = cloudFeed;
      _challenges = cloudChallenges;

      await _saveHabits();
      await _saveCheckIns();
      await _saveTeams();
      await _saveTeamCheckIns();
      await _saveChallenges();
    } catch (e) {
      debugPrint('HabitService.syncFromCloud warning: $e');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Check-In and Streak Logic
  // ---------------------------------------------------------------------------

  bool isHabitCompletedOn(String habitId, DateTime date) {
    final ds = formatDate(date);
    return _checkIns.any((c) =>
        c.habitId == habitId &&
        c.userId == activeUserId &&
        c.dateString == ds &&
        c.completed);
  }

  HabitCheckIn? getCheckIn(String habitId, DateTime date) {
    final ds = formatDate(date);
    final idx = _checkIns.indexWhere((c) =>
        c.habitId == habitId &&
        c.userId == activeUserId &&
        c.dateString == ds);
    return idx != -1 ? _checkIns[idx] : null;
  }

  void toggleCheckIn(String habitId,
      {DateTime? date, double? metricValue, String? notes}) {
    final targetDate = date ?? DateTime.now();
    final ds = formatDate(targetDate);

    final existingIndex = _checkIns.indexWhere((c) =>
        c.habitId == habitId &&
        c.userId == activeUserId &&
        c.dateString == ds);

    if (existingIndex != -1) {
      final existing = _checkIns[existingIndex];
      if (existing.completed) {
        _checkIns.removeAt(existingIndex);
        _deleteCheckInCloud(existing.id);
      } else {
        final updated = HabitCheckIn(
          id: existing.id,
          habitId: habitId,
          userId: activeUserId,
          dateString: ds,
          completed: true,
          metricValue: metricValue ?? existing.metricValue,
          metricUnit: existing.metricUnit,
          notes: notes ?? existing.notes,
          completedAt: DateTime.now(),
        );
        _checkIns[existingIndex] = updated;
        _upsertCheckInCloud(updated);
      }
    } else {
      final habit = _habits.firstWhere((h) => h.id == habitId);
      final newCheckIn = HabitCheckIn(
        id: 'chk_${DateTime.now().millisecondsSinceEpoch}_$habitId',
        habitId: habitId,
        userId: activeUserId,
        dateString: ds,
        completed: true,
        metricValue: metricValue ?? habit.targetMetricValue,
        metricUnit: habit.targetMetricUnit ?? habit.category.defaultUnit,
        notes: notes,
        completedAt: DateTime.now(),
      );
      _checkIns.add(newCheckIn);
      _upsertCheckInCloud(newCheckIn);

      // Auto-post to user's teams if member
      _maybeAutoPostTeamCheckIn(habit, notes, metricValue);
    }

    _saveCheckIns();
    notifyListeners();
  }

  void _maybeAutoPostTeamCheckIn(
      Habit habit, String? notes, double? metricVal) {
    final myTeams =
        _teams.where((t) => t.memberIds.contains(activeUserId)).toList();
    if (myTeams.isEmpty) return;

    final user = currentUser;
    final metricStr = metricVal != null
        ? ' ($metricVal ${habit.targetMetricUnit ?? habit.category.defaultUnit})'
        : '';
    final noteText = notes != null && notes.isNotEmpty
        ? notes
        : 'Completed ${habit.title}$metricStr!';

    for (final team in myTeams) {
      final tci = TeamCheckIn(
        id: 'tci_${DateTime.now().millisecondsSinceEpoch}_${team.id}',
        teamId: team.id,
        userId: user.id,
        userName: user.name,
        habitTitle: habit.title,
        category: habit.category,
        note: noteText,
        timestamp: DateTime.now(),
        highFives: [],
      );
      _teamCheckIns.insert(0, tci);
      _upsertTeamCheckInCloud(tci);
    }
    _saveTeamCheckIns();
  }

  HabitStreak getStreak(String habitId) {
    final userCheckIns = _checkIns
        .where((c) =>
            c.habitId == habitId &&
            c.userId == activeUserId &&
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

    final startDay = todayNormalized.subtract(Duration(days: daysCount - 1));
    final totalHabits = max(1, activeHabits.length);
    final days = <ConsistencyDay>[];

    for (int i = 0; i < daysCount; i++) {
      final date = startDay.add(Duration(days: i));
      final ds = formatDate(date);

      final completedOnDate = activeHabits
          .where((h) => _checkIns.any((c) =>
              c.habitId == h.id &&
              c.userId == activeUserId &&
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
      userId: activeUserId,
    );
    _habits.add(newHabit);
    _saveHabits();
    _upsertHabitCloud(newHabit);
    notifyListeners();
  }

  void updateHabit(Habit habit) {
    final idx = _habits.indexWhere((h) => h.id == habit.id);
    if (idx != -1) {
      _habits[idx] = habit;
      _saveHabits();
      _upsertHabitCloud(habit);
      notifyListeners();
    }
  }

  void archiveHabit(String habitId) {
    final idx = _habits.indexWhere((h) => h.id == habitId);
    if (idx != -1) {
      final updated = _habits[idx].copyWith(archived: true);
      _habits[idx] = updated;
      _saveHabits();
      _upsertHabitCloud(updated);
      notifyListeners();
    }
  }

  void deleteHabit(String habitId) {
    _habits.removeWhere((h) => h.id == habitId);
    _checkIns.removeWhere((c) => c.habitId == habitId);
    _saveHabits();
    _saveCheckIns();
    _deleteHabitCloud(habitId);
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
    if (!team.memberIds.contains(activeUserId)) {
      final updatedMembers = List<String>.from(team.memberIds)
        ..add(activeUserId);
      final updatedTeam = Team(
        id: team.id,
        name: team.name,
        description: team.description,
        focusArea: team.focusArea,
        inviteCode: team.inviteCode,
        memberIds: updatedMembers,
        createdBy: team.createdBy,
        createdAt: team.createdAt,
      );
      _teams[idx] = updatedTeam;
      _saveTeams();
      _upsertTeamCloud(updatedTeam);
      notifyListeners();
    }
    return true;
  }

  Team createTeam({
    required String name,
    required String description,
    required String focusArea,
    List<String>? initialMemberIds,
  }) {
    final members = <String>{activeUserId};
    if (initialMemberIds != null) {
      members.addAll(initialMemberIds);
    }

    final randomCode =
        '${name.replaceAll(RegExp(r'[^a-zA-Z]'), '').takeChars(4).toUpperCase()}${Random().nextInt(900) + 100}';
    final newTeam = Team(
      id: 'team_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      description: description.trim(),
      focusArea: focusArea,
      inviteCode: randomCode,
      memberIds: members.toList(),
      createdBy: activeUserId,
      createdAt: DateTime.now(),
    );
    _teams.add(newTeam);
    _saveTeams();
    _upsertTeamCloud(newTeam);
    notifyListeners();
    return newTeam;
  }

  void postCustomTeamCheckIn({
    required String teamId,
    required String habitTitle,
    required HabitCategory category,
    required String note,
  }) {
    final user = currentUser;
    final checkIn = TeamCheckIn(
      id: 'tci_${DateTime.now().millisecondsSinceEpoch}',
      teamId: teamId,
      userId: user.id,
      userName: user.name,
      habitTitle: habitTitle,
      category: category,
      note: note,
      timestamp: DateTime.now(),
      highFives: [],
    );
    _teamCheckIns.insert(0, checkIn);
    _saveTeamCheckIns();
    _upsertTeamCheckInCloud(checkIn);
    notifyListeners();
  }

  void toggleHighFive(String checkInId) {
    final idx = _teamCheckIns.indexWhere((c) => c.id == checkInId);
    if (idx == -1) return;

    final checkIn = _teamCheckIns[idx];
    final user = currentUser;
    final currentHighFives = List<String>.from(checkIn.highFives);

    if (currentHighFives.contains(user.name)) {
      currentHighFives.remove(user.name);
    } else {
      currentHighFives.add(user.name);
    }

    final updated = checkIn.copyWith(highFives: currentHighFives);
    _teamCheckIns[idx] = updated;
    _saveTeamCheckIns();
    _updateTeamCheckInHighFivesCloud(updated);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Group Challenges
  // ---------------------------------------------------------------------------

  HabitChallenge createGroupChallenge({
    required String title,
    required String description,
    required HabitCategory category,
    required double targetMetric,
    required String metricUnit,
    required DateTime startDate,
    required DateTime endDate,
    required List<String> participantIds,
  }) {
    final participants = <String>{activeUserId};
    participants.addAll(participantIds);

    final progressMap = <String, double>{};
    for (final pId in participants) {
      progressMap[pId] = 0.0;
    }

    final newChallenge = HabitChallenge(
      id: 'ch_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      category: category,
      startDate: startDate,
      endDate: endDate,
      targetMetric: targetMetric,
      metricUnit: metricUnit.trim(),
      participantIds: participants.toList(),
      participantProgress: progressMap,
    );

    _challenges.add(newChallenge);
    _saveChallenges();
    _upsertChallengeCloud(newChallenge);
    notifyListeners();
    return newChallenge;
  }

  void joinChallenge(String challengeId) {
    final idx = _challenges.indexWhere((c) => c.id == challengeId);
    if (idx == -1) return;

    final ch = _challenges[idx];
    if (!ch.participantIds.contains(activeUserId)) {
      final updatedParticipants = List<String>.from(ch.participantIds)
        ..add(activeUserId);
      final updatedProgress = Map<String, double>.from(ch.participantProgress);
      updatedProgress[activeUserId] = 0.0;

      final updated = ch.copyWith(
        participantIds: updatedParticipants,
        participantProgress: updatedProgress,
      );
      _challenges[idx] = updated;
      _saveChallenges();
      _updateChallengeCloud(updated);
      notifyListeners();
    }
  }

  void logChallengeProgress(String challengeId, double delta) {
    final idx = _challenges.indexWhere((c) => c.id == challengeId);
    if (idx == -1) return;

    final ch = _challenges[idx];
    final updatedProgress = Map<String, double>.from(ch.participantProgress);
    final current = updatedProgress[activeUserId] ?? 0.0;
    updatedProgress[activeUserId] =
        min(ch.targetMetric, current + delta);

    final updated = ch.copyWith(
      participantProgress: updatedProgress,
    );
    _challenges[idx] = updated;
    _saveChallenges();
    _updateChallengeCloud(updated);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Data Export & Full Wipe
  // ---------------------------------------------------------------------------

  String exportDataJson() {
    final data = {
      'exportedAt': DateTime.now().toIso8601String(),
      'activeUserId': activeUserId,
      'currentUser': currentUser.toMap(),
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

    for (final k in _legacyKeysToWipe) {
      await prefs.remove(k);
    }

    _habits.clear();
    _checkIns.clear();
    _teams.clear();
    _teamCheckIns.clear();
    _challenges.clear();

    final supabase = SupabaseConfig.client;
    final uid = supabase?.auth.currentUser?.id;
    if (supabase != null && uid != null && isCloudActive) {
      try {
        await supabase.from('habit_check_ins').delete().eq('user_id', uid);
        await supabase.from('habits').delete().eq('user_id', uid);
      } catch (e) {
        debugPrint('Cloud habit reset warning: $e');
      }
    }

    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Supabase Cloud Write Helpers
  // ---------------------------------------------------------------------------

  Future<void> _upsertHabitCloud(Habit h) async {
    final supabase = SupabaseConfig.client;
    final uid = supabase?.auth.currentUser?.id;
    if (supabase == null || uid == null || !isCloudActive) return;
    try {
      await supabase.from('habits').upsert({
        'id': h.id,
        'user_id': uid,
        'title': h.title,
        'category': h.category.name,
        'stacking_routine': h.stackingRoutine,
        'target_frequency': h.targetFrequency,
        'target_duration_minutes': h.targetDurationMinutes,
        'target_metric_value': h.targetMetricValue,
        'target_metric_unit': h.targetMetricUnit,
        'is_archived': h.archived,
        'created_at': h.createdAt.toUtc().toIso8601String(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Cloud upsert habit warning: $e');
    }
  }

  Future<void> _deleteHabitCloud(String habitId) async {
    final supabase = SupabaseConfig.client;
    final uid = supabase?.auth.currentUser?.id;
    if (supabase == null || uid == null || !isCloudActive) return;
    try {
      await supabase
          .from('habits')
          .delete()
          .eq('id', habitId)
          .eq('user_id', uid);
    } catch (e) {
      debugPrint('Cloud delete habit warning: $e');
    }
  }

  Future<void> _upsertCheckInCloud(HabitCheckIn c) async {
    final supabase = SupabaseConfig.client;
    final uid = supabase?.auth.currentUser?.id;
    if (supabase == null || uid == null || !isCloudActive) return;
    try {
      await supabase.from('habit_check_ins').upsert({
        'id': c.id,
        'habit_id': c.habitId,
        'user_id': uid,
        'date_string': c.dateString,
        'completed': c.completed,
        'metric_value': c.metricValue,
        'metric_unit': c.metricUnit,
        'notes': c.notes,
        'completed_at': c.completedAt.toUtc().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Cloud upsert check-in warning: $e');
    }
  }

  Future<void> _deleteCheckInCloud(String checkInId) async {
    final supabase = SupabaseConfig.client;
    final uid = supabase?.auth.currentUser?.id;
    if (supabase == null || uid == null || !isCloudActive) return;
    try {
      await supabase
          .from('habit_check_ins')
          .delete()
          .eq('id', checkInId)
          .eq('user_id', uid);
    } catch (e) {
      debugPrint('Cloud delete check-in warning: $e');
    }
  }

  Future<void> _upsertTeamCloud(Team team) async {
    final supabase = SupabaseConfig.client;
    final uid = supabase?.auth.currentUser?.id;
    if (supabase == null || uid == null || !isCloudActive) return;
    try {
      await supabase.from('teams').upsert({
        'id': team.id,
        'name': team.name,
        'description': team.description,
        'focus_area': team.focusArea,
        'invite_code': team.inviteCode,
        'created_by': team.createdBy.isNotEmpty ? team.createdBy : uid,
        'member_ids': team.memberIds,
        'created_at': team.createdAt.toUtc().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Cloud upsert team warning: $e');
    }
  }

  Future<void> _upsertTeamCheckInCloud(TeamCheckIn checkIn) async {
    final supabase = SupabaseConfig.client;
    final uid = supabase?.auth.currentUser?.id;
    if (supabase == null || uid == null || !isCloudActive) return;
    try {
      await supabase.from('team_check_ins').upsert({
        'id': checkIn.id,
        'team_id': checkIn.teamId,
        'user_id': uid,
        'user_name': checkIn.userName,
        'habit_title': checkIn.habitTitle,
        'category': checkIn.category.name,
        'note': checkIn.note,
        'high_fives': checkIn.highFives,
        'timestamp': checkIn.timestamp.toUtc().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Cloud upsert team check-in warning: $e');
    }
  }

  Future<void> _updateTeamCheckInHighFivesCloud(TeamCheckIn checkIn) async {
    final supabase = SupabaseConfig.client;
    if (supabase == null || !isCloudActive) return;
    try {
      await supabase
          .from('team_check_ins')
          .update({'high_fives': checkIn.highFives}).eq('id', checkIn.id);
    } catch (e) {
      debugPrint('Cloud update high-fives warning: $e');
    }
  }

  Future<void> _upsertChallengeCloud(HabitChallenge ch) async {
    final supabase = SupabaseConfig.client;
    final uid = supabase?.auth.currentUser?.id;
    if (supabase == null || uid == null || !isCloudActive) return;
    try {
      await supabase.from('challenges').upsert({
        'id': ch.id,
        'title': ch.title,
        'description': ch.description,
        'category': ch.category.name,
        'target_metric': ch.targetMetric,
        'metric_unit': ch.metricUnit,
        'start_date': ch.startDate.toUtc().toIso8601String(),
        'end_date': ch.endDate.toUtc().toIso8601String(),
        'created_by': uid,
        'participant_ids': ch.participantIds,
        'participant_progress': ch.participantProgress,
      });
    } catch (e) {
      debugPrint('Cloud upsert challenge warning: $e');
    }
  }

  Future<void> _updateChallengeCloud(HabitChallenge ch) async {
    final supabase = SupabaseConfig.client;
    if (supabase == null || !isCloudActive) return;
    try {
      await supabase.from('challenges').update({
        'participant_ids': ch.participantIds,
        'participant_progress': ch.participantProgress,
      }).eq('id', ch.id);
    } catch (e) {
      debugPrint('Cloud update challenge warning: $e');
    }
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

  @override
  void dispose() {
    authService?.removeListener(_onAuthChanged);
    super.dispose();
  }
}

extension _StringExt on String {
  String takeChars(int n) => length <= n ? this : substring(0, n);
}
