import 'dart:async';

import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Estado reactivo del catálogo de cuentas (caja / banco) para toda la app.
class FinancialAccountsController extends GetxController {
  FinancialAccountsController({required FinancialRepository repository})
    : _repository = repository;

  final FinancialRepository _repository;

  final RxList<FinancialAccountModel> accounts = <FinancialAccountModel>[].obs;

  /// Suma de [currentBalance] de todas las cuentas activas en lista (COP).
  int get totalBalanceAcrossAccounts =>
      accounts.fold<int>(0, (sum, a) => sum + a.currentBalance);

  StreamSubscription<List<FinancialAccountModel>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _subscription = _repository.watchActiveAccounts().listen((list) {
      accounts.assignAll(list);
    });
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }

  /// Cuentas activas que coinciden con el tipo de pago elegido.
  List<FinancialAccountModel> accountsOfType(AccountType type) {
    return accounts
        .where((a) => a.isActive && a.accountType == type)
        .toList();
  }

  /// Registra una nueva cuenta en Firestore.
  Future<void> createAccount({
    required String name,
    required AccountType accountType,
    int initialBalance = 0,
  }) async {
    LoggerService.info(
      'FinancialAccountsController',
      'Creando cuenta: $name (${accountType.value})',
    );
    await _repository.createAccount(
      name: name.trim(),
      accountType: accountType,
      initialBalance: initialBalance,
    );
    LoggerService.success(
      'FinancialAccountsController',
      'Cuenta creada: $name',
    );
  }

  /// Elimina (desactiva) una cuenta y transfiere saldo a otra si aplica.
  Future<void> deactivateAccount({
    required String fromAccountId,
    String? transferToAccountId,
  }) async {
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
  }
}
