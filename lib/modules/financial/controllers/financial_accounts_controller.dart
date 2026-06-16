import 'dart:async';

import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Estado reactivo del catálogo de cuentas (caja / banco) para toda la app.
class FinancialAccountsController extends GetxController {
  static FinancialAccountsController get to =>
      Get.find<FinancialAccountsController>();

  FinancialAccountsController({required FinancialRepository repository})
    : _repository = repository;

  final FinancialRepository _repository;

  final RxList<FinancialAccountModel> accounts = <FinancialAccountModel>[].obs;

  /// Suma de [currentBalance] de todas las cuentas activas en lista (COP).
  int get totalBalanceAcrossAccounts =>
      accounts.fold<int>(0, (sum, a) => sum + a.currentBalance);

  /// Cuenta activa marcada como caja mayor, si existe.
  FinancialAccountModel? get mainCashAccount {
    for (final a in accounts) {
      if (a.isCajaMayor) return a;
    }
    return null;
  }

  /// Hay al menos una cuenta activa designada como caja mayor.
  bool get hasMainCashAccount => mainCashAccount != null;

  StreamSubscription<List<FinancialAccountModel>>? _subscription;

  /// Suscribe [watchActiveAccounts] para mantener [accounts] en vivo.
  @override
  void onInit() {
    super.onInit();
    _subscription = _repository.watchActiveAccounts().listen((list) {
      accounts.assignAll(list);
    });
  }

  /// Cancela la suscripción al stream de cuentas.
  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }

  /// Cuentas activas que coinciden con el tipo de pago elegido.
  List<FinancialAccountModel> accountsOfType(AccountType type) {
    return accounts.where((a) => a.isActive && a.accountType == type).toList();
  }

  /// Registra una nueva cuenta en Firestore.
  Future<void> createAccount({
    required String name,
    required AccountType accountType,
    int initialBalance = 0,
    bool isCajaMayor = false,
  }) async {
    if (!AuthorizationService.instance.capabilities.canManageFinancialAccounts) {
      CustomSnackbar.showFailure(
        const PermissionFailure('Solo el dueño puede gestionar cuentas.'),
      );
      return;
    }
    if (isCajaMayor && hasMainCashAccount) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Ya hay una caja mayor activa. Edítala para desactivarla antes.',
        ),
      );
      return;
    }
    try {
      LoggerService.info(
        'FinancialAccountsController',
        'Creando cuenta: $name (${accountType.value})',
      );
      await _repository.createAccount(
        name: name.trim(),
        accountType: accountType,
        initialBalance: initialBalance,
        isCajaMayor: isCajaMayor,
      );
      LoggerService.success(
        'FinancialAccountsController',
        'Cuenta creada: $name',
      );
      Get.back();
      CustomSnackbar.showSuccess(title: 'Listo', message: 'Cuenta registrada');
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }

  /// Actualiza nombre y designación de caja mayor.
  Future<void> updateAccount({
    required FinancialAccountModel account,
    required String name,
    required bool isCajaMayor,
  }) async {
    if (!AuthorizationService.instance.capabilities.canManageFinancialAccounts) {
      CustomSnackbar.showFailure(
        const PermissionFailure('Solo el dueño puede gestionar cuentas.'),
      );
      return;
    }
    try {
      LoggerService.info(
        'FinancialAccountsController',
        'Actualizando cuenta ${account.id}',
      );
      await _repository.updateAccount(
        accountId: account.id,
        name: name.trim(),
        isCajaMayor: isCajaMayor,
      );
      LoggerService.success(
        'FinancialAccountsController',
        'Cuenta actualizada: $name',
      );
      Get.back();
      CustomSnackbar.showSuccess(title: 'Listo', message: 'Cuenta actualizada');
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }

  /// Elimina (desactiva) una cuenta y transfiere saldo a otra si aplica.
  Future<void> deactivateAccount({
    required String fromAccountId,
    String? transferToAccountId,
    required FinancialAccountModel account,
  }) async {
    if (!AuthorizationService.instance.capabilities.canManageFinancialAccounts) {
      CustomSnackbar.showFailure(
        const PermissionFailure('Solo el dueño puede eliminar cuentas.'),
      );
      return;
    }
    final others = accounts.where((a) => a.id != account.id).toList();
    if (others.isEmpty && account.currentBalance > 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'No puedes eliminar la única cuenta con saldo. Crea otra y transfiere antes.',
        ),
      );
      return;
    }
    try {
      LoggerService.info(
        'FinancialAccountsController',
        'Desactivando cuenta $fromAccountId → ${transferToAccountId ?? 'sin destino'}',
      );
      await _repository.deactivateAccount(
        fromAccountId: fromAccountId,
        transferToAccountId: transferToAccountId,
      );
      LoggerService.success(
        'FinancialAccountsController',
        'Cuenta desactivada',
      );
      Get.back();
      CustomSnackbar.showSuccess(title: 'Listo', message: 'Cuenta eliminada');
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }
}
