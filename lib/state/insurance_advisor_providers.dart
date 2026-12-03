import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/fire_calculator_controller.dart';
import '../core/insurance_advisor.dart';
import '../services/insurance_quote_storage.dart';
import 'fire_providers.dart';

/// Pairs a user-entered quote with its live FIRE-linked score evaluation.
class ScoredQuoteEntry {
  final UserInsuranceQuote quote;
  final QuoteScoreResult score;

  const ScoredQuoteEntry({
    required this.quote,
    required this.score,
  });
}

/// Computes an [InsuranceNeedAssessment] directly from the live
/// [FireCalculatorController] state (horizon, corpus, expenses, SIP, loans).
InsuranceNeedAssessment assessNeedsFromController(
  FireCalculatorController controller,
) {
  final fireInputs = controller.inputs;
  final fireResults = controller.results;
  final emiInputs = controller.emiInputs;
  final emiResults = controller.emiResults;
  final physicalResults = controller.physicalAssetsResults;

  final double currentCorpus = fireInputs.currentMFValue +
      fireInputs.currentEPFBalance +
      physicalResults.totalCashAndDeposits;

  final double outstandingLoans = emiResults.postRetirementEmiPv > 0
      ? emiResults.postRetirementEmiPv
      : emiInputs.totalMonthlyEmi * emiInputs.remainingEmiMonths;

  return InsuranceAdvisorService.assessNeeds(
    targetFireCorpusRupees: fireResults.fireTarget30x,
    currentCorpusRupees: currentCorpus,
    outstandingLoansRupees: outstandingLoans,
    monthlyExpensesRupees: fireInputs.currentMonthlyExpenses,
    monthlySipCommitmentsRupees:
        fireInputs.monthlyMFSIP + fireInputs.monthlyEPFContribution,
    monthlyEmiCommitmentsRupees: emiInputs.totalMonthlyEmi,
    horizonYears: fireInputs.targetYears.round(),
    inflationRate: fireInputs.expectedInflationRate,
  );
}

/// Manages user-entered insurance quotes persisted locally via [InsuranceQuoteStorage].
class InsuranceQuotesNotifier extends StateNotifier<List<UserInsuranceQuote>> {
  final InsuranceQuoteStorage _storage;
  bool _loaded = false;

  InsuranceQuotesNotifier({InsuranceQuoteStorage? storage})
      : _storage = storage ?? InsuranceQuoteStorage(),
        super(const []) {
    load();
  }

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    final loaded = await _storage.loadQuotes();
    if (mounted) {
      state = loaded;
    }
  }

  Future<void> addQuote(UserInsuranceQuote quote) async {
    final normalized = quote.id.trim().isEmpty
        ? quote.copyWith(
            id: 'q_${DateTime.now().microsecondsSinceEpoch}',
            updatedAtIso: DateTime.now().toIso8601String(),
          )
        : quote.copyWith(updatedAtIso: DateTime.now().toIso8601String());
    state = [...state, normalized];
    await _storage.saveQuotes(state);
  }

  Future<void> updateQuote(UserInsuranceQuote updated) async {
    final stamped = updated.copyWith(
      updatedAtIso: DateTime.now().toIso8601String(),
    );
    state = [
      for (final q in state)
        if (q.id == stamped.id) stamped else q,
    ];
    await _storage.saveQuotes(state);
  }

  Future<void> deleteQuote(String id) async {
    state = state.where((q) => q.id != id).toList();
    await _storage.saveQuotes(state);
  }
}

/// Riverpod provider for local persisted user-entered insurance quotes.
final insuranceQuotesProvider =
    StateNotifierProvider<InsuranceQuotesNotifier, List<UserInsuranceQuote>>(
  (ref) => InsuranceQuotesNotifier(),
);

/// Riverpod provider computing live FIRE-linked insurance needs from [fireStateNotifierProvider].
final insuranceNeedAssessmentProvider =
    Provider<InsuranceNeedAssessment>((ref) {
  final state = ref.watch(fireStateNotifierProvider);
  final fireInputs = state.fireInputs;
  final fireResults = state.fireResults;
  final emiInputs = state.liabilitiesInputs;
  final emiResults = state.liabilitiesResults;

  final double currentCorpus = fireInputs.currentMFValue +
      fireInputs.currentEPFBalance +
      state.physicalResults.totalCashAndDeposits;

  final double outstandingLoans = emiResults.postRetirementEmiPv > 0
      ? emiResults.postRetirementEmiPv
      : emiInputs.totalMonthlyEmi * emiInputs.remainingEmiMonths;

  return InsuranceAdvisorService.assessNeeds(
    targetFireCorpusRupees: fireResults.fireTarget30x,
    currentCorpusRupees: currentCorpus,
    outstandingLoansRupees: outstandingLoans,
    monthlyExpensesRupees: fireInputs.currentMonthlyExpenses,
    monthlySipCommitmentsRupees:
        fireInputs.monthlyMFSIP + fireInputs.monthlyEPFContribution,
    monthlyEmiCommitmentsRupees: emiInputs.totalMonthlyEmi,
    horizonYears: fireInputs.targetYears.round(),
    inflationRate: fireInputs.expectedInflationRate,
  );
});

/// Riverpod provider exposing the 5 structured insurance plan archetypes.
final insurancePlanArchetypesProvider =
    Provider<List<InsurancePlanTemplate>>((ref) {
  final need = ref.watch(insuranceNeedAssessmentProvider);
  return InsuranceAdvisorService.buildPlanArchetypes(need);
});

/// Riverpod provider scoring all locally saved quotes against the live FIRE need.
final scoredInsuranceQuotesProvider = Provider<List<ScoredQuoteEntry>>((ref) {
  final need = ref.watch(insuranceNeedAssessmentProvider);
  final quotes = ref.watch(insuranceQuotesProvider);
  return quotes
      .map(
        (q) => ScoredQuoteEntry(
          quote: q,
          score: InsuranceAdvisorService.scoreQuote(quote: q, need: need),
        ),
      )
      .toList();
});
