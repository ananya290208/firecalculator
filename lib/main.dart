import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/supabase_config.dart';
import 'controllers/fire_calculator_controller.dart';
import 'screens/website_shell.dart';
import 'services/auth_service.dart';
import 'services/fire_cloud_sync_service.dart';
import 'services/history_service.dart';
import 'services/visit_counter_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  VisitCounterService.instance.recordVisitIfNeeded();

  final historyService = HistoryService();
  await historyService.loadHistory();

  final authService = AuthService();
  await authService.init();

  final controller = FireCalculatorController(
    historyService: historyService,
    autoRecordInitial: historyService.combinations.isEmpty,
  );

  // Keeps private FIRE & Desi Retirement scenarios synced across devices when signed in
  FireCloudSyncService(
    authService: authService,
    controller: controller,
  );

  runApp(ProviderScope(
    child: FireCalculatorApp(
      controller: controller,
      authService: authService,
    ),
  ));
}

class FireCalculatorApp extends StatelessWidget {
  final FireCalculatorController controller;
  final AuthService? authService;
  final WebsiteTab? initialTab;

  const FireCalculatorApp({
    super.key,
    required this.controller,
    this.authService,
    this.initialTab,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveAuth = authService;

    final bool isMfCompareHost =
        kIsWeb && Uri.base.host.toLowerCase().contains('mfcompare');

    return MaterialApp(
      title: isMfCompareHost
          ? 'MF Compare — aananya.in'
          : 'aananya.in — Personal Independence & Daily Execution',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.textScalerOf(context).clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.2,
            ),
          ),
          child: child!,
        );
      },
      home: WebsiteShell(
        controller: controller,
        authService: effectiveAuth,
        initialTab: initialTab,
      ),
    );
  }
}
