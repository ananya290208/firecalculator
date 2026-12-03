import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'fire_state.dart';
import 'fire_state_notifier.dart';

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
final insuranceInputsProvider =
    Provider((ref) => ref.watch(fireStateNotifierProvider).insuranceInputs);
final insuranceResultsProvider =
    Provider((ref) => ref.watch(fireStateNotifierProvider).insuranceResults);
