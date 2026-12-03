import 'package:flutter_test/flutter_test.dart';
import 'package:fire_calculator/state/fire_state_notifier.dart';

void main() {
  group('Riverpod FireStateNotifier & Persistence Tests', () {
    test('1. Initial state initializes with valid 6-year defaults', () {
      final notifier = FireStateNotifier();
      final state = notifier.state;

      expect(state.fireInputs.targetYears, 6.0);
      expect(state.fireInputs.currentMonthlyExpenses, 125000.0);
      expect(state.fireInputs.monthlyMFSIP, 90000.0);
      expect(state.fireResults.totalProjectedCorpus, greaterThan(80000000));
      expect(state.drpsResults.totalScore, greaterThanOrEqualTo(50.0));
    });

    test('2. Presets update horizon and expenses properly', () {
      final notifier = FireStateNotifier();

      notifier.loadPreset3YearHorizon();
      expect(notifier.state.fireInputs.targetYears, 3.0);

      notifier.loadPreset7YearExtended();
      expect(notifier.state.fireInputs.targetYears, 7.0);

      notifier.loadPreset200kExpenses();
      expect(notifier.state.fireInputs.currentMonthlyExpenses, 200000.0);
    });

    test('3. JSON export and import restores scenario faithfully', () {
      final notifier = FireStateNotifier();
      notifier.updateFireField(targetYears: 5.0, currentMonthlyExpenses: 180000.0);

      final jsonStr = notifier.exportJson();
      expect(jsonStr.contains('"targetYears": 5.0'), true);
      expect(jsonStr.contains('"currentMonthlyExpenses": 180000.0'), true);

      // Create new notifier and import
      final newNotifier = FireStateNotifier();
      final success = newNotifier.importJson(jsonStr);
      expect(success, true);
      expect(newNotifier.state.fireInputs.targetYears, 5.0);
      expect(newNotifier.state.fireInputs.currentMonthlyExpenses, 180000.0);
    });

    test('4. CSV export contains complete FIRE & Desi Retirement breakdown', () {
      final notifier = FireStateNotifier();
      final csv = notifier.exportCsv();

      expect(csv.contains('Target Horizon,6.0,Years'), true);
      expect(csv.contains('Dimension 1: Free Corpus & Withdrawal Margin'), true);
      expect(csv.contains('TOTAL READINESS INDEX'), true);
    });
  });
}
