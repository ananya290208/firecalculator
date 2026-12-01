import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Central Supabase configuration & safe runtime accessor for aananya.in.
///
/// Uses the public publishable key (safe in client bundles because
/// PostgreSQL Row-Level Security enforces all data access rules).
class SupabaseConfig {
  SupabaseConfig._();

  /// Base Supabase project URL (without `/rest/v1/`).
  static const String projectUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://rloavbnqbiwunpupgmwl.supabase.co',
  );

  /// Supabase publishable client key.
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_KFUXBm3Cuki9lHYOE6TgTg_-8y2Ygto',
  );

  static bool _initialized = false;

  /// Whether Supabase has been initialized in this runtime.
  /// Remains `false` during isolated offline unit/widget tests unless explicitly initialized.
  static bool get isInitialized => _initialized;

  /// Safely returns the active [SupabaseClient], or `null` when not initialized.
  static SupabaseClient? get client {
    if (!_initialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  /// Initializes Supabase once at app startup. Never throws if offline.
  static Future<void> initialize() async {
    if (_initialized) return;
    if (projectUrl.isEmpty || publishableKey.isEmpty) return;

    try {
      await Supabase.initialize(
        url: projectUrl,
        anonKey: publishableKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _initialized = true;
    } catch (e) {
      debugPrint('SupabaseConfig.initialize skipped/failed: $e');
      _initialized = false;
    }
  }
}
