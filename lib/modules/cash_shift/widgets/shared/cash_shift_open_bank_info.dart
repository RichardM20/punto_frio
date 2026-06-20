import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';

/// Datos de la cuenta bancaria operativa del turno abierto.
class CashShiftOpenBankInfo {
  const CashShiftOpenBankInfo({
    required this.accountName,
    required this.openingBalanceCop,
    this.expectedClosingCop,
  });

  final String accountName;
  final int openingBalanceCop;
  final int? expectedClosingCop;
}

/// Resuelve banco del turno y saldo esperado desde el ledger abierto.
CashShiftOpenBankInfo? cashShiftOpenBankInfo(
  CashShiftModel shift,
  CashShiftController shiftCtrl,
) {
  final bankId = shift.bankOperatingAccountId?.trim() ?? '';
  final opening = shift.bankOpeningBalanceCop;
  if (bankId.isEmpty || opening == null) return null;

  final accountName = shiftCtrl.accountNamesById()[bankId] ?? 'Cuenta bancaria';
  final expected =
      shiftCtrl.openShiftLedger.value?.expectedClosingByAccountId[bankId];

  return CashShiftOpenBankInfo(
    accountName: accountName,
    openingBalanceCop: opening,
    expectedClosingCop: expected,
  );
}
