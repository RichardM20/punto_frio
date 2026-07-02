import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Casos de uso de deudores y deudas para la UI.
class DebtRepository {
  /// Construye el repositorio con el servicio y el [userId] de la sesión.
  DebtRepository({
    required DebtFirestoreService debtFirestoreService,
    required UserSessionStorageService userSessionStorage,
  }) : _service = debtFirestoreService,
       _userSessionStorage = userSessionStorage;

  final DebtFirestoreService _service;
  final UserSessionStorageService _userSessionStorage;

  /// Deudores del usuario actual (stream en vivo).
  Stream<List<DebtorModel>> watchDebtors() {
    return _service
        .watchDebtors(_userSessionStorage.businessUserId)
        .map(
          (list) => list
              .map((m) => DebtorModel.fromMap(m, m['id'] as String? ?? ''))
              .toList(),
        );
  }

  /// Deudas del usuario (stream en vivo).
  Stream<List<DebtModel>> watchDebts() {
    return _service
        .watchDebts(_userSessionStorage.businessUserId)
        .map(
          (list) => list
              .map((m) => DebtModel.fromMap(m, m['id'] as String? ?? ''))
              .toList(),
        );
  }

  /// Crea un deudor para el [userId] de sesión y devuelve su id.
  Future<String> createDebtor({required String name, String phone = ''}) {
    return _service.createDebtor(
      userId: _userSessionStorage.businessUserId,
      name: name,
      phone: phone,
    );
  }

  /// Actualiza datos del deudor y sincroniza el nombre en sus fiados.
  Future<void> updateDebtor(UpdateDebtorParams params) {
    return _service.updateDebtor(
      userId: _userSessionStorage.businessUserId,
      params: params,
    );
  }

  /// Crea una deuda con descuento de inventario.
  Future<String> createDebt(CreateDebtParams params) {
    return _service.createDebt(
      params,
      userId: _userSessionStorage.businessUserId,
      userName: _userSessionStorage.userName,
    );
  }

  /// Suma líneas a una deuda abierta del usuario (stock y totales en la misma escritura backend).
  Future<void> appendLinesToOpenDebt({
    required String debtId,
    required List<CreateDebtLineInput> lines,
  }) {
    return _service.appendLinesToOpenDebt(
      userId: _userSessionStorage.businessUserId,
      debtId: debtId,
      lines: lines,
    );
  }

  /// Registra un abono (y cierra con venta ledger si liquida).
  Future<void> registerDebtPayment(RegisterDebtPaymentParams params) {
    return _service.registerDebtPayment(
      userId: _userSessionStorage.businessUserId,
      params: params,
    );
  }

  /// Liquida por completo cada fiado abierto de [openDebts] en [account].
  ///
  /// Usa la lista visible en pantalla (sin lectura previa adicional). Ejecuta una
  /// transacción Firestore independiente por fiado vía [registerDebtPayment].
  /// Si falla a mitad, los fiados ya liquidados permanecen cerrados.
  Future<int> registerDebtorFullPayment({
    required List<DebtModel> openDebts,
    required FinancialAccountModel account,
    String? shiftId,
  }) async {
    final sorted = List<DebtModel>.from(openDebts)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    var settled = 0;
    for (final debt in sorted) {
      if (debt.status != DebtStatus.open || debt.remainingAmountCop <= 0) {
        continue;
      }
      final split = PaymentSplit.fromAccount(
        account: account,
        amountCop: debt.remainingAmountCop,
      );
      await registerDebtPayment(
        RegisterDebtPaymentParams(
          debtId: debt.id,
          amountCop: debt.remainingAmountCop,
          split: split,
          shiftId: shiftId,
        ),
      );
      settled++;
    }
    return settled;
  }

  /// Cabecera de deuda o null.
  Future<DebtModel?> getDebt(String debtId) async {
    final raw = await _service.getDebtMap(debtId);
    if (raw == null) return null;
    return DebtModel.fromMap(raw, raw['id'] as String? ?? debtId);
  }

  /// Líneas tipadas.
  Future<List<DebtLineModel>> getDebtLines(String debtId) async {
    final raw = await _service.getDebtLines(debtId);
    return raw.map(DebtLineModel.fromMap).toList();
  }

  /// Abonos tipados (más reciente primero).
  Future<List<DebtPaymentModel>> getDebtPayments(String debtId) async {
    final raw = await _service.getDebtPayments(debtId);
    return raw.map(DebtPaymentModel.fromMap).toList();
  }

  /// Deudor del tenant actual o null.
  Future<DebtorModel?> getDebtorById(String debtorId) async {
    final raw = await _service.getDebtorMap(
      userId: _userSessionStorage.businessUserId,
      debtorId: debtorId,
    );
    if (raw == null) return null;
    return DebtorModel.fromMap(raw, raw['id'] as String? ?? debtorId);
  }

  /// Estado de cuenta PDF: fiados abiertos del [debtorId] con líneas y abonos.
  Future<DebtorStatementData> buildOpenDebtorStatement(String debtorId) async {
    final userId = _userSessionStorage.businessUserId;
    final debtor = await getDebtorById(debtorId);
    final debtMaps = await _service.getOpenDebtMapsForDebtor(
      userId: userId,
      debtorId: debtorId,
    );
    final sections = <DebtStatementSection>[];
    for (final map in debtMaps) {
      final debtId = map['id'] as String? ?? '';
      if (debtId.isEmpty) continue;
      final debt = DebtModel.fromMap(map, debtId);
      final lines = await getDebtLines(debtId);
      final payments = await getDebtPayments(debtId);
      sections.add(
        DebtStatementSection(debt: debt, lines: lines, payments: payments),
      );
    }
    return DebtorStatementData(
      debtor: debtor,
      sections: sections,
      generatedAt: DateTime.now(),
      businessDisplayName: _userSessionStorage.userName.trim(),
    );
  }
}
