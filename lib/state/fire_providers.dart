import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'fire_state.dart';
import 'fire_state_notifier.dart';

export 'insurance_advisor_providers.dart';

final fireStateNotifierProvider =
    StateNotifierProvider<FireStateNotifier, FireState>((ref) {
  return FireStateNotifier();
});

/// Convenience selectors for high-performance selective rebuilds
final fireInputsProvider =
    Provider((ref) => ref.watch(fireStateNotifierProvider).fireInputs);
final fireResultsProvider =
    Provider((ref) => ref.watch(fireStateNotifierProvider).fireResults);
final drpsResultsProvider =
    Provider((ref) => ref.watch(fireStateNotifierProvider).drpsResults);
final swpSipResultsProvider =
    Provider((ref) => ref.watch(fireStateNotifierProvider).swpSipResults);
final debtBucketResultsProvider =
    Provider((ref) => ref.watch(fireStateNotifierProvider).debtBucketResults);
final liabilitiesResultsProvider =
    Provider((ref) => ref.watch(fireStateNotifierProvider).liabilitiesResults);
