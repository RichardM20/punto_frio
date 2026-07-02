import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/assistant_operating_cash_utils.dart';
import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/financial/financial_account_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

/// Tipo de operación para filtrar cuentas según el turno de caja.
enum CashShiftRoutingOperation {
  /// Cobros (ventas, abonos fiado).
  inboundCollection,

  /// Pagos y egresos (compras, gastos, proveedor, retiros).
  outboundPayment,

  /// Ingreso externo a una cuenta.
  externalCredit,
}

/// Contexto del turno con modelo caja mayor/menor activo.
class CashShiftRoutingContext {
  const CashShiftRoutingContext({
    required this.operatingCashAccountIds,
    required this.bankOperatingAccountId,
    required this.mainAccountId,
  });

  final Set<String> operatingCashAccountIds;
  final String? bankOperatingAccountId;
  final String? mainAccountId;

  bool get isActive =>
      operatingCashAccountIds.isNotEmpty || (bankOperatingAccountId?.isNotEmpty ?? false);
}

/// Filtra cuentas permitidas para [operation] y [method] bajo el turno.
List<FinancialAccountModel> filterAccountsForCashShiftRouting({
  required Iterable<FinancialAccountModel> accounts,
  required AccountType method,
  required CashShiftRoutingOperation operation,
  CashShiftRoutingContext? routing,
}) {
  if (routing == null || !routing.isActive) {
    return accounts.where((a) => a.accountType == method).toList();
  }

  return accounts
      .where(
        (account) =>
            account.accountType == method &&
            isAccountAllowedForCashShiftRouting(
              account: account,
              method: method,
              operation: operation,
              routing: routing,
            ),
      )
      .toList();
}

/// Indica si [account] puede usarse en la operación del turno.
bool isAccountAllowedForCashShiftRouting({
  required FinancialAccountModel account,
  required AccountType method,
  required CashShiftRoutingOperation operation,
  required CashShiftRoutingContext routing,
}) {
  if (method == AccountType.bank) {
    if (operation == CashShiftRoutingOperation.outboundPayment) {
      return true;
    }
    final bankId = routing.bankOperatingAccountId?.trim() ?? '';
    if (bankId.isEmpty) return false;
    return account.id == bankId;
  }

  switch (operation) {
    case CashShiftRoutingOperation.inboundCollection:
      return routing.operatingCashAccountIds.contains(account.id) &&
          !account.isCajaMayor;
    case CashShiftRoutingOperation.outboundPayment:
      final mainId = routing.mainAccountId?.trim() ?? '';
      if (mainId.isEmpty) return false;
      return account.id == mainId;
    case CashShiftRoutingOperation.externalCredit:
      if (method == AccountType.bank) {
        final bankId = routing.bankOperatingAccountId?.trim() ?? '';
        if (bankId.isEmpty) return false;
        return account.id == bankId;
      }
      return routing.operatingCashAccountIds.contains(account.id) &&
          !account.isCajaMayor;
  }
}

/// Valida tramos de pago contra las reglas del turno; sin efecto si [routing] es null.
void validatePaymentSplitsForCashShiftRouting({
  required List<PaymentSplit> splits,
  required CashShiftRoutingOperation operation,
  required Iterable<FinancialAccountModel> catalog,
  CashShiftRoutingContext? routing,
  AppRole? operatorRole,
  String? assistantDefaultOperatingCashAccountId,
}) {
  if (routing == null || !routing.isActive) return;

  if (operation == CashShiftRoutingOperation.inboundCollection) {
    validateAssistantInboundCashCollection(
      splits: splits,
      role: operatorRole,
      defaultOperatingCashAccountId: assistantDefaultOperatingCashAccountId,
      routing: routing,
    );
  }

  final byId = {for (final a in catalog) a.id: a};
  for (final split in splits) {
    final account = byId[split.financialAccountId];
    if (account == null) {
      throw const ValidationFailure(
        'La cuenta del pago no existe o no está activa.',
      );
    }
    final method = AccountType.fromValue(split.paymentMethod);
    if (!isAccountAllowedForCashShiftRouting(
      account: account,
      method: method,
      operation: operation,
      routing: routing,
    )) {
      throw ValidationFailure(
        _routingErrorMessage(operation: operation, method: method),
      );
    }
  }
}

/// Valida una cuenta suelta (gastos, abonos con un solo tramo, etc.).
void validateAccountForCashShiftRouting({
  required FinancialAccountModel account,
  required CashShiftRoutingOperation operation,
  CashShiftRoutingContext? routing,
}) {
  if (routing == null || !routing.isActive) return;
  if (!isAccountAllowedForCashShiftRouting(
    account: account,
    method: account.accountType,
    operation: operation,
    routing: routing,
  )) {
    throw ValidationFailure(
      _routingErrorMessage(
        operation: operation,
        method: account.accountType,
      ),
    );
  }
}

String emptyAccountsRoutingHint({
  required AccountType method,
  required CashShiftRoutingOperation operation,
  CashShiftRoutingContext? routing,
  AppRole? operatorRole,
  String? assistantDefaultOperatingCashAccountId,
}) {
  if (routing == null || !routing.isActive) {
    return 'No hay cuentas de ${method.displayName}. '
        'Crea una en Inventario (panel Cuentas).';
  }
  if (method == AccountType.cash &&
      operation == CashShiftRoutingOperation.inboundCollection) {
    final assistantBlock = assistantInboundCashCollectionBlockReason(
      role: operatorRole,
      defaultOperatingCashAccountId: assistantDefaultOperatingCashAccountId,
      routing: routing,
    );
    if (assistantBlock != null) return assistantBlock;
  }
  if (method == AccountType.bank) {
    if (operation == CashShiftRoutingOperation.outboundPayment) {
      return 'No hay cuentas bancarias. Crea una en Inventario (panel Cuentas).';
    }
    return 'No hay cuenta bancaria del turno. Ábrela al iniciar el día en Cierre de caja.';
  }
  return switch (operation) {
    CashShiftRoutingOperation.inboundCollection =>
      'No hay caja menor abierta en el turno para cobrar en efectivo.',
    CashShiftRoutingOperation.outboundPayment =>
      'Los pagos en efectivo solo salen de la caja mayor.',
    CashShiftRoutingOperation.externalCredit =>
      'No hay cuenta de efectivo permitida para este ingreso en el turno.',
  };
}

/// Cuentas activas filtradas por operación (dropdowns sin separar por método).
List<FinancialAccountModel> filterAllAccountsForCashShiftRouting({
  required Iterable<FinancialAccountModel> accounts,
  required CashShiftRoutingOperation operation,
  CashShiftRoutingContext? routing,
}) {
  if (routing == null || !routing.isActive) {
    return accounts.toList();
  }
  return accounts
      .where(
        (account) => isAccountAllowedForCashShiftRouting(
          account: account,
          method: account.accountType,
          operation: operation,
          routing: routing,
        ),
      )
      .toList();
}

String _routingErrorMessage({
  required CashShiftRoutingOperation operation,
  required AccountType method,
}) {
  if (method == AccountType.bank) {
    if (operation == CashShiftRoutingOperation.outboundPayment) {
      return 'La cuenta bancaria no está disponible para este pago.';
    }
    return 'Solo puedes usar la cuenta bancaria del turno abierto.';
  }
  return switch (operation) {
    CashShiftRoutingOperation.inboundCollection =>
      'En ventas y abonos el efectivo solo puede ir a cajas menores abiertas en el turno.',
    CashShiftRoutingOperation.outboundPayment =>
      'En pagos en efectivo solo puedes usar la caja mayor.',
    CashShiftRoutingOperation.externalCredit =>
      'Esa cuenta de efectivo no está permitida para ingresos en este turno.',
  };
}
