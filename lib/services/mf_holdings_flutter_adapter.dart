import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/supabase_config.dart';
import 'mf_holdings_repository.dart';
import 'supabase_mf_holdings_client.dart';

/// Flutter-compatible persistent [MfHoldingsCacheStore] backed by
/// [SharedPreferences], working across iOS, Android, Web, and Windows.
class SharedPreferencesMfHoldingsCacheStore implements MfHoldingsCacheStore {
  static const String _keyPrefix = 'mf_compare_cache::';

  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  @override
  Future<String?> read(String key) async {
    final prefs = await _prefs();
    return prefs.getString('$_keyPrefix$key');
  }

  @override
  Future<void> write(String key, String value) async {
    final prefs = await _prefs();
    await prefs.setString('$_keyPrefix$key', value);
  }

  @override
  Future<void> remove(String key) async {
    final prefs = await _prefs();
    await prefs.remove('$_keyPrefix$key');
  }

  @override
  Future<List<String>> keys() async {
    final prefs = await _prefs();
    return prefs
        .getKeys()
        .where((k) => k.startsWith(_keyPrefix))
        .map((k) => k.substring(_keyPrefix.length))
        .toList(growable: false);
  }
}

/// Creates a Flutter-wired [MfHoldingsRepository] using [SharedPreferences]
/// caching, live Supabase portfolio lookup (when [SupabaseConfig.isInitialized]),
/// and the bundled `assets/sample_mf_holdings.json` offline fallback loader.
MfHoldingsRepository createFlutterMfHoldingsRepository({
  MfHoldingsApiConfig? apiConfig,
  MfHoldingsRemoteClient? remoteClient,
  MfHoldingsCacheStore? cacheStore,
}) {
  final envConfig = apiConfig ?? MfHoldingsApiConfig.fromEnvironment();
  final bool useSupabase =
      remoteClient == null && !envConfig.isConfigured && SupabaseConfig.isInitialized;

  final effectiveConfig = useSupabase
      ? const MfHoldingsApiConfig(
          apiBaseUrl: SupabaseConfig.projectUrl,
          apiKey: SupabaseConfig.publishableKey,
        )
      : envConfig;

  final effectiveRemoteClient =
      remoteClient ?? (useSupabase ? SupabaseMfHoldingsClient() : null);

  return MfHoldingsRepository(
    cacheStore: cacheStore ?? SharedPreferencesMfHoldingsCacheStore(),
    apiConfig: effectiveConfig,
    remoteClient: effectiveRemoteClient,
    sampleJsonLoader: () async {
      try {
        return await rootBundle.loadString(
          MfHoldingsRepository.defaultSampleAssetPath,
        );
      } catch (_) {
        return null;
      }
    },
  );
}
