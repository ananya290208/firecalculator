import 'package:flutter/material.dart';

enum HabitCategory {
  run,
  walk,
  gym,
  yoga,
  reading,
  custom,
}

extension HabitCategoryExtension on HabitCategory {
  String get title {
    switch (this) {
      case HabitCategory.run:
        return 'Run';
      case HabitCategory.walk:
        return 'Walk';
      case HabitCategory.gym:
        return 'Gym';
      case HabitCategory.yoga:
        return 'Yoga';
      case HabitCategory.reading:
        return 'Reading Books';
      case HabitCategory.custom:
        return 'Custom';
    }
  }

  IconData get icon {
    switch (this) {
      case HabitCategory.run:
        return Icons.directions_run_rounded;
      case HabitCategory.walk:
        return Icons.directions_walk_rounded;
      case HabitCategory.gym:
        return Icons.fitness_center_rounded;
      case HabitCategory.yoga:
        return Icons.self_improvement_rounded;
      case HabitCategory.reading:
        return Icons.menu_book_rounded;
      case HabitCategory.custom:
        return Icons.star_rounded;
    }
  }

  Color get color {
    switch (this) {
      case HabitCategory.run:
        return const Color(0xFFEA580C); // Warm Orange
      case HabitCategory.walk:
        return const Color(0xFF0284C7); // Sky Blue
      case HabitCategory.gym:
        return const Color(0xFF7C3AED); // Deep Purple
      case HabitCategory.yoga:
        return const Color(0xFF16A34A); // Sage Green
      case HabitCategory.reading:
        return const Color(0xFFD97706); // Amber
      case HabitCategory.custom:
        return const Color(0xFF475569); // Slate
    }
  }

  Color get lightBg {
    switch (this) {
      case HabitCategory.run:
        return const Color(0xFFFFF7ED);
      case HabitCategory.walk:
        return const Color(0xFFF0F9FF);
      case HabitCategory.gym:
        return const Color(0xFFF5F3FF);
      case HabitCategory.yoga:
        return const Color(0xFFF0FDF4);
      case HabitCategory.reading:
        return const Color(0xFFFFFBEB);
      case HabitCategory.custom:
        return const Color(0xFFF8FAFC);
    }
  }

  String get defaultStackRoutine {
    switch (this) {
      case HabitCategory.run:
        return 'After I put on my running shoes at 6:30 AM';
      case HabitCategory.walk:
        return 'After I complete lunch at 1:30 PM';
      case HabitCategory.gym:
        return 'After I log off work at 6:00 PM';
      case HabitCategory.yoga:
        return 'After I roll out my mat upon waking up';
      case HabitCategory.reading:
        return 'After I make my evening herbal tea at 9:00 PM';
      case HabitCategory.custom:
        return 'After I finish my morning routine';
    }
  }

  String get defaultUnit {
    switch (this) {
      case HabitCategory.run:
      case HabitCategory.walk:
        return 'km';
      case HabitCategory.reading:
        return 'pages';
      case HabitCategory.gym:
      case HabitCategory.yoga:
      case HabitCategory.custom:
        return 'min';
    }
  }
}

class Habit {
  final String id;
  final String title;
  final HabitCategory category;
  final String stackingRoutine; // "After I [routine], I will [habit]"
  final String targetFrequency; // Daily, Weekdays, Weekends
  final int targetDurationMinutes;
  final String? targetMetricUnit; // km, pages, min
  final double? targetMetricValue; // e.g. 5.0 km, 20 pages
  final DateTime createdAt;
  final bool archived;
  final String userId;

  const Habit({
    required this.id,
    required this.title,
    required this.category,
    required this.stackingRoutine,
    this.targetFrequency = 'Daily',
    this.targetDurationMinutes = 20,
    this.targetMetricUnit,
    this.targetMetricValue,
    required this.createdAt,
    this.archived = false,
    required this.userId,
  });

  Habit copyWith({
    String? id,
    String? title,
    HabitCategory? category,
    String? stackingRoutine,
    String? targetFrequency,
    int? targetDurationMinutes,
    String? targetMetricUnit,
    double? targetMetricValue,
    DateTime? createdAt,
    bool? archived,
    String? userId,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      stackingRoutine: stackingRoutine ?? this.stackingRoutine,
      targetFrequency: targetFrequency ?? this.targetFrequency,
      targetDurationMinutes:
          targetDurationMinutes ?? this.targetDurationMinutes,
      targetMetricUnit: targetMetricUnit ?? this.targetMetricUnit,
      targetMetricValue: targetMetricValue ?? this.targetMetricValue,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category.name,
      'stackingRoutine': stackingRoutine,
      'targetFrequency': targetFrequency,
      'targetDurationMinutes': targetDurationMinutes,
      'targetMetricUnit': targetMetricUnit,
      'targetMetricValue': targetMetricValue,
      'createdAt': createdAt.toIso8601String(),
      'archived': archived,
      'userId': userId,
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'] as String,
      title: map['title'] as String,
      category: HabitCategory.values.firstWhere(
        (c) => c.name == (map['category'] as String?),
        orElse: () => HabitCategory.custom,
      ),
      stackingRoutine: map['stackingRoutine'] as String? ?? '',
      targetFrequency: map['targetFrequency'] as String? ?? 'Daily',
      targetDurationMinutes:
          (map['targetDurationMinutes'] as num?)?.toInt() ?? 20,
      targetMetricUnit: map['targetMetricUnit'] as String?,
      targetMetricValue: (map['targetMetricValue'] as num?)?.toDouble(),
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      archived: map['archived'] as bool? ?? false,
      userId: map['userId'] as String? ?? 'user_default',
    );
  }
}

class HabitCheckIn {
  final String id;
  final String habitId;
  final String userId;
  final String dateString; // 'yyyy-MM-dd'
  final bool completed;
  final double? metricValue;
  final String? metricUnit;
  final String? notes;
  final DateTime completedAt;

  const HabitCheckIn({
    required this.id,
    required this.habitId,
    required this.userId,
    required this.dateString,
    required this.completed,
    this.metricValue,
    this.metricUnit,
    this.notes,
    required this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habitId': habitId,
      'userId': userId,
      'dateString': dateString,
      'completed': completed,
      'metricValue': metricValue,
      'metricUnit': metricUnit,
      'notes': notes,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  factory HabitCheckIn.fromMap(Map<String, dynamic> map) {
    return HabitCheckIn(
      id: map['id'] as String,
      habitId: map['habitId'] as String,
      userId: map['userId'] as String? ?? 'user_default',
      dateString: map['dateString'] as String,
      completed: map['completed'] as bool? ?? true,
      metricValue: (map['metricValue'] as num?)?.toDouble(),
      metricUnit: map['metricUnit'] as String?,
      notes: map['notes'] as String?,
      completedAt: DateTime.tryParse(map['completedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class HabitStreak {
  final int currentStreak;
  final int bestStreak;
  final int totalCheckIns;
  final bool isCompletedToday;
  final bool isAtRisk; // "Never miss twice" nudge if yesterday was missed

  const HabitStreak({
    required this.currentStreak,
    required this.bestStreak,
    required this.totalCheckIns,
    required this.isCompletedToday,
    required this.isAtRisk,
  });
}

class ConsistencyDay {
  final DateTime date;
  final String dateString;
  final int completedCount;
  final int totalHabits;
  final int intensity; // 0 to 4

  const ConsistencyDay({
    required this.date,
    required this.dateString,
    required this.completedCount,
    required this.totalHabits,
    required this.intensity,
  });
}

class Team {
  final String id;
  final String name;
  final String description;
  final String focusArea;
  final String inviteCode;
  final List<String> memberIds;
  final String createdBy;
  final DateTime createdAt;

  const Team({
    required this.id,
    required this.name,
    required this.description,
    required this.focusArea,
    required this.inviteCode,
    required this.memberIds,
    required this.createdBy,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'focusArea': focusArea,
      'inviteCode': inviteCode,
      'memberIds': memberIds,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Team.fromMap(Map<String, dynamic> map) {
    return Team(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String? ?? '',
      focusArea: map['focusArea'] as String? ?? 'All Habits',
      inviteCode: map['inviteCode'] as String? ?? 'HABIT123',
      memberIds: List<String>.from(map['memberIds'] as List? ?? []),
      createdBy: map['createdBy'] as String? ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class TeamCheckIn {
  final String id;
  final String teamId;
  final String userId;
  final String userName;
  final String habitTitle;
  final HabitCategory category;
  final String note;
  final DateTime timestamp;
  final List<String> highFives; // List of userIds/names who gave encouragement

  const TeamCheckIn({
    required this.id,
    required this.teamId,
    required this.userId,
    required this.userName,
    required this.habitTitle,
    required this.category,
    required this.note,
    required this.timestamp,
    this.highFives = const [],
  });

  TeamCheckIn copyWith({
    String? id,
    String? teamId,
    String? userId,
    String? userName,
    String? habitTitle,
    HabitCategory? category,
    String? note,
    DateTime? timestamp,
    List<String>? highFives,
  }) {
    return TeamCheckIn(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      habitTitle: habitTitle ?? this.habitTitle,
      category: category ?? this.category,
      note: note ?? this.note,
      timestamp: timestamp ?? this.timestamp,
      highFives: highFives ?? this.highFives,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teamId': teamId,
      'userId': userId,
      'userName': userName,
      'habitTitle': habitTitle,
      'category': category.name,
      'note': note,
      'timestamp': timestamp.toIso8601String(),
      'highFives': highFives,
    };
  }

  factory TeamCheckIn.fromMap(Map<String, dynamic> map) {
    return TeamCheckIn(
      id: map['id'] as String,
      teamId: map['teamId'] as String,
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? 'Team Member',
      habitTitle: map['habitTitle'] as String? ?? 'Habit',
      category: HabitCategory.values.firstWhere(
        (c) => c.name == (map['category'] as String?),
        orElse: () => HabitCategory.custom,
      ),
      note: map['note'] as String? ?? '',
      timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
          DateTime.now(),
      highFives: List<String>.from(map['highFives'] as List? ?? []),
    );
  }
}

class HabitChallenge {
  final String id;
  final String title;
  final String description;
  final HabitCategory category;
  final DateTime startDate;
  final DateTime endDate;
  final double targetMetric;
  final String metricUnit;
  final List<String> participantIds;
  final Map<String, double> participantProgress; // userId -> progress

  const HabitChallenge({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.targetMetric,
    required this.metricUnit,
    required this.participantIds,
    required this.participantProgress,
  });

  HabitChallenge copyWith({
    String? id,
    String? title,
    String? description,
    HabitCategory? category,
    DateTime? startDate,
    DateTime? endDate,
    double? targetMetric,
    String? metricUnit,
    List<String>? participantIds,
    Map<String, double>? participantProgress,
  }) {
    return HabitChallenge(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      targetMetric: targetMetric ?? this.targetMetric,
      metricUnit: metricUnit ?? this.metricUnit,
      participantIds: participantIds ?? this.participantIds,
      participantProgress: participantProgress ?? this.participantProgress,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'targetMetric': targetMetric,
      'metricUnit': metricUnit,
      'participantIds': participantIds,
      'participantProgress': participantProgress,
    };
  }

  factory HabitChallenge.fromMap(Map<String, dynamic> map) {
    final rawProgress = map['participantProgress'] as Map? ?? {};
    final progressMap = <String, double>{};
    rawProgress.forEach((key, val) {
      if (val is num) {
        progressMap[key.toString()] = val.toDouble();
      }
    });

    return HabitChallenge(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      category: HabitCategory.values.firstWhere(
        (c) => c.name == (map['category'] as String?),
        orElse: () => HabitCategory.custom,
      ),
      startDate: DateTime.tryParse(map['startDate'] as String? ?? '') ??
          DateTime.now(),
      endDate: DateTime.tryParse(map['endDate'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 30)),
      targetMetric: (map['targetMetric'] as num?)?.toDouble() ?? 30.0,
      metricUnit: map['metricUnit'] as String? ?? 'Days',
      participantIds: List<String>.from(map['participantIds'] as List? ?? []),
      participantProgress: progressMap,
    );
  }
}

class HabitUserProfile {
  final String id;
  final String name;
  final String email;
  final String bio;
  final String myWhy;
  final String avatarInitials;
  final DateTime joinedAt;

  const HabitUserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.bio,
    required this.myWhy,
    required this.avatarInitials,
    required this.joinedAt,
  });

  HabitUserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? bio,
    String? myWhy,
    String? avatarInitials,
    DateTime? joinedAt,
  }) {
    return HabitUserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      myWhy: myWhy ?? this.myWhy,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'bio': bio,
      'myWhy': myWhy,
      'avatarInitials': avatarInitials,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }

  factory HabitUserProfile.fromMap(Map<String, dynamic> map) {
    return HabitUserProfile(
      id: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      myWhy: map['myWhy'] as String? ?? '',
      avatarInitials: map['avatarInitials'] as String? ?? 'A',
      joinedAt: DateTime.tryParse(map['joinedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
