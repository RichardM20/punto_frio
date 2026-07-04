import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_close_reminder_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';

bool _overdueGateShownThisSession = false;
bool _reminderTimeGateShownThisSession = false;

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

/// Reinicia los gates de cierre al entrar al home (p. ej. al cerrar sesión).
void resetCashShiftCloseGateSession() {
  _overdueGateShownThisSession = false;
  _reminderTimeGateShownThisSession = false;
}

/// Reinicia el gate de turno vencido (p. ej. al cerrar sesión).
void resetCashShiftOverdueGate() => resetCashShiftCloseGateSession();

/// Diálogo al entrar al home si hay turno vencido o llegó la hora del recordatorio.
Future<void> showCashShiftCloseGateDialogIfNeeded() async {
  if (!Get.isRegistered<CashShiftController>()) return;

  final caps = AuthorizationService.instance.capabilities;
  if (!caps.canManageCashShift) return;

  final shift = CashShiftController.to;
  if (shift.isShiftOverdue) {
    await _showOverdueCashShiftGateDialog(shift);
    return;
  }

  await _showConfiguredReminderGateDialogIfNeeded(shift);
}

/// Alias del gate del home (turno vencido + recordatorio configurado).
Future<void> showOverdueCashShiftDialogIfNeeded() =>
    showCashShiftCloseGateDialogIfNeeded();

Future<void> _showOverdueCashShiftGateDialog(CashShiftController shift) async {
  if (_overdueGateShownThisSession) return;

  _overdueGateShownThisSession = true;
  final date = shift.overdueShiftDateLabel ?? 'día anterior';

  await Get.dialog<void>(
    CustomAlertDialog(
      title: 'Cierre pendiente',
      showCancelButton: false,
      saveButtonLabel: 'Cerrar caja',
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

Future<void> _showConfiguredReminderGateDialogIfNeeded(
  CashShiftController shift,
) async {
  if (_reminderTimeGateShownThisSession) return;
  if (!Get.isRegistered<CashCloseReminderController>()) return;

  final reminder = CashCloseReminderController.to;
  if (!reminder.isOwner) return;

  await reminder.ensurePreferencesLoaded();

  if (!shouldShowCashCloseReminderBanner(
    hasOpenShift: shift.hasOpenShift,
    isShiftOverdue: false,
    reminderEnabled: reminder.enabled.value,
    reminderHour: reminder.hour.value,
    reminderMinute: reminder.minute.value,
  )) {
    return;
  }

  _reminderTimeGateShownThisSession = true;
  final configuredTime = formatReminderClockTimeEs(
    hour: reminder.hour.value,
    minute: reminder.minute.value,
  );

  await Get.dialog<void>(
    CustomAlertDialog(
      title: 'Es hora de cerrar la caja',
      showCancelButton: true,
      cancelButtonLabel: 'Después',
      saveButtonLabel: 'Ir a cierre de caja',
      onCancel: () => Get.back<void>(),
      onSave: () {
        Get.back<void>();
        Get.toNamed(Routes.CASH_SHIFT);
      },
      content: Text(
        'Tienes un turno abierto y ya pasó la hora del aviso ($configuredTime). '
        'Revisa el arqueo y cierra la caja del día.',
        style: AppDesignTextStyles.regularInter14(
          AppDesignColors.onSurfaceVariant,
        ),
      ),
    ),
    barrierDismissible: true,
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
