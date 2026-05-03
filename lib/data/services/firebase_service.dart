import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Nombres de colecciones Firestore usados por la app (convención snake_case en docs).
const _debugCollectionPrefix = 'pruebas_';

String _collectionName(String baseName) {
  return kDebugMode ? '$_debugCollectionPrefix$baseName' : baseName;
}

final collectionNameProduct = _collectionName('products');
final collectionNameSales = _collectionName('sales');
final collectionNameSalesDetail = _collectionName('details');
final collectionNamePaymentSplits = _collectionName('payment_splits');
final collectionNamePurchases = _collectionName('purchases');
final collectionNameFinancialAccounts = _collectionName('financial_accounts');
final collectionNameBalanceTransfers = _collectionName('balance_transfers');

/// Ingresos de saldo externos a una cuenta (`financial_accounts`), con nota obligatoria.
final collectionNameAccountBalanceCredits = _collectionName('account_balance_credits');

/// Deudores (fiadores) por usuario.
final collectionNameDebtors = _collectionName('debtors');

/// Deudas abiertas o cerradas; líneas y abonos en subcolecciones.
final collectionNameDebts = _collectionName('debts');

/// Líneas de producto fiado bajo un documento de [collectionNameDebts].
final collectionNameDebtLines = _collectionName('lines');

/// Abonos parciales bajo un documento de [collectionNameDebts].
final collectionNameDebtPayments = _collectionName('payments');

/// Proveedores del usuario para gestión de saldos por pagar.
final collectionNameSuppliers = _collectionName('suppliers');

/// Historial de movimientos de saldo bajo un documento de [collectionNameSuppliers].
final collectionNameSupplierBalanceMovements = _collectionName(
  'balance_movements',
);

/// Infraestructura base: instancia de Firestore y ejecución de transacciones.
///
/// Centraliza el acceso a [FirebaseFirestore] y el envoltorio de
/// [FirebaseFirestore.runTransaction] con mapeo de errores a [AppFailure].
class FirebaseService {
  final FirebaseFirestore _firestore;

  /// Instancia de Firestore subyacente (lecturas, batches o referencias).
  ///
  /// Uso típico en [FirestoreService] de dominio: colecciones, `doc()`, consultas.
  /// Preferir no exponerla desde controladores; mantener acceso en la capa de servicios.
  FirebaseFirestore get firestore => _firestore;

  /// Construye el servicio con una instancia inyectada (tests) o [FirebaseFirestore.instance].
  ///
  /// Parámetros:
  /// [firestore] - Si es null, se usa la instancia por defecto del SDK.
  FirebaseService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Ejecuta [transactionHandler] como una transacción atómica de Firestore.
  ///
  /// Firestore garantiza que todas las lecturas/escrituras del callback se aplican
  /// juntas o ninguna; ante contención puede reintentar el callback automáticamente
  /// (por eso no debe tener efectos secundarios fuera de la transacción).
  ///
  /// Parámetros:
  /// [transactionHandler] - Función async que recibe [Transaction]; debe leer todos los
  /// documentos a modificar antes de escribir, según reglas de transacciones de Firestore.
  ///
  /// Retorna: El valor de tipo [T] devuelto por el callback (p. ej. `void` implícito).
  ///
  /// Lanza [AppFailure] (vía [FailureMapper]) si:
  /// - El callback lanza [ValidationFailure], [StockFailure], etc. (se reexpone como [AppFailure]).
  /// - Error de red, permisos o reglas de Firestore.
  ///
  /// Ejemplo:
  /// ```dart
  /// await firebaseService.runTransaction((tx) async {
  ///   final snap = await tx.get(ref);
  ///   tx.update(ref, {'field': FieldValue.increment(1)});
  /// });
  /// ```
  Future<T> runTransaction<T>(
    Future<T> Function(Transaction transaction) transactionHandler,
  ) async {
    try {
      return await _firestore.runTransaction<T>(transactionHandler);
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
