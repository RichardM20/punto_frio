import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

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
        .watchSuppliers(_userSessionStorage.businessUserId)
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
      userId: _userSessionStorage.businessUserId,
      name: params.name,
      phone: params.phone,
      email: params.email,
    );
  }

  /// Registra deuda reconocida o pago a proveedor (Firestore atómico).
  Future<void> registerSupplierMovement(RegisterSupplierMovementParams params) {
    return _service.registerSupplierMovement(
      userId: _userSessionStorage.businessUserId,
      params: params,
    );
  }

  /// Obtiene proveedor por id tipado o null si no existe.
  Future<SupplierModel?> getSupplier(String supplierId) async {
    final raw = await _service.getSupplier(supplierId);
    if (raw == null) return null;
    return SupplierModel.fromMap(raw, raw['id'] as String? ?? supplierId);
  }

  /// Gastos del usuario en el rango `[startInclusive, endExclusive)` por `expense_date`.
  Future<List<OperationalExpenseModel>> getOperationalExpenses({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final maps = await _service.getOperationalExpenses(
      userId: _userSessionStorage.businessUserId,
      startInclusive: startInclusive,
      endExclusive: endExclusive,
    );
    return maps
        .map(
          (m) => OperationalExpenseModel.fromMap(
            m,
            m['id'] as String? ?? '',
          ),
        )
        .toList();
  }

  /// Registra gasto y descuenta cuenta en una transacción.
  Future<String> registerOperationalExpense(
    RegisterOperationalExpenseParams params,
  ) {
    return _service.registerOperationalExpense(
      userId: _userSessionStorage.businessUserId,
      params: params,
    );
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
