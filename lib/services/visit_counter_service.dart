import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/supabase_config.dart';

/// Tracks and displays global site visits for aananya.in.
///
/// Uses an atomic PostgreSQL RPC (`public.increment_site_visit`) in Supabase
/// when available so visit counts aggregate across all visitors & devices,
/// with automatic local SharedPreferences fallback when offline or in tests.
class VisitCounterService extends ChangeNotifier {
  static final VisitCounterService instance = VisitCounterService._();
  VisitCounterService._();

  static const String _localKey = 'aananya_site_visit_count_v1';
  static final NumberFormat _countFormat = NumberFormat.decimalPattern('en_IN');

  int _visitCount = 0;
  bool _hasRecordedThisSession = false;
  bool _isLoaded = false;

  int get visitCount => _visitCount;
  bool get isLoaded => _isLoaded;

  String get formattedCount => _countFormat.format(_visitCount);

  String get label => _visitCount == 1 ? '1 visit' : '$formattedCount visits';

  /// Records a single visit for the current app session and updates [visitCount].
  Future<void> recordVisitIfNeeded() async {
    if (_hasRecordedThisSession) return;
    _hasRecordedThisSession = true;

    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getInt(_localKey) ?? 0;

    // Show cached count + 1 optimistically while cloud RPC resolves
    _visitCount = cached + 1;
    _isLoaded = true;
    notifyListeners();

    final supabase = SupabaseConfig.client;
    if (supabase != null) {
      try {
        final dynamic result = await supabase.rpc(
          'increment_site_visit',
          params: {'metric_key': 'aananya_home'},
        );
        final int? cloudCount = result is int
            ? result
            : (result is num
                ? result.toInt()
                : int.tryParse(result?.toString() ?? ''));
        if (cloudCount != null && cloudCount > 0) {
          _visitCount = cloudCount;
          await prefs.setInt(_localKey, cloudCount);
          notifyListeners();
          return;
        }
      } catch (e) {
        debugPrint('VisitCounterService cloud RPC fallback to local: $e');
      }
    }

    await prefs.setInt(_localKey, _visitCount);
    notifyListeners();
  }

  /// Resets in-memory state between unit tests.
  @visibleForTesting
  void resetForTest() {
    _visitCount = 0;
    _hasRecordedThisSession = false;
    _isLoaded = false;
  }
}
