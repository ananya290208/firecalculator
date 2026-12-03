import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/dashboard_models.dart';
import '../models/debt_bucket_models.dart';
import '../models/drps_models.dart';
import '../models/fire_inputs.dart';
import '../models/fire_results.dart';
import '../models/insurance_models.dart';
import '../models/liabilities_emi_models.dart';
import '../models/milestone_expense_models.dart';
import '../models/physical_assets_models.dart';
import '../models/scenario_item.dart';
import '../models/swp_sip_models.dart';
import '../services/dashboard_service.dart';
import '../services/debt_bucket_service.dart';
import '../services/drps_service.dart';
import '../services/fire_calculator_service.dart';
import '../services/history_service.dart';
import '../services/insurance_service.dart';
import '../services/liabilities_emi_service.dart';
import '../services/persistence_service.dart';
import '../services/physical_assets_service.dart';
import '../services/swp_sip_service.dart';
import '../state/fire_state.dart';

class FireCalculatorController extends ChangeNotifier {
  final HistoryService historyService;

  FireInputs _inputs = const FireInputs();
  late FireResults _results;
  late List<ScenarioItem> _preBuiltScenarios;

  LiabilitiesEmiInputs _emiInputs = const LiabilitiesEmiInputs();
  late LiabilitiesEmiResults _emiResults;

  PhysicalAssetsInputs _physicalAssetsInputs = const PhysicalAssetsInputs();
  late PhysicalAssetsResults _physicalAssetsResults;

  List<MilestoneExpenseGoal> _milestoneGoals = [];
  late MilestoneExpensesSummary _milestoneSummary;

  InsuranceInputs _insuranceInputs = const InsuranceInputs();
  late InsuranceResults _insuranceResults;
  final InsuranceService _insuranceService = InsuranceService();
  double _appliedMonthlyInsurancePremium = 0.0;

  DrpsInputs _drpsInputs = const DrpsInputs();
  late DrpsResults _drpsResults;

  SwpSipInputs _swpSipInputs = const SwpSipInputs();
  late SwpSipComparisonResults _swpSipResults;

  DebtBucketInputs _debtBucketInputs = const DebtBucketInputs();
  late DebtBucketResults _debtBucketResults;

  late ComprehensiveFireSummary _dashboardSummary;

  Timer? _debounceTimer;

  FireCalculatorController({
    required this.historyService,
    bool autoRecordInitial = false,
  }) {
    _recalculate();
    if (autoRecordInitial && _inputs.currentMFValue > 0) {
      historyService.recordCombination(_inputs, _results, customTitle: 'Excel Initial Baseline');
    }
    _hydratePersistedInsuranceInputs();
  }

  Future<void> _hydratePersistedInsuranceInputs() async {
    final saved = await InsuranceService.loadInputsLocally();
    if (saved == null) return;
    _insuranceInputs = saved;
    if (saved.includePremiumsInFireExpenses &&
        _appliedMonthlyInsurancePremium == 0.0) {
      final monthly = saved.monthlyRetailPremiumEquivalent;
      _inputs = _inputs.copyWith(
        currentMonthlyExpenses: _inputs.currentMonthlyExpenses + monthly,
      );
      _appliedMonthlyInsurancePremium = monthly;
    }
    _recalculate();
    notifyListeners();
  }

  FireInputs get inputs => _inputs;
  FireResults get results => _results;
  List<ScenarioItem> get preBuiltScenarios => _preBuiltScenarios;

  LiabilitiesEmiInputs get emiInputs => _emiInputs;
  LiabilitiesEmiResults get emiResults => _emiResults;

  PhysicalAssetsInputs get physicalAssetsInputs => _physicalAssetsInputs;
  PhysicalAssetsResults get physicalAssetsResults => _physicalAssetsResults;

  List<MilestoneExpenseGoal> get milestoneGoals => List.unmodifiable(_milestoneGoals);
  MilestoneExpensesSummary get milestoneSummary => _milestoneSummary;

  InsuranceInputs get insuranceInputs => _insuranceInputs;
  InsuranceResults get insuranceResults => _insuranceResults;

  DrpsInputs get drpsInputs => _drpsInputs;
  DrpsResults get drpsResults => _drpsResults;

  SwpSipInputs get swpSipInputs => _swpSipInputs;
  SwpSipComparisonResults get swpSipResults => _swpSipResults;

  DebtBucketInputs get debtBucketInputs => _debtBucketInputs;
  DebtBucketResults get debtBucketResults => _debtBucketResults;

  ComprehensiveFireSummary get dashboardSummary => _dashboardSummary;

  void updateSwpSipInputs(SwpSipInputs newInputs) {
    _swpSipInputs = newInputs;
    _recalculate();
    notifyListeners();
  }

  void updateDebtBucketInputs(DebtBucketInputs newInputs) {
    _debtBucketInputs = newInputs;
    _recalculate();
    notifyListeners();
  }

  void updateDrpsInputs(DrpsInputs newInputs) {
    _drpsInputs = newInputs;
    _recalculate();
    notifyListeners();
  }

  void updateDrpsField({
    double? manualRingFencedGoals,
    double? manualDebtBucketBalance,
    bool? hasIndependentHealthCover,
    bool? hasSuperTopUp25L,
    bool? hasDedicatedMedicalBuffer,
    bool? hasRingFencedMilestones,
    bool? hasSpousalLongevityModeled,
    bool? hasUpdatedNominationsAndWill,
    bool? hasPostFirePurposePlan,
  }) {
    _drpsInputs = _drpsInputs.copyWith(
      manualRingFencedGoals: manualRingFencedGoals,
      manualDebtBucketBalance: manualDebtBucketBalance,
      hasIndependentHealthCover: hasIndependentHealthCover,
      hasSuperTopUp25L: hasSuperTopUp25L,
      hasDedicatedMedicalBuffer: hasDedicatedMedicalBuffer,
      hasRingFencedMilestones: hasRingFencedMilestones,
      hasSpousalLongevityModeled: hasSpousalLongevityModeled,
      hasUpdatedNominationsAndWill: hasUpdatedNominationsAndWill,
      hasPostFirePurposePlan: hasPostFirePurposePlan,
    );
    _recalculate();
    notifyListeners();
  }

  String exportScenarioJson() {
    return PersistenceService.exportToJson(
      FireState(
        fireInputs: _inputs,
        fireResults: _results,
        swpSipInputs: _swpSipInputs,
        swpSipResults: _swpSipResults,
        debtBucketInputs: _debtBucketInputs,
        debtBucketResults: _debtBucketResults,
        liabilitiesInputs: _emiInputs,
        liabilitiesResults: _emiResults,
        drpsInputs: _drpsInputs,
        drpsResults: _drpsResults,
        physicalInputs: _physicalAssetsInputs,
        physicalResults: _physicalAssetsResults,
        milestoneSummary: _milestoneSummary,
        milestoneGoals: _milestoneGoals,
        insuranceInputs: _insuranceInputs,
        insuranceResults: _insuranceResults,
        dashboardSummary: _dashboardSummary,
      ),
    );
  }

  String exportScenarioCsv() {
    return PersistenceService.exportToCsv(
      FireState(
        fireInputs: _inputs,
        fireResults: _results,
        swpSipInputs: _swpSipInputs,
        swpSipResults: _swpSipResults,
        debtBucketInputs: _debtBucketInputs,
        debtBucketResults: _debtBucketResults,
        liabilitiesInputs: _emiInputs,
        liabilitiesResults: _emiResults,
        drpsInputs: _drpsInputs,
        drpsResults: _drpsResults,
        physicalInputs: _physicalAssetsInputs,
        physicalResults: _physicalAssetsResults,
        milestoneSummary: _milestoneSummary,
        milestoneGoals: _milestoneGoals,
        insuranceInputs: _insuranceInputs,
        insuranceResults: _insuranceResults,
        dashboardSummary: _dashboardSummary,
      ),
    );
  }

  bool importScenarioJson(String jsonString) {
    final parsed = PersistenceService.importFromJson(jsonString);
    if (parsed == null) return false;
    if (parsed['fireInputs'] != null) {
      _inputs = parsed['fireInputs'] as FireInputs;
    }
    if (parsed['liabilitiesInputs'] != null) {
      _emiInputs = parsed['liabilitiesInputs'] as LiabilitiesEmiInputs;
    }
    if (parsed['swpSipInputs'] != null) {
      _swpSipInputs = parsed['swpSipInputs'] as SwpSipInputs;
    }
    if (parsed['debtBucketInputs'] != null) {
      _debtBucketInputs = parsed['debtBucketInputs'] as DebtBucketInputs;
    }
    if (parsed['drpsInputs'] != null) {
      _drpsInputs = parsed['drpsInputs'] as DrpsInputs;
    }
    _recalculate();
    notifyListeners();
    return true;
  }

  void updateInsuranceInputs(InsuranceInputs newInputs) {
    final double newMonthlyApplied = newInputs.includePremiumsInFireExpenses
        ? newInputs.monthlyRetailPremiumEquivalent
        : 0.0;
    final double delta = newMonthlyApplied - _appliedMonthlyInsurancePremium;
    if (delta.abs() > 0.001) {
      _inputs = _inputs.copyWith(
        currentMonthlyExpenses: max(0.0, _inputs.currentMonthlyExpenses + delta),
      );
      _appliedMonthlyInsurancePremium = newMonthlyApplied;
    }
    _insuranceInputs = newInputs;
    _recalculate();
    notifyListeners();
    InsuranceService.saveInputsLocally(_insuranceInputs);
  }

  void updateInsuranceField({
    bool? use30xTarget,
    double? existingTermLifeCover,
    int? termPolicyEndAgeOrYear,
    double? existingHealthBaseCover,
    double? existingSuperTopUpCover,
    bool? hasEmployerHealthCover,
    double? existingPersonalAccidentCover,
    double? existingCriticalIllnessCover,
    double? existingLiquidMedicalBuffer,
    bool? linkDebtBucketToMedicalBuffer,
    double? annualRetailInsurancePremium,
    bool? includePremiumsInFireExpenses,
  }) {
    final updated = _insuranceInputs.copyWith(
      use30xTarget: use30xTarget,
      existingTermLifeCover: existingTermLifeCover,
      termPolicyEndAgeOrYear: termPolicyEndAgeOrYear,
      existingHealthBaseCover: existingHealthBaseCover,
      existingSuperTopUpCover: existingSuperTopUpCover,
      hasEmployerHealthCover: hasEmployerHealthCover,
      existingPersonalAccidentCover: existingPersonalAccidentCover,
      existingCriticalIllnessCover: existingCriticalIllnessCover,
      existingLiquidMedicalBuffer: existingLiquidMedicalBuffer,
      linkDebtBucketToMedicalBuffer: linkDebtBucketToMedicalBuffer,
      annualRetailInsurancePremium: annualRetailInsurancePremium,
      includePremiumsInFireExpenses: includePremiumsInFireExpenses,
    );
    updateInsuranceInputs(updated);
  }

  void updateInputs(FireInputs newInputs, {bool autoSave = true}) {
    if (_inputs == newInputs) return;
    _inputs = newInputs;
    _recalculate();
    notifyListeners();

    if (autoSave) {
      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 1500), () {
        historyService.recordCombination(_inputs, _results);
      });
    }
  }

  void updateEmiInputs(LiabilitiesEmiInputs newEmiInputs) {
    _emiInputs = newEmiInputs;
    _recalculate();
    notifyListeners();
  }

  void updateEmiField({
    double? homeLoanEmi,
    double? carLoanEmi,
    double? personalLoanEmi,
    double? otherLoanEmi,
    double? customTotalMonthlyEmi,
    bool clearCustomTotal = false,
    int? remainingEmiMonths,
    double? loanInterestRate,
    double? outstandingLoanPrincipal,
    bool? enableSipSqueeze,
    double? reducedMonthlyMfSipDuringEmi,
    bool? discountPostRetirementEmiAtInflation,
  }) {
    final updated = _emiInputs.copyWith(
      homeLoanEmi: homeLoanEmi,
      carLoanEmi: carLoanEmi,
      personalLoanEmi: personalLoanEmi,
      otherLoanEmi: otherLoanEmi,
      customTotalMonthlyEmi: customTotalMonthlyEmi,
      clearCustomTotal: clearCustomTotal,
      remainingEmiMonths: remainingEmiMonths,
      loanInterestRate: loanInterestRate,
      outstandingLoanPrincipal: outstandingLoanPrincipal,
      enableSipSqueeze: enableSipSqueeze,
      reducedMonthlyMfSipDuringEmi: reducedMonthlyMfSipDuringEmi,
      discountPostRetirementEmiAtInflation:
          discountPostRetirementEmiAtInflation,
    );
    updateEmiInputs(updated);
  }

  // Physical Assets Methods
  void updatePhysicalAssets(PhysicalAssetsInputs newInputs) {
    _physicalAssetsInputs = newInputs;
    _recalculate();
    notifyListeners();
  }

  void updateGold({
    double? solidGoldValue,
    double? ornamentsGoldValue,
    double? expectedReturn,
    bool? includeSolidInFireCorpus,
    bool? includeOrnamentsInFireCorpus,
  }) {
    final updatedGold = _physicalAssetsInputs.gold.copyWith(
      solidGoldValue: solidGoldValue,
      ornamentsGoldValue: ornamentsGoldValue,
      expectedReturn: expectedReturn,
      includeSolidInFireCorpus: includeSolidInFireCorpus,
      includeOrnamentsInFireCorpus: includeOrnamentsInFireCorpus,
    );
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(gold: updatedGold));
  }

  void updateCash({
    double? cashInHand,
    double? fixedDeposits,
    List<DebtHolding>? holdings,
    double? expectedReturn,
    double? emergencyFundMonths,
  }) {
    final updatedCash = _physicalAssetsInputs.cash.copyWith(
      cashInHand: cashInHand,
      fixedDeposits: fixedDeposits,
      holdings: holdings,
      expectedReturn: expectedReturn,
      emergencyFundMonths: emergencyFundMonths,
    );
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(cash: updatedCash));
  }

  void addDebtHolding(DebtHolding holding) {
    final list = List<DebtHolding>.from(_physicalAssetsInputs.cash.holdings)..add(holding);
    final updatedCash = _physicalAssetsInputs.cash.copyWith(holdings: list);
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(cash: updatedCash));
  }

  void updateDebtHolding(DebtHolding updated) {
    final list = _physicalAssetsInputs.cash.holdings.map((h) => h.id == updated.id ? updated : h).toList();
    final updatedCash = _physicalAssetsInputs.cash.copyWith(holdings: list);
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(cash: updatedCash));
  }

  void removeDebtHolding(String id) {
    final list = _physicalAssetsInputs.cash.holdings.where((h) => h.id != id).toList();
    final updatedCash = _physicalAssetsInputs.cash.copyWith(holdings: list);
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(cash: updatedCash));
  }

  void addApartment(ApartmentProperty apartment) {
    final list = List<ApartmentProperty>.from(_physicalAssetsInputs.apartments)..add(apartment);
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(apartments: list));
  }

  void updateApartment(ApartmentProperty updated) {
    final list = _physicalAssetsInputs.apartments.map((a) => a.id == updated.id ? updated : a).toList();
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(apartments: list));
  }

  void removeApartment(String id) {
    final list = _physicalAssetsInputs.apartments.where((a) => a.id != id).toList();
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(apartments: list));
  }

  void setHomeAssetWithLoan({
    String? id,
    required String name,
    required double marketValue,
    required double loanBalance,
    required double monthlyEmi,
    required int remainingMonths,
    double loanInterestRate = 0.085,
  }) {
    // 1. Find existing self-occupied/primary home apartment or create one
    final apartments = List<ApartmentProperty>.from(_physicalAssetsInputs.apartments);
    final idx = apartments.indexWhere((a) => (id != null && a.id == id) || a.isSelfOccupied || a.id == 'primary_home');
    final home = ApartmentProperty(
      id: idx >= 0 ? apartments[idx].id : (id ?? 'primary_home'),
      name: name.trim().isEmpty ? 'Primary Residence' : name.trim(),
      marketValue: marketValue,
      hasMortgage: loanBalance > 0 || monthlyEmi > 0,
      mortgageBalance: loanBalance,
      monthlyEmi: monthlyEmi,
      remainingEmiMonths: remainingMonths,
      loanInterestRate: loanInterestRate > 0 ? loanInterestRate : 0.085,
      isSelfOccupied: true,
      monetizeAtRetirement: false,
    );

    if (idx >= 0) {
      apartments[idx] = home;
    } else {
      apartments.insert(0, home);
    }
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(apartments: apartments));

    // 2. Auto-populate into the EMI inputs
    final currentTotal = _emiInputs.customTotalMonthlyEmi ?? _emiInputs.totalMonthlyEmi;
    final newTotal = max(currentTotal, monthlyEmi);
    updateEmiField(
      homeLoanEmi: monthlyEmi,
      loanInterestRate: loanInterestRate > 0 ? loanInterestRate : _emiInputs.loanInterestRate,
      outstandingLoanPrincipal: loanBalance > 0 ? loanBalance : _emiInputs.outstandingLoanPrincipal,
      remainingEmiMonths: remainingMonths > 0 ? remainingMonths : _emiInputs.remainingEmiMonths,
      customTotalMonthlyEmi: newTotal > 0 ? newTotal : null,
      clearCustomTotal: newTotal == 0,
    );
  }

  void removeHomeAssetLoan(String id) {
    final apartments = _physicalAssetsInputs.apartments.where((a) => a.id != id).toList();
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(apartments: apartments));
    updateEmiField(
      homeLoanEmi: 0.0,
      clearCustomTotal: true,
    );
  }

  void addLand(LandProperty land) {
    final list = List<LandProperty>.from(_physicalAssetsInputs.lands)..add(land);
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(lands: list));
  }

  void updateLand(LandProperty updated) {
    final list = _physicalAssetsInputs.lands.map((l) => l.id == updated.id ? updated : l).toList();
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(lands: list));
  }

  void removeLand(String id) {
    final list = _physicalAssetsInputs.lands.where((l) => l.id != id).toList();
    updatePhysicalAssets(_physicalAssetsInputs.copyWith(lands: list));
  }

  void updateField({
    double? targetYears,
    double? currentMonthlyExpenses,
    double? expectedInflationRate,
    double? currentMFValue,
    double? currentMFCostBasis,
    double? monthlyMFSIP,
    double? expectedMFReturn,
    double? currentEPFBalance,
    double? monthlyEPFContribution,
    double? expectedEPFReturn,
    double? upfrontMFCashOutRate,
    double? ltcgTaxRate,
    bool autoSave = true,
  }) {
    final updated = _inputs.copyWith(
      targetYears: targetYears,
      currentMonthlyExpenses: currentMonthlyExpenses,
      expectedInflationRate: expectedInflationRate,
      currentMFValue: currentMFValue,
      currentMFCostBasis: currentMFCostBasis,
      monthlyMFSIP: monthlyMFSIP,
      expectedMFReturn: expectedMFReturn,
      currentEPFBalance: currentEPFBalance,
      monthlyEPFContribution: monthlyEPFContribution,
      expectedEPFReturn: expectedEPFReturn,
      upfrontMFCashOutRate: upfrontMFCashOutRate,
      ltcgTaxRate: ltcgTaxRate,
    );
    updateInputs(updated, autoSave: autoSave);
  }

  // Milestone Expense Goals Methods
  void addMilestoneGoal(MilestoneExpenseGoal goal) {
    _milestoneGoals = List<MilestoneExpenseGoal>.from(_milestoneGoals)..add(goal);
    _recalculate();
    notifyListeners();
  }

  void updateMilestoneGoal(MilestoneExpenseGoal updated) {
    _milestoneGoals = _milestoneGoals.map((g) => g.id == updated.id ? updated : g).toList();
    _recalculate();
    notifyListeners();
  }

  void removeMilestoneGoal(String id) {
    _milestoneGoals = _milestoneGoals.where((g) => g.id != id).toList();
    _recalculate();
    notifyListeners();
  }

  void setMilestoneGoals(List<MilestoneExpenseGoal> goals) {
    _milestoneGoals = List<MilestoneExpenseGoal>.from(goals);
    _recalculate();
    notifyListeners();
  }

  void resetMilestoneGoals() {
    _milestoneGoals = [];
    _recalculate();
    notifyListeners();
  }

  void resetToBlank() {
    _swpSipInputs = const SwpSipInputs();
    _debtBucketInputs = const DebtBucketInputs();
    _physicalAssetsInputs = const PhysicalAssetsInputs();
    _emiInputs = const LiabilitiesEmiInputs();
    _milestoneGoals = [];
    _inputs = const FireInputs();
    _recalculate();
    notifyListeners();
  }

  void resetToExcelDefault() {
    updateInputs(FireInputs.excelDefaults(), autoSave: false);
    historyService.recordCombination(_inputs, _results, customTitle: 'Excel Default (3Y, ₹1.25L)');
  }

  void applyScenario(ScenarioItem scenario) {
    final updated = scenario.toFireInputs(_inputs);
    updateInputs(updated, autoSave: false);
    historyService.recordCombination(_inputs, _results, customTitle: scenario.name);
  }

  void loadCombination(FireInputs savedInputs, String title) {
    updateInputs(savedInputs, autoSave: false);
    historyService.recordCombination(_inputs, _results, customTitle: title);
  }

  void saveCurrentToHistory({String? customName}) {
    historyService.recordCombination(
      _inputs,
      _results,
      customTitle: customName,
    );
  }

  void _recalculate() {
    _results = FireCalculatorService.calculate(_inputs);
    _preBuiltScenarios = FireCalculatorService.calculatePreBuiltScenarios(_inputs);
    _emiResults = LiabilitiesEmiService.calculate(
      fireInputs: _inputs,
      fireResults: _results,
      emiInputs: _emiInputs,
    );
    _physicalAssetsResults = PhysicalAssetsService.calculate(
      inputs: _physicalAssetsInputs,
      targetYears: _inputs.targetYears,
    );
    _milestoneSummary = MilestoneExpensesSummary.calculate(
      goals: _milestoneGoals,
      retirementYears: _inputs.targetYears,
      expectedReturnRate:
          _inputs.expectedMFReturn > 0 ? _inputs.expectedMFReturn : 0.12,
    );
    _dashboardSummary = DashboardService.calculate(
      fireInputs: _inputs,
      fireResults: _results,
      emiInputs: _emiInputs,
      emiResults: _emiResults,
      physicalInputs: _physicalAssetsInputs,
      physicalResults: _physicalAssetsResults,
      milestoneGoals: _milestoneGoals,
    );
    _swpSipResults = SwpSipService.calculate(_swpSipInputs);
    _debtBucketResults = DebtBucketService.calculate(_debtBucketInputs);
    _insuranceResults = _insuranceService.calculate(
      insuranceInputs: _insuranceInputs,
      fireInputs: _inputs,
      fireResults: _results,
      emiInputs: _emiInputs,
      emiResults: _emiResults,
      milestoneSummary: _milestoneSummary,
      drpsInputs: _drpsInputs,
      debtBucketResults: _debtBucketResults,
      physicalAssetsResults: _physicalAssetsResults,
    );
    _drpsResults = DrpsService.calculate(
      drpsInputs: _drpsInputs,
      fireInputs: _inputs,
      fireResults: _results,
      emiResults: _emiResults,
      physicalResults: _physicalAssetsResults,
      milestoneSummary: _milestoneSummary,
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
