import '../models/models.dart';
import '../services/services.dart';

/// Orquesta el catálogo de cuentas: mapea datos crudos del servicio a [FinancialAccountModel].
class FinancialRepository {
  /// Parámetros:
  /// [service] - Servicio Firestore sin modelos de dominio.
  /// [userId] - Usuario de Firebase Auth; filtra y escribe `user_id` en documentos.
  FinancialRepository({
    required FinancialFirestoreService service,
    required this.userId,
  }) : _service = service;

  final FinancialFirestoreService _service;
  final String userId;

  /// Cuentas activas en tiempo real, como entidades de dominio.
  ///
  /// Retorna: [Stream] donde cada evento es la lista completa actual (reemplazo, no delta).
  ///
  /// Mapeo: cada mapa del servicio (incluye `id`) pasa por [FinancialAccountModel.fromMap].
  Stream<List<FinancialAccountModel>> watchActiveAccounts() {
    return _service.watchActiveAccounts(userId).map(
          (maps) => maps.map(FinancialAccountModel.fromMap).toList(),
        );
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
  }) {
    return _service.createAccount(
      userId: userId,
      name: name,
      accountType: accountType,
      initialBalance: initialBalance,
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
      userId: userId,
      fromAccountId: fromAccountId,
      transferToAccountId: transferToAccountId,
    );
  }
}
