import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/supabase_config.dart';

class FeedbackEntry {
  final String id;
  final String name;
  final String email;
  final String message;
  final String createdAtIso;
  final bool syncedToCloud;

  const FeedbackEntry({
    required this.id,
    required this.name,
    required this.email,
    required this.message,
    required this.createdAtIso,
    required this.syncedToCloud,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'message': message,
        'createdAtIso': createdAtIso,
        'syncedToCloud': syncedToCloud,
      };

  factory FeedbackEntry.fromJson(Map<String, dynamic> json) => FeedbackEntry(
        id: (json['id'] as String?) ?? '',
        name: (json['name'] as String?) ?? '',
        email: (json['email'] as String?) ?? '',
        message: (json['message'] as String?) ?? '',
        createdAtIso: (json['createdAtIso'] as String?) ?? '',
        syncedToCloud: (json['syncedToCloud'] as bool?) ?? false,
      );
}

class FeedbackSubmissionResult {
  final bool success;
  final String? error;
  final FeedbackEntry? entry;

  const FeedbackSubmissionResult({
    required this.success,
    this.error,
    this.entry,
  });
}

/// Handles visitor feedback validation, Supabase persistence (`public.user_feedback`),
/// and resilient local storage fallback.
class FeedbackService {
  static const int maxMessageLength = 2000;
  static const String _storageKey = 'aananya_feedback_submissions_v1';

  static final RegExp _emailRegex =
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your name.';
    if (trimmed.length < 2) return 'Name must be at least 2 characters.';
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your email ID.';
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validateMessage(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your feedback message.';
    if (trimmed.length > maxMessageLength) {
      return 'Feedback must be $maxMessageLength characters or fewer.';
    }
    return null;
  }

  Future<FeedbackSubmissionResult> submitFeedback({
    required String name,
    required String email,
    required String message,
  }) async {
    final nameErr = validateName(name);
    if (nameErr != null) {
      return FeedbackSubmissionResult(success: false, error: nameErr);
    }
    final emailErr = validateEmail(email);
    if (emailErr != null) {
      return FeedbackSubmissionResult(success: false, error: emailErr);
    }
    final msgErr = validateMessage(message);
    if (msgErr != null) {
      return FeedbackSubmissionResult(success: false, error: msgErr);
    }

    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanMessage = message.trim();

    bool syncedToCloud = false;
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('user_feedback').insert({
          'name': cleanName,
          'email': cleanEmail,
          'message': cleanMessage,
        });
        syncedToCloud = true;
      } catch (_) {
        // Fallback cleanly to local persistence if offline or table not yet provisioned
        syncedToCloud = false;
      }
    }

    final entry = FeedbackEntry(
      id: 'fb_${DateTime.now().microsecondsSinceEpoch}',
      name: cleanName,
      email: cleanEmail,
      message: cleanMessage,
      createdAtIso: DateTime.now().toIso8601String(),
      syncedToCloud: syncedToCloud,
    );

    await _saveLocally(entry);
    return FeedbackSubmissionResult(success: true, entry: entry);
  }

  Future<List<FeedbackEntry>> loadLocalSubmissions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(FeedbackEntry.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveLocally(FeedbackEntry entry) async {
    try {
      final existing = await loadLocalSubmissions();
      final updated = [entry, ...existing].take(25).toList();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(updated.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }
}
