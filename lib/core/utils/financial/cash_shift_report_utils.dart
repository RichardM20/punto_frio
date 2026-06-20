import 'package:punto_frio_donde_angel/data/models/financial/cash_shift_model.dart';
import 'package:punto_frio_donde_angel/data/models/financial/cash_shift_report_data.dart';

/// Indica si la cuenta participa en el arqueo de efectivo del Reporte Z.
bool cashShiftReportIncludesAccountInArqueo({
  required CashShiftModel shift,
  required String accountId,
}) {
  if (shift.usesOperatingOpenings) {
    return shift.operatingCashAccountIds.contains(accountId);
  }
  final bankId = shift.bankOperatingAccountId?.trim() ?? '';
  if (bankId.isNotEmpty && accountId == bankId) return false;
  return true;
}

/// Arma bloque de conciliación bancaria para preview/PDF.
CashShiftReportBankReconciliation? buildCashShiftReportBankReconciliation({
  required CashShiftModel shift,
  required Map<String, String> accountNames,
  required Map<String, int> expectedClosing,
  int? bankClosingBalanceCop,
  int? bankVarianceCop,
}) {
  final bankId = shift.bankOperatingAccountId?.trim() ?? '';
  if (bankId.isEmpty) return null;

  final opening = shift.bankOpeningBalanceCop;
  if (opening == null) return null;

  final expected =
      shift.bankExpectedClosingCop ?? expectedClosing[bankId] ?? opening;
  final closing = bankClosingBalanceCop ?? shift.bankClosingBalanceCop;
  if (closing == null) return null;

  final variance =
      bankVarianceCop ?? shift.bankVarianceCop ?? (closing - expected);

  return CashShiftReportBankReconciliation(
    accountName: accountNames[bankId] ?? 'Cuenta bancaria',
    openingBalanceCop: opening,
    expectedClosingCop: expected,
    closingBalanceCop: closing,
    varianceCop: variance,
  );
}
