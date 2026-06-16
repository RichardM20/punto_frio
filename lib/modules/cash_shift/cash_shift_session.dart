import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';

/// Id del turno abierto y válido para adjuntar a operaciones; `null` si no aplica.
String? activeCashShiftIdOrNull() {
  if (!Get.isRegistered<CashShiftController>()) return null;
  final shift = CashShiftController.to;
  return shift.hasValidOpenShift ? shift.openShiftId : null;
}

/// Exige turno abierto del día para ventas/compras; muestra mensaje y retorna `false`.
bool requireValidCashShiftForSaleLikeOperation({
  String actionLabel = 'registrar ventas',
}) {
  if (!Get.isRegistered<CashShiftController>()) {
    CustomSnackbar.showFailure(
      const ValidationFailure(
        'Abre un turno de caja antes de continuar.',
      ),
    );
    return false;
  }
  final shift = CashShiftController.to;
  if (shift.hasValidOpenShift) return true;

  if (shift.isShiftOverdue) {
    final date = shift.overdueShiftDateLabel ?? 'día anterior';
    CustomSnackbar.showFailure(
      ValidationFailure(
        'Hay un turno abierto desde $date. Cierra la caja antes de $actionLabel.',
      ),
    );
    Get.toNamed(Routes.CASH_SHIFT);
    return false;
  }

  CustomSnackbar.showFailure(
    ValidationFailure(
      'Abre un turno de caja antes de $actionLabel.',
    ),
  );
  Get.toNamed(Routes.CASH_SHIFT);
  return false;
}
