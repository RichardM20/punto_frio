import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Orquesta el catálogo de cuentas: mapea datos crudos del servicio a [FinancialAccountModel].
class FinancialRepository {
  /// Parámetros:
  /// [service] - Servicio Firestore sin modelos de dominio.
  /// [userId] - Usuario de Firebase Auth; filtra y escribe `user_id` en documentos.
  FinancialRepository({
    required FinancialFirestoreService service,
    required UserSessionStorageService userSessionStorage,
  }) : _service = service,
       _userSessionStorage = userSessionStorage;

  final FinancialFirestoreService _service;
  final UserSessionStorageService _userSessionStorage;

  /// Cuentas activas en tiempo real, como entidades de dominio.
  ///
  /// Retorna: [Stream] donde cada evento es la lista completa actual (reemplazo, no delta).
  ///
  /// Mapeo: cada mapa del servicio (incluye `id`) pasa por [FinancialAccountModel.fromMap].
  Stream<List<FinancialAccountModel>> watchActiveAccounts() {
    return _service
        .watchActiveAccounts(_userSessionStorage.businessUserId)
        .map((maps) => maps.map(FinancialAccountModel.fromMap).toList());
  }

  /// Delega la creación de cuenta en Firestore.
  ///
  /// Parámetros:
  /// [name] - Nombre de la cuenta.
  /// [accountType] - Tipo efectivo vs banco.
  /// [initialBalance] - COP iniciales.
  ///
  /// Retorna: [Future] al persistir.
  ///
  /// Lanza: Repropaga fallos del servicio ([AppFailure]).
  Future<void> createAccount({
    required String name,
    required AccountType accountType,
    int initialBalance = 0,
    bool isCajaMayor = false,
  }) {
    return _service.createAccount(
      userId: _userSessionStorage.businessUserId,
      name: name,
      accountType: accountType,
      initialBalance: initialBalance,
      isCajaMayor: isCajaMayor,
    );
  }

  /// Actualiza metadatos de una cuenta activa (nombre y caja mayor).
  Future<void> updateAccount({
    required String accountId,
    required String name,
    required bool isCajaMayor,
  }) {
    return _service.updateAccount(
      userId: _userSessionStorage.businessUserId,
      accountId: accountId,
      name: name,
      isCajaMayor: isCajaMayor,
    );
  }

  /// Baja lógica de cuenta con transferencia opcional de saldo.
  ///
  /// Parámetros:
  /// [fromAccountId] - Cuenta a desactivar.
  /// [transferToAccountId] - Requerida si la cuenta origen tiene saldo positivo.
  ///
  /// Retorna: [Future] al completar la transacción en el servicio.
  ///
  /// Lanza: [ValidationFailure] y demás [AppFailure] según reglas en [FinancialFirestoreService.deactivateAccount].
  Future<void> deactivateAccount({
    required String fromAccountId,
    String? transferToAccountId,
  }) {
    return _service.deactivateAccount(
      userId: _userSessionStorage.businessUserId,
      fromAccountId: fromAccountId,
      transferToAccountId: transferToAccountId,
    );
  }

  /// Transfiere saldo entre dos cuentas activas del usuario autenticado ([userId]).
  ///
  /// Parámetros:
  /// [fromAccountId] / [toAccountId] - Documentos en `financial_accounts`.
  /// [amountCop] - COP a mover; validado contra saldo en [FinancialFirestoreService.transferBalance].
  /// [performedByName] - Nombre de quien declara el movimiento (obligatorio, ver servicio).
  /// [note] - Memo opcional persistido en `balance_transfers`.
  ///
  /// Retorna: [Future] al completar la transacción (saldos + registro).
  ///
  /// Lanza: [ValidationFailure] y demás [AppFailure] según [FinancialFirestoreService.transferBalance].
  Future<void> transferBalance({
    required String fromAccountId,
    required String toAccountId,
    required int amountCop,
    required String performedByName,
    String? note,
    String? shiftId,
  }) {
    return _service.transferBalance(
      TransferBalanceParams(
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        amountCop: amountCop,
        userId: _userSessionStorage.businessUserId,
        performedByName: performedByName,
        note: note,
        shiftId: shiftId,
      ),
    );
  }

  /// Historial de transferencias de saldo del usuario autenticado.
  ///
  /// Retorna una lista ordenada por `created_at` descendente.
  Future<List<BalanceTransferRecord>> getBalanceTransfers({
    int limit = 100,
  }) async {
    final maps = await _service.getBalanceTransfers(
      userId: _userSessionStorage.businessUserId,
      limit: limit,
    );
    return maps.map(BalanceTransferRecord.fromMap).toList();
  }

  /// Ingresa saldo en una cuenta activa con nota obligatoria; registra en `account_balance_credits`.
  ///
  /// Lanza según [FinancialFirestoreService.creditAccountBalance].
  Future<void> creditAccountBalance({
    required String accountId,
    required int amountCop,
    required String performedByName,
    required String note,
    String? shiftId,
  }) {
    return _service.creditAccountBalance(
      CreditAccountBalanceParams(
        accountId: accountId,
        amountCop: amountCop,
        userId: _userSessionStorage.businessUserId,
        performedByName: performedByName,
        note: note,
        shiftId: shiftId,
      ),
    );
  }

  /// Historial de ingresos de saldo (`account_balance_credits`).
  Future<List<AccountBalanceCreditRecord>> getAccountBalanceCredits({
    int limit = 100,
  }) async {
    final maps = await _service.getAccountBalanceCredits(
      userId: _userSessionStorage.businessUserId,
      limit: limit,
    );
    return maps.map(AccountBalanceCreditRecord.fromMap).toList();
  }

  /// Estado de disposición mensual del dueño para [calendarMonthKey] (`YYYY-MM`).
  Future<OwnerProfitDispositionStatus> getOwnerProfitDispositionStatus({
    required String calendarMonthKey,
  }) {
    return _service.getOwnerProfitDispositionStatus(
      userId: _userSessionStorage.businessUserId,
      calendarMonthKey: calendarMonthKey,
    );
  }

  /// Recaudar ganancia del dueño (débito + doc en `owner_profit_withdrawals`).
  Future<void> recordOwnerProfitWithdrawal({
    required String calendarMonthKey,
    required String accountId,
    required int amountCop,
    required String performedByName,
    required int suggestedAmountCop,
    String? note,
    String? shiftId,
  }) {
    return _service.recordOwnerProfitWithdrawal(
      RecordOwnerProfitWithdrawalParams(
        userId: _userSessionStorage.businessUserId,
        calendarMonthKey: calendarMonthKey,
        accountId: accountId,
        amountCop: amountCop,
        performedByName: performedByName,
        suggestedAmountCop: suggestedAmountCop,
        note: note,
        shiftId: shiftId,
      ),
    );
  }

  /// Decisión de reinversión sin débito (`owner_profit_reinvest_decisions`).
  Future<void> recordOwnerProfitReinvestDecision({
    required String calendarMonthKey,
    required String performedByName,
    required int suggestedAmountCop,
    String? note,
  }) {
    return _service.recordOwnerProfitReinvestDecision(
      RecordOwnerProfitReinvestParams(
        userId: _userSessionStorage.businessUserId,
        calendarMonthKey: calendarMonthKey,
        performedByName: performedByName,
        suggestedAmountCop: suggestedAmountCop,
        note: note,
      ),
    );
  }

  Future<List<OwnerProfitWithdrawalRecord>> getOwnerProfitWithdrawals({
    int limit = 100,
  }) async {
    final maps = await _service.getOwnerProfitWithdrawals(
      userId: _userSessionStorage.businessUserId,
      limit: limit,
    );
    return maps.map(OwnerProfitWithdrawalRecord.fromMap).toList();
  }

  Future<List<OwnerProfitReinvestDecisionRecord>>
  getOwnerProfitReinvestDecisions({int limit = 100}) async {
    final maps = await _service.getOwnerProfitReinvestDecisions(
      userId: _userSessionStorage.businessUserId,
      limit: limit,
    );
    return maps.map(OwnerProfitReinvestDecisionRecord.fromMap).toList();
  }
}
