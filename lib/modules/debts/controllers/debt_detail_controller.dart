import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';
import 'package:punto_frio_donde_angel/core/widgets/custom_snackbars.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/data/repositories/debt_repository.dart';

/// Detalle de una deuda: líneas, abonos y registro de pagos.
class DebtDetailController extends GetxController {
  /// [debtId] id del documento en [collectionNameDebts].
  DebtDetailController({
    required this.debtId,
    required DebtRepository repository,
    required this.userId,
  }) : _repository = repository;

  final String debtId;
  final String userId;
  final DebtRepository _repository;

  final debt = Rxn<DebtModel>();
  final lines = <DebtLineModel>[].obs;
  final payments = <DebtPaymentModel>[].obs;
  final loading = true.obs;

  @override
  void onInit() {
    super.onInit();
    refreshDetails();
  }

  /// Recarga cabecera, líneas y abonos.
  ///
  /// [showLoadingOverlay] en falso evita ocultar la UI (p. ej. pull-to-refresh).
  Future<void> refreshDetails({bool showLoadingOverlay = true}) async {
    if (showLoadingOverlay) {
      loading.value = true;
    }
    try {
      final d = await _repository.getDebt(debtId);
      debt.value = d;
      lines.assignAll(await _repository.getDebtLines(debtId));
      payments.assignAll(await _repository.getDebtPayments(debtId));
    } catch (e, stack) {
      CustomSnackbar.showFailure(
        FailureMapper.fromAny(e, stackTrace: stack),
      );
    } finally {
      if (showLoadingOverlay) {
        loading.value = false;
      }
    }
  }

  /// Registra abono parcial o total; si liquida, el servicio genera la venta ledger.
  ///
  /// Devuelve `true` solo si el abono se persistió correctamente.
  Future<bool> registerPayment(RegisterDebtPaymentParams params) async {
    try {
      await _repository.registerDebtPayment(params);
      CustomSnackbar.showSuccess(title: 'Listo', message: 'Abono registrado');
      await refreshDetails();
      return true;
    } catch (e, stack) {
      CustomSnackbar.showFailure(
        FailureMapper.fromAny(e, stackTrace: stack),
      );
      return false;
    }
  }
}
