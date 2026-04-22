import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/data/services/debt_firestore_service.dart';

/// Casos de uso de deudores y deudas para la UI.
class DebtRepository {
  /// Construye el repositorio con el servicio y el [userId] de la sesión.
  DebtRepository({
    required DebtFirestoreService debtFirestoreService,
    required String userId,
  }) : _service = debtFirestoreService,
       _userId = userId;

  final DebtFirestoreService _service;
  final String _userId;

  /// Deudores del usuario actual (stream en vivo).
  Stream<List<DebtorModel>> watchDebtors() {
    return _service.watchDebtors(_userId).map(
          (list) => list
              .map(
                (m) => DebtorModel.fromMap(
                  m,
                  m['id'] as String? ?? '',
                ),
              )
              .toList(),
        );
  }

  /// Deudas del usuario (stream en vivo).
  Stream<List<DebtModel>> watchDebts() {
    return _service.watchDebts(_userId).map(
          (list) => list
              .map(
                (m) => DebtModel.fromMap(
                  m,
                  m['id'] as String? ?? '',
                ),
              )
              .toList(),
        );
  }

  /// Crea un deudor para el [userId] de sesión y devuelve su id.
  Future<String> createDebtor({required String name, String phone = ''}) {
    return _service.createDebtor(userId: _userId, name: name, phone: phone);
  }

  /// Crea una deuda con descuento de inventario.
  Future<String> createDebt(CreateDebtParams params) {
    return _service.createDebt(params);
  }

  /// Registra un abono (y cierra con venta ledger si liquida).
  Future<void> registerDebtPayment(RegisterDebtPaymentParams params) {
    return _service.registerDebtPayment(params);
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
}
