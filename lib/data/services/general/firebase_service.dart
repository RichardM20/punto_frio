import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/firebase_options.dart';

/// Nombres de colecciones Firestore usados por la app (convención snake_case en docs).
const _debugCollectionPrefix = 'pruebas_';

/// `flutter run --dart-define=APP_FLAVOR=prod|developer` (p. ej. VS Code `launch.json`).
/// Si queda vacío, el prefijo `pruebas_` depende solo del sufijo `.dev` en [nativePackageName].
const String _appFlavorFromDefine = String.fromEnvironment(
  'APP_FLAVOR',
  defaultValue: '',
);

String _nativePackageNameForCollections = '';

/// Configura el prefijo `pruebas_` en nombres de colección según flavor / paquete nativo.
///
/// Llamar una vez en [main] tras [PackageInfo.fromPlatform] con [nativePackageName] =
/// [PackageInfo.packageName]. En **web**, `--flavor` no cambia el bundle; conviene fijar
/// también `--dart-define=APP_FLAVOR=developer|prod` en los lanzamientos (ver `launch.json`).
void configureFirestoreCollectionNamesForApp({
  required String nativePackageName,
}) {
  _nativePackageNameForCollections = nativePackageName.trim();
}

bool get _usePruebasCollectionPrefix {
  switch (_appFlavorFromDefine) {
    case 'developer':
      return true;
    case 'prod':
      return false;
    default:
      return DefaultFirebaseOptions.isDeveloperNativeId(
        _nativePackageNameForCollections,
      );
  }
}

String _collectionName(String baseName) {
  return _usePruebasCollectionPrefix
      ? '$_debugCollectionPrefix$baseName'
      : baseName;
}

String get collectionNameProduct => _collectionName('products');
String get collectionNameSales => _collectionName('sales');
String get collectionNameSalesDetail => _collectionName('details');
String get collectionNamePaymentSplits => _collectionName('payment_splits');
String get collectionNamePurchases => _collectionName('purchases');
String get collectionNameFinancialAccounts =>
    _collectionName('financial_accounts');
String get collectionNameBalanceTransfers =>
    _collectionName('balance_transfers');

/// Ingresos de saldo externos a una cuenta (`financial_accounts`), con nota obligatoria.
String get collectionNameAccountBalanceCredits =>
    _collectionName('account_balance_credits');

/// Deudores (fiadores) por usuario.
String get collectionNameDebtors => _collectionName('debtors');

/// Deudas abiertas o cerradas; líneas y abonos en subcolecciones.
String get collectionNameDebts => _collectionName('debts');

/// Líneas de producto fiado bajo un documento de [collectionNameDebts].
String get collectionNameDebtLines => _collectionName('lines');

/// Abonos parciales bajo un documento de [collectionNameDebts].
String get collectionNameDebtPayments => _collectionName('payments');

/// Deudores de cobra diarios (préstamos con interés).
String get collectionNameLoanBorrowers => _collectionName('loan_borrowers');

/// Préstamos de cobra diarios; cuotas y abonos en subcolecciones.
String get collectionNameDailyLoans => _collectionName('daily_loans');

/// Cuotas planificadas bajo [collectionNameDailyLoans].
String get collectionNameDailyLoanInstallments =>
    _collectionName('installments');

/// Abonos bajo [collectionNameDailyLoans].
String get collectionNameDailyLoanPayments => _collectionName('payments');

/// Proveedores del usuario para gestión de saldos por pagar.
String get collectionNameSuppliers => _collectionName('suppliers');

/// Historial de movimientos de saldo bajo un documento de [collectionNameSuppliers].
String get collectionNameSupplierBalanceMovements =>
    _collectionName('balance_movements');

/// Gastos operativos (egreso en cuenta; no compra de mercancía).
String get collectionNameOperationalExpenses =>
    _collectionName('operational_expenses');

/// Retiros de ganancia del dueño (Recaudar) por `calendar_month_key`.
String get collectionNameOwnerProfitWithdrawals =>
    _collectionName('owner_profit_withdrawals');

/// Decisiones de reinversión de ganancia del dueño (sin débito en cuenta).
String get collectionNameOwnerProfitReinvestDecisions =>
    _collectionName('owner_profit_reinvest_decisions');

/// Turnos de caja (apertura, arqueo y cierre del día).
String get collectionNameCashShifts => _collectionName('cash_shifts');

/// Perfiles de usuario (`role`, nombre, email) para RBAC.
String get collectionNameUsers => _collectionName('users');

/// Atajos agregados de venta (top semanal y recientes diarios) por usuario.
String get collectionNameSalesShortcuts => _collectionName('sales_shortcuts');

/// Periodos de arqueo de inventario (`inventory_periods`).
String get collectionNameInventoryPeriods =>
    _collectionName('inventory_periods');

/// Líneas por producto bajo [collectionNameInventoryPeriods].
String get collectionNameInventoryPeriodLines => _collectionName('lines');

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
