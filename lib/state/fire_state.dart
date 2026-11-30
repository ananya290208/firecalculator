import '../models/dashboard_models.dart';
import '../models/debt_bucket_models.dart';
import '../models/drps_models.dart';
import '../models/fire_inputs.dart';
import '../models/fire_results.dart';
import '../models/insurance_models.dart';
import '../models/liabilities_emi_models.dart';
import '../models/milestone_expense_models.dart';
import '../models/physical_assets_models.dart';
import '../models/swp_sip_models.dart';

class FireState {
  final FireInputs fireInputs;
  final FireResults fireResults;
  final SwpSipInputs swpSipInputs;
  final SwpSipComparisonResults swpSipResults;
  final DebtBucketInputs debtBucketInputs;
  final DebtBucketResults debtBucketResults;
  final LiabilitiesEmiInputs liabilitiesInputs;
  final LiabilitiesEmiResults liabilitiesResults;
  final DrpsInputs drpsInputs;
  final DrpsResults drpsResults;
  final PhysicalAssetsInputs physicalInputs;
  final PhysicalAssetsResults physicalResults;
  final MilestoneExpensesSummary milestoneSummary;
  final List<MilestoneExpenseGoal> milestoneGoals;
  final InsuranceInputs insuranceInputs;
  final InsuranceResults insuranceResults;
  final ComprehensiveFireSummary dashboardSummary;
  final bool isAutoSaving;
  final String? lastSavedMessage;

  const FireState({
    required this.fireInputs,
    required this.fireResults,
    required this.swpSipInputs,
    required this.swpSipResults,
    required this.debtBucketInputs,
    required this.debtBucketResults,
    required this.liabilitiesInputs,
    required this.liabilitiesResults,
    required this.drpsInputs,
    required this.drpsResults,
    required this.physicalInputs,
    required this.physicalResults,
    required this.milestoneSummary,
    required this.milestoneGoals,
    required this.insuranceInputs,
    required this.insuranceResults,
    required this.dashboardSummary,
    this.isAutoSaving = false,
    this.lastSavedMessage,
  });

  FireState copyWith({
    FireInputs? fireInputs,
    FireResults? fireResults,
    SwpSipInputs? swpSipInputs,
    SwpSipComparisonResults? swpSipResults,
    DebtBucketInputs? debtBucketInputs,
    DebtBucketResults? debtBucketResults,
    LiabilitiesEmiInputs? liabilitiesInputs,
    LiabilitiesEmiResults? liabilitiesResults,
    DrpsInputs? drpsInputs,
    DrpsResults? drpsResults,
    PhysicalAssetsInputs? physicalInputs,
    PhysicalAssetsResults? physicalResults,
    MilestoneExpensesSummary? milestoneSummary,
    List<MilestoneExpenseGoal>? milestoneGoals,
    InsuranceInputs? insuranceInputs,
    InsuranceResults? insuranceResults,
    ComprehensiveFireSummary? dashboardSummary,
    bool? isAutoSaving,
    String? lastSavedMessage,
  }) {
    return FireState(
      fireInputs: fireInputs ?? this.fireInputs,
      fireResults: fireResults ?? this.fireResults,
      swpSipInputs: swpSipInputs ?? this.swpSipInputs,
      swpSipResults: swpSipResults ?? this.swpSipResults,
      debtBucketInputs: debtBucketInputs ?? this.debtBucketInputs,
      debtBucketResults: debtBucketResults ?? this.debtBucketResults,
      liabilitiesInputs: liabilitiesInputs ?? this.liabilitiesInputs,
      liabilitiesResults: liabilitiesResults ?? this.liabilitiesResults,
      drpsInputs: drpsInputs ?? this.drpsInputs,
      drpsResults: drpsResults ?? this.drpsResults,
      physicalInputs: physicalInputs ?? this.physicalInputs,
      physicalResults: physicalResults ?? this.physicalResults,
      milestoneSummary: milestoneSummary ?? this.milestoneSummary,
      milestoneGoals: milestoneGoals ?? this.milestoneGoals,
      insuranceInputs: insuranceInputs ?? this.insuranceInputs,
      insuranceResults: insuranceResults ?? this.insuranceResults,
      dashboardSummary: dashboardSummary ?? this.dashboardSummary,
      isAutoSaving: isAutoSaving ?? this.isAutoSaving,
      lastSavedMessage: lastSavedMessage ?? this.lastSavedMessage,
    );
  }
}
