import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';

bool _overdueGateShownThisSession = false;

/// Valida tramos de pago contra turno activo y perfil del operador.
void validatePaymentSplitsForActiveShiftRouting({
  required List<PaymentSplit> splits,
  required CashShiftRoutingOperation operation,
  required Iterable<FinancialAccountModel> catalog,
}) {
  final storage = UserSessionStorageService.instance;
  validatePaymentSplitsForCashShiftRouting(
    splits: splits,
    operation: operation,
    catalog: catalog,
    routing: activeCashShiftRoutingContextOrNull(),
    operatorRole: storage.role,
    assistantDefaultOperatingCashAccountId:
        storage.defaultOperatingCashAccountId,
  );
}

/// Mensaje cuando no hay cuentas permitidas en el turno actual.
String activeShiftAccountsRoutingHint({
  required AccountType method,
  required CashShiftRoutingOperation operation,
}) {
  final storage = UserSessionStorageService.instance;
  return emptyAccountsRoutingHint(
    method: method,
    operation: operation,
    routing: activeCashShiftRoutingContextOrNull(),
    operatorRole: storage.role,
    assistantDefaultOperatingCashAccountId:
        storage.defaultOperatingCashAccountId,
  );
}

/// Id del turno abierto y válido para adjuntar a operaciones; `null` si no aplica.
String? activeCashShiftIdOrNull() {
  if (!Get.isRegistered<CashShiftController>()) return null;
  final shift = CashShiftController.to;
  return shift.hasValidOpenShift ? shift.openShiftId : null;
}

/// Contexto de enrutamiento de cuentas del turno abierto (modelo mayor/menor).
CashShiftRoutingContext? activeCashShiftRoutingContextOrNull() {
  if (!Get.isRegistered<CashShiftController>()) return null;
  final shift = CashShiftController.to.currentOpenShift.value;
  if (shift == null || !shift.isOpen || !shift.usesOperatingOpenings) {
    return null;
  }
  return CashShiftRoutingContext(
    operatingCashAccountIds: shift.operatingCashAccountIds,
    bankOperatingAccountId: shift.bankOperatingAccountId,
    mainAccountId: shift.mainAccountId,
  );
}

/// Reinicia el gate de turno vencido (p. ej. al cerrar sesión).
void resetCashShiftOverdueGate() {
  _overdueGateShownThisSession = false;
}

/// Diálogo bloqueante si hay turno vencido al entrar al home (Stitch gate).
Future<void> showOverdueCashShiftDialogIfNeeded() async {
  if (_overdueGateShownThisSession) return;
  if (!Get.isRegistered<CashShiftController>()) return;

  final shift = CashShiftController.to;
  if (!shift.isShiftOverdue) return;

  final caps = AuthorizationService.instance.capabilities;
  if (!caps.canManageCashShift) return;

  _overdueGateShownThisSession = true;
  final date = shift.overdueShiftDateLabel ?? 'día anterior';

  await Get.dialog<void>(
    CustomAlertDialog(
      title: 'Cierre pendiente',
      showCancelButton: false,
      saveButtonLabel: 'Ir a cerrar caja',
      onSave: () {
        Get.back<void>();
        Get.toNamed(Routes.CASH_SHIFT);
      },
      content: Text(
        'Hay un turno abierto desde $date. Debes cerrarlo con arqueo '
        'antes de seguir operando el negocio.',
        style: AppDesignTextStyles.regularInter14(
          AppDesignColors.onSurfaceVariant,
        ),
      ),
    ),
    barrierDismissible: false,
  );
}

void _showCashShiftRequiredDialog({
  required String title,
  required String message,
  required bool canManageShift,
}) {
  Get.dialog<void>(
    CustomAlertDialog(
      title: title,
      showCancelButton: canManageShift,
      cancelButtonLabel: 'Cancelar',
      saveButtonLabel: canManageShift ? 'Ir a cierre de caja' : 'Entendido',
      onCancel: () => Get.back<void>(),
      onSave: () {
        Get.back<void>();
        if (canManageShift) {
          Get.toNamed(Routes.CASH_SHIFT);
        }
      },
      content: Text(
        message,
        style: AppDesignTextStyles.regularInter14(
          AppDesignColors.onSurfaceVariant,
        ),
      ),
    ),
    barrierDismissible: true,
  );
}

/// Exige turno abierto del día para ventas/compras; muestra diálogo y retorna `false`.
bool requireValidCashShiftForSaleLikeOperation({
  String actionLabel = 'registrar ventas',
}) {
  final caps = AuthorizationService.instance.capabilities;
  final canManageShift = caps.canManageCashShift;

  if (!Get.isRegistered<CashShiftController>()) {
    _showCashShiftRequiredDialog(
      title: 'Turno de caja requerido',
      message: 'Abre un turno de caja antes de $actionLabel.',
      canManageShift: canManageShift,
    );
    return false;
  }

  final shift = CashShiftController.to;
  if (shift.hasValidOpenShift) return true;

  if (shift.isShiftOverdue) {
    final date = shift.overdueShiftDateLabel ?? 'día anterior';
    _showCashShiftRequiredDialog(
      title: 'Cierre pendiente',
      message:
          'Hay un turno abierto desde $date. Cierra la caja con arqueo antes de $actionLabel.',
      canManageShift: canManageShift,
    );
    return false;
  }

  _showCashShiftRequiredDialog(
    title: 'Turno de caja requerido',
    message: 'Abre un turno de caja antes de $actionLabel.',
    canManageShift: canManageShift,
  );
  return false;
}
