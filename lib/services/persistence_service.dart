import 'dart:convert';
import '../models/drps_models.dart';
import '../models/fire_inputs.dart';
import '../models/liabilities_emi_models.dart';
import '../state/fire_state.dart';

class PersistenceService {
  /// Serializes the complete FIRE & DRPS scenario to a JSON string
  static String exportToJson(FireState state) {
    final Map<String, dynamic> data = {
      'version': '1.0',
      'timestamp': DateTime.now().toIso8601String(),
      'fireInputs': {
        'targetYears': state.fireInputs.targetYears,
        'currentMonthlyExpenses': state.fireInputs.currentMonthlyExpenses,
        'expectedInflationRate': state.fireInputs.expectedInflationRate,
        'currentMFValue': state.fireInputs.currentMFValue,
        'currentMFCostBasis': state.fireInputs.currentMFCostBasis,
        'monthlyMFSIP': state.fireInputs.monthlyMFSIP,
        'expectedMFReturn': state.fireInputs.expectedMFReturn,
        'currentEPFBalance': state.fireInputs.currentEPFBalance,
        'monthlyEPFContribution': state.fireInputs.monthlyEPFContribution,
        'expectedEPFReturn': state.fireInputs.expectedEPFReturn,
        'upfrontMFCashOutRate': state.fireInputs.upfrontMFCashOutRate,
        'ltcgTaxRate': state.fireInputs.ltcgTaxRate,
      },
      'liabilitiesInputs': {
        'homeLoanEmi': state.liabilitiesInputs.homeLoanEmi,
        'carLoanEmi': state.liabilitiesInputs.carLoanEmi,
        'personalLoanEmi': state.liabilitiesInputs.personalLoanEmi,
        'otherLoanEmi': state.liabilitiesInputs.otherLoanEmi,
        'remainingEmiMonths': state.liabilitiesInputs.remainingEmiMonths,
        'loanInterestRate': state.liabilitiesInputs.loanInterestRate,
        'enableSipSqueeze': state.liabilitiesInputs.enableSipSqueeze,
        'reducedMonthlyMfSipDuringEmi':
            state.liabilitiesInputs.reducedMonthlyMfSipDuringEmi,
      },
      'drpsInputs': {
        'manualRingFencedGoals': state.drpsInputs.manualRingFencedGoals,
        'manualDebtBucketBalance': state.drpsInputs.manualDebtBucketBalance,
        'hasIndependentHealthCover': state.drpsInputs.hasIndependentHealthCover,
        'hasSuperTopUp25L': state.drpsInputs.hasSuperTopUp25L,
        'hasDedicatedMedicalBuffer': state.drpsInputs.hasDedicatedMedicalBuffer,
        'hasRingFencedMilestones': state.drpsInputs.hasRingFencedMilestones,
        'hasSpousalLongevityModeled':
            state.drpsInputs.hasSpousalLongevityModeled,
        'hasUpdatedNominationsAndWill':
            state.drpsInputs.hasUpdatedNominationsAndWill,
        'hasPostFirePurposePlan': state.drpsInputs.hasPostFirePurposePlan,
      },
      'summary': {
        'totalProjectedCorpus': state.fireResults.totalProjectedCorpus,
        'futureAnnualExpenses': state.fireResults.futureAnnualExpenses,
        'drpsScore': state.drpsResults.totalScore,
        'drpsTier': state.drpsResults.tier.title,
      }
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Deserializes a JSON string into state inputs
  static Map<String, dynamic>? importFromJson(String jsonString) {
    try {
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
      final fMap = decoded['fireInputs'] as Map<String, dynamic>?;
      final lMap = decoded['liabilitiesInputs'] as Map<String, dynamic>?;
      final dMap = decoded['drpsInputs'] as Map<String, dynamic>?;

      FireInputs? fireInputs;
      if (fMap != null) {
        fireInputs = FireInputs(
          targetYears: (fMap['targetYears'] as num?)?.toDouble() ?? 6.0,
          currentMonthlyExpenses:
              (fMap['currentMonthlyExpenses'] as num?)?.toDouble() ?? 125000.0,
          expectedInflationRate:
              (fMap['expectedInflationRate'] as num?)?.toDouble() ?? 0.06,
          currentMFValue:
              (fMap['currentMFValue'] as num?)?.toDouble() ?? 35000000.0,
          currentMFCostBasis:
              (fMap['currentMFCostBasis'] as num?)?.toDouble() ?? 21000000.0,
          monthlyMFSIP: (fMap['monthlyMFSIP'] as num?)?.toDouble() ?? 90000.0,
          expectedMFReturn:
              (fMap['expectedMFReturn'] as num?)?.toDouble() ?? 0.12,
          currentEPFBalance:
              (fMap['currentEPFBalance'] as num?)?.toDouble() ?? 5000000.0,
          monthlyEPFContribution:
              (fMap['monthlyEPFContribution'] as num?)?.toDouble() ?? 50000.0,
          expectedEPFReturn:
              (fMap['expectedEPFReturn'] as num?)?.toDouble() ?? 0.0825,
          upfrontMFCashOutRate:
              (fMap['upfrontMFCashOutRate'] as num?)?.toDouble() ?? 0.0,
          ltcgTaxRate: (fMap['ltcgTaxRate'] as num?)?.toDouble() ?? 0.125,
        );
      }

      LiabilitiesEmiInputs? liabilitiesInputs;
      if (lMap != null) {
        liabilitiesInputs = LiabilitiesEmiInputs(
          homeLoanEmi: (lMap['homeLoanEmi'] as num?)?.toDouble() ?? 0.0,
          carLoanEmi: (lMap['carLoanEmi'] as num?)?.toDouble() ?? 0.0,
          personalLoanEmi:
              (lMap['personalLoanEmi'] as num?)?.toDouble() ?? 0.0,
          otherLoanEmi: (lMap['otherLoanEmi'] as num?)?.toDouble() ?? 0.0,
          remainingEmiMonths: (lMap['remainingEmiMonths'] as num?)?.toInt() ?? 0,
          loanInterestRate:
              (lMap['loanInterestRate'] as num?)?.toDouble() ?? 0.085,
          enableSipSqueeze: lMap['enableSipSqueeze'] as bool? ?? false,
          reducedMonthlyMfSipDuringEmi:
              (lMap['reducedMonthlyMfSipDuringEmi'] as num?)?.toDouble() ?? 0.0,
        );
      }

      DrpsInputs? drpsInputs;
      if (dMap != null) {
        drpsInputs = DrpsInputs(
          manualRingFencedGoals:
              (dMap['manualRingFencedGoals'] as num?)?.toDouble(),
          manualDebtBucketBalance:
              (dMap['manualDebtBucketBalance'] as num?)?.toDouble(),
          hasIndependentHealthCover:
              dMap['hasIndependentHealthCover'] as bool? ?? true,
          hasSuperTopUp25L: dMap['hasSuperTopUp25L'] as bool? ?? true,
          hasDedicatedMedicalBuffer:
              dMap['hasDedicatedMedicalBuffer'] as bool? ?? true,
          hasRingFencedMilestones:
              dMap['hasRingFencedMilestones'] as bool? ?? true,
          hasSpousalLongevityModeled:
              dMap['hasSpousalLongevityModeled'] as bool? ?? true,
          hasUpdatedNominationsAndWill:
              dMap['hasUpdatedNominationsAndWill'] as bool? ?? false,
          hasPostFirePurposePlan:
              dMap['hasPostFirePurposePlan'] as bool? ?? true,
        );
      }

      return {
        'fireInputs': fireInputs,
        'liabilitiesInputs': liabilitiesInputs,
        'drpsInputs': drpsInputs,
      };
    } catch (_) {
      return null;
    }
  }

  /// Exports the scenario summary and 6-pillar breakdown as a clean CSV string
  static String exportToCsv(FireState state) {
    final buffer = StringBuffer();
    buffer.writeln('METRIC,VALUE,UNIT/STATUS');
    buffer.writeln('Target Horizon,${state.fireInputs.targetYears},Years');
    buffer.writeln(
        'Current Monthly Expenses,₹${state.fireInputs.currentMonthlyExpenses.toStringAsFixed(0)},INR');
    buffer.writeln(
        'Future Annual Expenses,₹${state.fireResults.futureAnnualExpenses.toStringAsFixed(0)},INR');
    buffer.writeln(
        'Total Projected Corpus,₹${state.fireResults.totalProjectedCorpus.toStringAsFixed(0)},INR');
    buffer.writeln(
        '25x FIRE Target (4.0% SWR),₹${state.fireResults.fireTarget25x.toStringAsFixed(0)},INR');
    buffer.writeln(
        '30x FIRE Target (3.33% SWR),₹${state.fireResults.fireTarget30x.toStringAsFixed(0)},INR');
    buffer.writeln(
        '25x Surplus / Deficit,₹${state.fireResults.surplus25x.toStringAsFixed(0)},INR');
    buffer.writeln('');
    buffer.writeln('DESI RETIREMENT 100-POINT READINESS CHECK,SCORE,MAX');
    buffer.writeln(
        'Dimension 1: Free Corpus & Withdrawal Margin,${state.drpsResults.pillar1Score},30');
    buffer.writeln(
        'Dimension 2: Cashflow Runway & Market Cushion,${state.drpsResults.pillar2Score},20');
    buffer.writeln(
        'Dimension 3: Medical & Family Health Shield,${state.drpsResults.pillar3Score},20');
    buffer.writeln(
        'Dimension 4: Debt-Free Exit & Family Goals,${state.drpsResults.pillar4Score},10');
    buffer.writeln(
        'Dimension 5: Inflation & Multi-Decade Horizon,${state.drpsResults.pillar5Score},10');
    buffer.writeln(
        'Dimension 6: Legacy Paperwork & Next-Chapter Plan,${state.drpsResults.pillar6Score},10');
    buffer.writeln(
        'TOTAL READINESS INDEX,${state.drpsResults.totalScore},100');
    buffer.writeln('READINESS LEVEL,${state.drpsResults.tier.title},');
    return buffer.toString();
  }
}
