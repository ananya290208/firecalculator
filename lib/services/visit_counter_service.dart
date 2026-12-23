import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/supabase_config.dart';

/// Tracks and displays unique visitors for aananya.in.
///
/// Generates a persistent anonymous visitor ID per browser/device and calls
/// the atomic PostgreSQL RPC (`public.record_unique_visit`) in Supabase so
/// unique visitor counts deduplicate across page reloads and aggregate across
/// all devices, with automatic local fallback when offline or in tests.
class VisitCounterService extends ChangeNotifier {
  static final VisitCounterService instance = VisitCounterService._();
  VisitCounterService._();

  static const String _localCountKey = 'aananya_unique_visitor_count_v1';
  static const String _visitorIdKey = 'aananya_unique_visitor_id_v1';
  static const String _visitorCountedKey = 'aananya_unique_visitor_counted_v1';
  static final NumberFormat _countFormat = NumberFormat.decimalPattern('en_IN');

  int _visitCount = 0;
  bool _hasRecordedThisSession = false;
  bool _isLoaded = false;

  int get visitCount => _visitCount;
  bool get isLoaded => _isLoaded;

  String get formattedCount => _countFormat.format(_visitCount);

  String get label =>
      _visitCount == 1 ? '1 visitor' : '$formattedCount visitors';

  String _generateVisitorId() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Records a unique visitor once per browser/device and refreshes [visitCount].
  Future<void> recordVisitIfNeeded() async {
    if (_hasRecordedThisSession) return;
    _hasRecordedThisSession = true;

    final prefs = await SharedPreferences.getInstance();
    String? visitorId = prefs.getString(_visitorIdKey);
    if (visitorId == null || visitorId.isEmpty) {
      visitorId = _generateVisitorId();
      await prefs.setString(_visitorIdKey, visitorId);
    }

    final bool alreadyCountedLocally = prefs.getBool(_visitorCountedKey) ?? false;
    final int cached = prefs.getInt(_localCountKey) ?? 0;

    // Optimistic count: only increment locally if this device hasn't been counted yet
    _visitCount = alreadyCountedLocally ? max(1, cached) : cached + 1;
    _isLoaded = true;
    notifyListeners();

    final supabase = SupabaseConfig.client;
    if (supabase != null) {
      try {
        final dynamic result = await supabase.rpc(
          'record_unique_visit',
          params: {
            'metric_key': 'aananya_home',
            'p_visitor_id': visitorId,
          },
        );
        final int? cloudCount = _parseCount(result);
        if (cloudCount != null && cloudCount > 0) {
          _visitCount = cloudCount;
          await prefs.setInt(_localCountKey, cloudCount);
          await prefs.setBool(_visitorCountedKey, true);
          notifyListeners();
          return;
        }
      } catch (e) {
        debugPrint('VisitCounterService unique RPC fallback: $e');
        // Fallback to existing site_metrics read/increment if unique SQL not yet run
        try {
          if (!alreadyCountedLocally) {
            final dynamic legacy = await supabase.rpc(
              'increment_site_visit',
              params: {'metric_key': 'aananya_home'},
            );
            final int? legacyCount = _parseCount(legacy);
            if (legacyCount != null && legacyCount > 0) {
              _visitCount = legacyCount;
              await prefs.setInt(_localCountKey, legacyCount);
              await prefs.setBool(_visitorCountedKey, true);
              notifyListeners();
              return;
            }
          } else {
            final row = await supabase
                .from('site_metrics')
                .select('visit_count')
                .eq('key', 'aananya_home')
                .maybeSingle();
            final int? existingCount = _parseCount(row?['visit_count']);
            if (existingCount != null && existingCount > 0) {
              _visitCount = existingCount;
              await prefs.setInt(_localCountKey, existingCount);
              notifyListeners();
              return;
            }
          }
        } catch (_) {}
      }
    }

    await prefs.setInt(_localCountKey, _visitCount);
    await prefs.setBool(_visitorCountedKey, true);
    notifyListeners();
  }

  int? _parseCount(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  /// Resets in-memory state between unit tests.
  @visibleForTesting
  void resetForTest() {
    _visitCount = 0;
    _hasRecordedThisSession = false;
    _isLoaded = false;
  }
}
