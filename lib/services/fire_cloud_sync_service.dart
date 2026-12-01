import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../config/supabase_config.dart';
import '../controllers/fire_calculator_controller.dart';
import 'auth_service.dart';

/// Synchronizes a signed-in user's private FIRE & Desi Retirement configuration
/// with Supabase `public.fire_profiles` across Web, iOS, Android, and Windows Desktop.
///
/// Strictly private per user via PostgreSQL Row-Level Security (`auth.uid() = user_id`).
class FireCloudSyncService {
  final AuthService authService;
  final FireCalculatorController controller;

  Timer? _debounceTimer;
  String? _lastLoadedUserId;
  bool _isHydrating = false;

  FireCloudSyncService({
    required this.authService,
    required this.controller,
  }) {
    authService.addListener(_onAuthChanged);
    controller.addListener(_onControllerChanged);

    // Hydrate immediately if already signed in at app boot
    if (authService.isCloudAuthenticated) {
      _pullFromCloud();
    }
  }

  void _onAuthChanged() {
    if (!authService.isCloudAuthenticated) {
      _lastLoadedUserId = null;
      _debounceTimer?.cancel();
      return;
    }

    final uid = SupabaseConfig.client?.auth.currentUser?.id;
    if (uid != null && uid != _lastLoadedUserId) {
      _pullFromCloud();
    }
  }

  void _onControllerChanged() {
    if (_isHydrating || !authService.isCloudAuthenticated) return;

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 900), () {
      _pushToCloud();
    });
  }

  Future<void> _pullFromCloud() async {
    final supabase = SupabaseConfig.client;
    final uid = supabase?.auth.currentUser?.id;
    if (supabase == null || uid == null) return;

    _lastLoadedUserId = uid;

    try {
      final row = await supabase
          .from('fire_profiles')
          .select('scenario_json')
          .eq('user_id', uid)
          .maybeSingle();

      if (row != null && row['scenario_json'] != null) {
        final raw = row['scenario_json'];
        final jsonStr = raw is String ? raw : jsonEncode(raw);
        if (jsonStr.length > 2) {
          _isHydrating = true;
          try {
            controller.importScenarioJson(jsonStr);
          } finally {
            _isHydrating = false;
          }
        }
      }
    } catch (e) {
      debugPrint('FireCloudSyncService pull warning: $e');
    }
  }

  Future<void> _pushToCloud() async {
    final supabase = SupabaseConfig.client;
    final uid = supabase?.auth.currentUser?.id;
    if (supabase == null || uid == null || !authService.isCloudAuthenticated) {
      return;
    }

    try {
      final jsonStr = controller.exportScenarioJson();
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;

      await supabase.from('fire_profiles').upsert({
        'user_id': uid,
        'scenario_json': decoded,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      debugPrint('FireCloudSyncService push warning: $e');
    }
  }

  void dispose() {
    _debounceTimer?.cancel();
    authService.removeListener(_onAuthChanged);
    controller.removeListener(_onControllerChanged);
  }
}
