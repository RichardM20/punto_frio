import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/cash_shift_account_routing.dart';
import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/financial/financial_account_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

/// Cuenta de cobro en efectivo preferida del operador (ayudante).
String? preferredAssistantInboundCashAccountId({
  required AppRole? role,
  required String? defaultOperatingCashAccountId,
  required CashShiftRoutingContext? routing,
}) {
  if (role != AppRole.assistant) return null;
  final assigned = defaultOperatingCashAccountId?.trim() ?? '';
  if (assigned.isEmpty) return null;
  if (routing == null || !routing.isActive) return assigned;
  if (!routing.operatingCashAccountIds.contains(assigned)) return null;
  return assigned;
}

/// Bloquea cobros en efectivo del ayudante si falta asignación o no está en el turno.
String? assistantInboundCashCollectionBlockReason({
  required AppRole? role,
  required String? defaultOperatingCashAccountId,
  required CashShiftRoutingContext? routing,
}) {
  if (role != AppRole.assistant) return null;
  if (routing == null || !routing.isActive) return null;

  final assigned = defaultOperatingCashAccountId?.trim() ?? '';
  if (assigned.isEmpty) {
    return 'Tu caja menor no está asignada. Pide al dueño que la configure en Inventario → Ayudantes.';
  }
  if (!routing.operatingCashAccountIds.contains(assigned)) {
    return 'Tu caja menor asignada no está abierta en el turno de hoy. '
        'Pide al dueño que transfiera fondo a esa caja al abrir el día.';
  }
  return null;
}

/// Resuelve la cuenta preferida del ayudante dentro de [eligible].
FinancialAccountModel? resolvePreferredInboundCashAccount({
  required Iterable<FinancialAccountModel> eligible,
  required AppRole? role,
  required String? defaultOperatingCashAccountId,
  required CashShiftRoutingContext? routing,
}) {
  final preferredId = preferredAssistantInboundCashAccountId(
    role: role,
    defaultOperatingCashAccountId: defaultOperatingCashAccountId,
    routing: routing,
  );
  if (preferredId == null) return null;
  for (final account in eligible) {
    if (account.id == preferredId) return account;
  }
  return null;
}

/// Valida cobros en efectivo del ayudante antes de confirmar venta/abono.
void validateAssistantInboundCashCollection({
  required List<PaymentSplit> splits,
  required AppRole? role,
  required String? defaultOperatingCashAccountId,
  required CashShiftRoutingContext? routing,
}) {
  final hasCash = splits.any(
    (s) => AccountType.fromValue(s.paymentMethod) == AccountType.cash,
  );
  if (!hasCash) return;

  final block = assistantInboundCashCollectionBlockReason(
    role: role,
    defaultOperatingCashAccountId: defaultOperatingCashAccountId,
    routing: routing,
  );
  if (block != null) {
    throw ValidationFailure(block);
  }
}
