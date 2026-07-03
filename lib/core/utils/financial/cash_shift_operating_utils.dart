import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/financial/cash_shift_ledger_summary.dart';
import 'package:punto_frio_donde_angel/data/models/financial/cash_shift_model.dart';
import 'package:punto_frio_donde_angel/data/models/financial/financial_account_model.dart';

/// Cuentas de efectivo operativas (cajas menores): activas, no caja mayor.
Iterable<FinancialAccountModel> minorOperatingCashAccounts(
  Iterable<FinancialAccountModel> accounts,
) {
  return accounts.where(
    (account) =>
        account.isActive &&
        account.accountType == AccountType.cash &&
        !account.isCajaMayor,
  );
}

/// Mapa de apertura para el ledger: menores del turno + banco; legacy usa [openingBalances].
Map<String, int> cashShiftLedgerOpeningBalances({
  required Map<String, int> openingBalances,
  required Map<String, int> operatingOpenings,
  String? bankOperatingAccountId,
  int? bankOpeningBalanceCop,
}) {
  if (operatingOpenings.isNotEmpty) {
    final map = Map<String, int>.from(operatingOpenings);
    final bankId = bankOperatingAccountId?.trim() ?? '';
    if (bankId.isNotEmpty && bankOpeningBalanceCop != null) {
      map[bankId] = bankOpeningBalanceCop;
    }
    return map;
  }
  return Map<String, int>.from(openingBalances);
}

/// Suma de fondos a transferir desde caja mayor a menores.
int totalOperatingOpeningCop(Map<String, int> operatingOpenings) {
  return operatingOpenings.values.fold<int>(0, (sum, value) => sum + value);
}

/// Cuentas de efectivo a arquear al cierre: las abiertas en el turno, nunca caja mayor.
///
/// Modelo operating: claves de [CashShiftModel.operatingOpenings] (cajas menores elegidas).
/// Legacy: claves de [CashShiftModel.openingBalances].
Set<String> cashShiftArqueoAccountIds(CashShiftModel shift) {
  if (shift.usesOperatingOpenings) {
    return shift.operatingCashAccountIds;
  }
  return shift.openingBalances.keys
      .map((id) => id.trim())
      .where((id) => id.isNotEmpty)
      .toSet();
}

/// Misma regla a partir de mapas del documento Firestore al cerrar.
Set<String> cashShiftArqueoAccountIdsFromMaps({
  required Map<String, int> operatingOpenings,
  required Map<String, int> openingBalances,
}) {
  if (operatingOpenings.isNotEmpty) {
    return operatingOpenings.keys.toSet();
  }
  return openingBalances.keys.toSet();
}

/// Cuentas excluidas del resumen de cierre (caja mayor no opera en el turno).
Set<String> cashShiftLedgerExcludedAccountIds(CashShiftModel shift) {
  if (!shift.usesOperatingOpenings) return const {};
  final mainId = shift.mainAccountId.trim();
  if (mainId.isEmpty) return const {};
  return {mainId};
}

/// Total esperado del resumen de cierre sin cuentas excluidas (p. ej. caja mayor).
int cashShiftDisplayTotalExpectedCop({
  required CashShiftLedgerSummary ledger,
  required Set<String> excludeAccountIds,
}) {
  if (excludeAccountIds.isEmpty) return ledger.totalExpectedClosingCop;
  return ledger.accountLedgers
      .where((ledger) => !excludeAccountIds.contains(ledger.accountId))
      .fold<int>(0, (sum, ledger) => sum + ledger.expectedClosingCop);
}
