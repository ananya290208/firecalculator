import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/debt_bucket_models.dart';
import '../models/drps_models.dart';
import '../models/fire_inputs.dart';
import '../models/insurance_models.dart';
import '../models/liabilities_emi_models.dart';
import '../models/milestone_expense_models.dart';
import '../models/physical_assets_models.dart';
import '../models/swp_sip_models.dart';
import '../services/dashboard_service.dart';
import '../services/debt_bucket_service.dart';
import '../services/drps_service.dart';
import '../services/fire_calculator_service.dart';
import '../services/insurance_service.dart';
import '../services/liabilities_emi_service.dart';
import '../services/persistence_service.dart';
import '../services/physical_assets_service.dart';
import '../services/swp_sip_service.dart';
import 'fire_state.dart';

class FireStateNotifier extends StateNotifier<FireState> {
  FireStateNotifier() : super(_initialState());

  static FireState _initialState() {
    const fireInputs = FireInputs(
      targetYears: 6.0,
      currentMonthlyExpenses: 125000.0,
      expectedInflationRate: 0.06,
      currentMFValue: 35000000.0,
      currentMFCostBasis: 21000000.0,
      monthlyMFSIP: 90000.0,
      expectedMFReturn: 0.12,
      currentEPFBalance: 5000000.0,
      monthlyEPFContribution: 50000.0,
      expectedEPFReturn: 0.0825,
      upfrontMFCashOutRate: 0.0,
      ltcgTaxRate: 0.125,
    );

    const swpInputs = SwpSipInputs();
    const debtInputs = DebtBucketInputs();
    const emiInputs = LiabilitiesEmiInputs();
    const drpsInputs = DrpsInputs();
    const physicalInputs = PhysicalAssetsInputs();
    const milestoneSummary = MilestoneExpensesSummary();
    const insuranceInputs = InsuranceInputs();

    return _computeState(
      fireInputs: fireInputs,
      swpInputs: swpInputs,
      debtInputs: debtInputs,
      emiInputs: emiInputs,
      drpsInputs: drpsInputs,
      physicalInputs: physicalInputs,
      milestoneSummary: milestoneSummary,
      milestoneGoals: const [],
      insuranceInputs: insuranceInputs,
    );
  }

  static FireState _computeState({
    required FireInputs fireInputs,
    required SwpSipInputs swpInputs,
    required DebtBucketInputs debtInputs,
    required LiabilitiesEmiInputs emiInputs,
    required DrpsInputs drpsInputs,
    required PhysicalAssetsInputs physicalInputs,
    required MilestoneExpensesSummary milestoneSummary,
    required List<MilestoneExpenseGoal> milestoneGoals,
    required InsuranceInputs insuranceInputs,
    bool isAutoSaving = false,
    String? lastSavedMessage,
  }) {
    final fireResults = FireCalculatorService.calculate(fireInputs);
    final swpResults = SwpSipService.calculate(swpInputs);
    final debtResults = DebtBucketService.calculate(debtInputs);
    final emiResults = LiabilitiesEmiService.calculate(
      fireInputs: fireInputs,
      fireResults: fireResults,
      emiInputs: emiInputs,
    );
    final physicalResults = PhysicalAssetsService.calculate(
      inputs: physicalInputs,
      targetYears: fireInputs.targetYears,
    );
    final drpsResults = DrpsService.calculate(
      drpsInputs: drpsInputs,
      fireInputs: fireInputs,
      fireResults: fireResults,
      emiResults: emiResults,
      physicalResults: physicalResults,
      milestoneSummary: milestoneSummary,
    );
    final insuranceResults = InsuranceService().calculate(
      insuranceInputs: insuranceInputs,
      fireInputs: fireInputs,
      fireResults: fireResults,
      emiInputs: emiInputs,
      emiResults: emiResults,
      milestoneSummary: milestoneSummary,
      drpsInputs: drpsInputs,
      debtBucketResults: debtResults,
      physicalAssetsResults: physicalResults,
    );
    final dashboardSummary = DashboardService.calculate(
      fireInputs: fireInputs,
      fireResults: fireResults,
      emiInputs: emiInputs,
      emiResults: emiResults,
      physicalInputs: physicalInputs,
      physicalResults: physicalResults,
      milestoneGoals: milestoneGoals,
    );

    return FireState(
      fireInputs: fireInputs,
      fireResults: fireResults,
      swpSipInputs: swpInputs,
      swpSipResults: swpResults,
      debtBucketInputs: debtInputs,
      debtBucketResults: debtResults,
      liabilitiesInputs: emiInputs,
      liabilitiesResults: emiResults,
      drpsInputs: drpsInputs,
      drpsResults: drpsResults,
      physicalInputs: physicalInputs,
      physicalResults: physicalResults,
      milestoneSummary: milestoneSummary,
      milestoneGoals: milestoneGoals,
      insuranceInputs: insuranceInputs,
      insuranceResults: insuranceResults,
      dashboardSummary: dashboardSummary,
      isAutoSaving: isAutoSaving,
      lastSavedMessage: lastSavedMessage,
    );
  }

  void updateFireInputs(FireInputs newInputs) {
    state = _computeState(
      fireInputs: newInputs,
      swpInputs: state.swpSipInputs,
      debtInputs: state.debtBucketInputs,
      emiInputs: state.liabilitiesInputs,
      drpsInputs: state.drpsInputs,
      physicalInputs: state.physicalInputs,
      milestoneSummary: state.milestoneSummary,
      milestoneGoals: state.milestoneGoals,
      insuranceInputs: state.insuranceInputs,
    );
  }

  void updateFireField({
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
  }) {
    final updated = state.fireInputs.copyWith(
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
    updateFireInputs(updated);
  }

  void updateLiabilitiesInputs(LiabilitiesEmiInputs newInputs) {
    state = _computeState(
      fireInputs: state.fireInputs,
      swpInputs: state.swpSipInputs,
      debtInputs: state.debtBucketInputs,
      emiInputs: newInputs,
      drpsInputs: state.drpsInputs,
      physicalInputs: state.physicalInputs,
      milestoneSummary: state.milestoneSummary,
      milestoneGoals: state.milestoneGoals,
      insuranceInputs: state.insuranceInputs,
    );
  }

  void updateInsuranceInputs(InsuranceInputs newInputs) {
    final double oldApplied = state.insuranceInputs.includePremiumsInFireExpenses
        ? state.insuranceInputs.monthlyRetailPremiumEquivalent
        : 0.0;
    final double newApplied = newInputs.includePremiumsInFireExpenses
        ? newInputs.monthlyRetailPremiumEquivalent
        : 0.0;
    final double delta = newApplied - oldApplied;
    final FireInputs adjustedFireInputs = delta.abs() > 0.001
        ? state.fireInputs.copyWith(
            currentMonthlyExpenses: (state.fireInputs.currentMonthlyExpenses + delta)
                .clamp(0.0, double.infinity),
          )
        : state.fireInputs;

    state = _computeState(
      fireInputs: adjustedFireInputs,
      swpInputs: state.swpSipInputs,
      debtInputs: state.debtBucketInputs,
      emiInputs: state.liabilitiesInputs,
      drpsInputs: state.drpsInputs,
      physicalInputs: state.physicalInputs,
      milestoneSummary: state.milestoneSummary,
      milestoneGoals: state.milestoneGoals,
      insuranceInputs: newInputs,
    );
    InsuranceService.saveInputsLocally(newInputs);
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
    updateInsuranceInputs(
      state.insuranceInputs.copyWith(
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
      ),
    );
  }

  void updateDrpsInputs(DrpsInputs newInputs) {
    state = _computeState(
      fireInputs: state.fireInputs,
      swpInputs: state.swpSipInputs,
      debtInputs: state.debtBucketInputs,
      emiInputs: state.liabilitiesInputs,
      drpsInputs: newInputs,
      physicalInputs: state.physicalInputs,
      milestoneSummary: state.milestoneSummary,
      milestoneGoals: state.milestoneGoals,
      insuranceInputs: state.insuranceInputs,
    );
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
    final updated = state.drpsInputs.copyWith(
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
    updateDrpsInputs(updated);
  }

  // Quick-load presets
  void loadPreset3YearHorizon() {
    updateFireField(targetYears: 3.0);
  }

  void loadPreset6YearBaseline() {
    updateFireField(
      targetYears: 6.0,
      currentMonthlyExpenses: 125000.0,
      expectedInflationRate: 0.06,
      currentMFValue: 35000000.0,
      monthlyMFSIP: 90000.0,
      expectedMFReturn: 0.12,
      currentEPFBalance: 5000000.0,
      monthlyEPFContribution: 50000.0,
      expectedEPFReturn: 0.0825,
    );
  }

  void loadPreset7YearExtended() {
    updateFireField(targetYears: 7.0);
  }

  void loadPreset125kExpenses() {
    updateFireField(currentMonthlyExpenses: 125000.0);
  }

  void loadPreset200kExpenses() {
    updateFireField(currentMonthlyExpenses: 200000.0);
  }

  // Persistence methods
  String exportJson() => PersistenceService.exportToJson(state);
  String exportCsv() => PersistenceService.exportToCsv(state);

  bool importJson(String jsonString) {
    final result = PersistenceService.importFromJson(jsonString);
    if (result == null) return false;

    state = _computeState(
      fireInputs: result['fireInputs'] ?? state.fireInputs,
      swpInputs: state.swpSipInputs,
      debtInputs: state.debtBucketInputs,
      emiInputs: result['liabilitiesInputs'] ?? state.liabilitiesInputs,
      drpsInputs: result['drpsInputs'] ?? state.drpsInputs,
      physicalInputs: state.physicalInputs,
      milestoneSummary: state.milestoneSummary,
      milestoneGoals: state.milestoneGoals,
      insuranceInputs: state.insuranceInputs,
    );
    return true;
  }
}
