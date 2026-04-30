import 'package:punto_frio_donde_angel/core/services/user_session_storage_service.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/data/services/operational_expense_firestore_service.dart';

/// Casos de uso de proveedores y saldos operativos.
class OperationalExpenseRepository {
  /// Construye el repositorio con servicio y sesión actual.
  OperationalExpenseRepository({
    required OperationalExpenseFirestoreService service,
    required UserSessionStorageService userSessionStorage,
  }) : _service = service,
       _userSessionStorage = userSessionStorage;

  final OperationalExpenseFirestoreService _service;
  final UserSessionStorageService _userSessionStorage;

  /// Stream de proveedores tipados del usuario autenticado.
  Stream<List<SupplierModel>> watchSuppliers() {
    return _service
        .watchSuppliers(_userSessionStorage.userId)
        .map(
          (list) => list
              .map(
                (item) =>
                    SupplierModel.fromMap(item, item['id'] as String? ?? ''),
              )
              .toList(),
        );
  }

  /// Crea proveedor con saldo inicial opcional.
  Future<String> createSupplier(CreateSupplierParams params) {
    return _service.createSupplier(
      userId: _userSessionStorage.userId,
      name: params.name,
      phone: params.phone,
      initialBalanceCop: params.initialBalanceCop,
      initialNote: params.initialNote,
    );
  }

  /// Registra deuda nueva o abono para un proveedor.
  Future<void> registerSupplierMovement(RegisterSupplierMovementParams params) {
    return _service.registerSupplierMovement(
      userId: _userSessionStorage.userId,
      params: params,
    );
  }

  /// Obtiene proveedor por id tipado o null si no existe.
  Future<SupplierModel?> getSupplier(String supplierId) async {
    final raw = await _service.getSupplier(supplierId);
    if (raw == null) return null;
    return SupplierModel.fromMap(raw, raw['id'] as String? ?? supplierId);
  }

  /// Lee historial por tipo y rango de fecha en detalle del proveedor.
  Future<List<SupplierBalanceMovementModel>> getSupplierMovements({
    required String supplierId,
    required SupplierMovementType movementType,
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final raw = await _service.getSupplierMovements(
      supplierId: supplierId,
      movementType: movementType,
      startInclusive: startInclusive,
      endExclusive: endExclusive,
    );
    return raw
        .map(
          (item) => SupplierBalanceMovementModel.fromMap(
            item,
            item['id'] as String? ?? '',
          ),
        )
        .toList();
  }
}
