import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';
import 'package:punto_frio_donde_angel/core/widgets/custom_snackbars.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/data/repositories/debt_repository.dart';

/// Detalle de una deuda: líneas, abonos y registro de pagos.
class DebtDetailController extends GetxController {
  static DebtDetailController get to => Get.find<DebtDetailController>();

  /// [debtId]: id del documento de deuda en Firestore; [userId]: dueño de la sesión (validación de abono).
  DebtDetailController({
    required this.debtId,
    required DebtRepository repository,
    required this.userId,
  }) : _repository = repository;

  /// Id del documento `debts/{debtId}`.
  final String debtId;

  /// `user_id` de Auth; se envía al registrar abonos.
  final String userId;
  final DebtRepository _repository;

  /// Cabecera actual o null si aún no cargó / no existe.
  final debt = Rxn<DebtModel>();

  /// Líneas fiadas (`lines`), orden por persistencia.
  final lines = <DebtLineModel>[].obs;

  /// Abonos (`payments`), más reciente primero (según repositorio).
  final payments = <DebtPaymentModel>[].obs;

  /// `true` mientras la primera carga o un refresh con overlay está en curso.
  final loading = true.obs;

  /// `true` mientras se persiste un abono.
  final isSubmitting = false.obs;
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
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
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
    isSubmitting.value = true;
    try {
      await _repository.registerDebtPayment(params);
      await refreshDetails(showLoadingOverlay: false);
      return true;
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
