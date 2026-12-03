import 'package:shared_preferences/shared_preferences.dart';
import '../core/insurance_advisor.dart';

/// Local-first persistence for user-entered insurance quotes across Web,
/// iOS, Android, and Windows `.exe`.
class InsuranceQuoteStorage {
  static const String _storageKey = 'aananya_insurance_quotes_v1';

  Future<List<UserInsuranceQuote>> loadQuotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return const [];
      return UserInsuranceQuote.decodeList(raw);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveQuotes(List<UserInsuranceQuote> quotes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, UserInsuranceQuote.encodeList(quotes));
    } catch (_) {
      // Non-fatal in ephemeral/test environments
    }
  }
}
