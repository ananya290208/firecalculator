import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fire_calculator/controllers/fire_calculator_controller.dart';
import 'package:fire_calculator/main.dart';
import 'package:fire_calculator/screens/mf_compare_screen.dart';
import 'package:fire_calculator/screens/website_shell.dart';
import 'package:fire_calculator/services/history_service.dart';
import 'package:fire_calculator/services/mf_holdings_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'MfCompareScreen loads sample funds, displays common holdings, supports 3+ funds and CAS rupee exposure',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final sampleJson =
          File('assets/sample_mf_holdings.json').readAsStringSync();
      final repo = MfHoldingsRepository(
        cacheStore: InMemoryMfHoldingsCacheStore(),
        sampleJsonLoader: () async => sampleJson,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MfCompareScreen(repository: repo),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Core header & KPIs visible
      expect(find.text('mfcompare.aananya.in'), findsOneWidget);
      expect(find.text('Mutual Fund Compare'), findsOneWidget);
      expect(find.text('PAIRWISE OVERLAP (A vs B)'), findsOneWidget);
      expect(find.byKey(const ValueKey('mf_common_holdings_table')), findsOneWidget);

      // Default comparison (Parag Parikh vs HDFC Flexi Cap) shares HDFC Bank & ICICI Bank
      expect(find.text('HDFC Bank Ltd.'), findsWidgets);
      expect(find.text('ICICI Bank Ltd.'), findsWidgets);

      // Enter CAS rupee values for Fund A and Fund B
      await tester.enterText(
        find.byKey(const ValueKey('mf_fund_value_input_0')),
        '500000',
      );
      await tester.enterText(
        find.byKey(const ValueKey('mf_fund_value_input_1')),
        '500000',
      );
      await tester.pumpAndSettle();

      expect(find.text('CONSOLIDATED PORTFOLIO VALUE'), findsOneWidget);
      expect(find.text('₹10.00 L'), findsOneWidget);

      // Add a 3rd fund to test 3+ crowding
      await tester.tap(find.byKey(const ValueKey('mf_add_fund_button')));
      await tester.pumpAndSettle();

      expect(find.text('FUND C'), findsOneWidget);

      // Switch to Portfolio Crowding & ₹ tab
      final crowdingTab = find.textContaining('Portfolio Crowding');
      await tester.ensureVisible(crowdingTab);
      await tester.pumpAndSettle();
      await tester.tap(crowdingTab);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('mf_consolidated_table')), findsOneWidget);
      expect(find.text('Consolidated ₹'), findsOneWidget);
      expect(find.text('True Portfolio %'), findsOneWidget);
      expect(find.text('Crowded (3+ funds)'), findsWidgets);
    },
  );

  testWidgets('WebsiteShell navigates to MF Compare tab cleanly', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final historyService = HistoryService();
    await historyService.loadHistory();
    final controller = FireCalculatorController(historyService: historyService);

    await tester.pumpWidget(
      FireCalculatorApp(
        controller: controller,
        initialTab: WebsiteTab.fireCalculator,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MF Compare'), findsOneWidget);
    await tester.tap(find.text('MF Compare'));
    await tester.pumpAndSettle();

    expect(find.text('mfcompare.aananya.in'), findsOneWidget);
    expect(find.text('Mutual Fund Compare'), findsOneWidget);
  });
}
