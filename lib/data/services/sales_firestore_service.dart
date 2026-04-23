import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';
import 'package:punto_frio_donde_angel/core/services/stock_movement_service.dart';

import '../models/models.dart';
import 'financial_account_transaction_helpers.dart';
import 'firebase_service.dart';
import 'sale_firestore_transaction_writes.dart';

/// Persistencia y consultas de ventas en Firestore.
///
/// Responsable de escribir documentos en [collectionNameSales], detalles en la
/// subcolección [collectionNameSalesDetail], actualizar [collectionNameProduct]
/// (`stockUnits`) y acreditar cobros en [collectionNameFinancialAccounts], de
/// forma **atómica** mediante transacción.
///
/// Pago **simple o mixto** (hasta **2** cuentas): cada tramo en [SaveSaleParams.paymentSplits]
/// se guarda en la subcolección [collectionNamePaymentSplits] y genera un `increment` distinto
/// en la cuenta correspondiente (la suma de tramos puede diferir del total si aplica descuento tras el alta de pagos). Con dos tramos,
/// obligatorio efectivo + banco y `financial_account_id` distintos ([PaymentSplit.validateForSale]).
class SalesFirestoreService {
  final FirebaseService _firebaseService;
  final StockMovementService _stockMovementService;

  /// Inyecta dependencias de infraestructura y reglas de stock.
  ///
  /// Parámetros:
  /// [firebaseService] - Acceso a Firestore y [FirebaseService.runTransaction].
  /// [stockMovementService] - Validación de ítems, agregación de unidades y chequeo de stock.
  SalesFirestoreService({
    required FirebaseService firebaseService,
    required StockMovementService stockMovementService,
  }) : _firebaseService = firebaseService,
       _stockMovementService = stockMovementService;

  /// Registra una venta, descuenta inventario y acredita el cobro en una o dos cuentas.
  ///
  /// Flujo transaccional (una sola [Transaction]):
  /// 1. Valida [SaveSaleParams.items] con [StockMovementService.validateItems] y agrega unidades por producto.
  /// 2. Valida [SaveSaleParams.paymentSplits] (1–2 tramos, mixto = cash+bank; sin exigir suma = total).
  /// 3. Por cada tramo: **lee** la cuenta (existe, `is_active`, `account_type` coherente con el método),
  ///    luego **actualiza** `current_balance` con [FieldValue.increment] del monto del tramo.
  /// 4. **Lee** productos y comprueba stock con [StockMovementService.ensureEnoughStock].
  /// 5. **Escribe** documento de venta (campos legacy del primer tramo; tramos completos en la
  ///    subcolección [collectionNamePaymentSplits]), detalle por línea y `stockUnits` negativos.
  ///
  /// Lanza [ValidationFailure] si: tramos inválidos; cuenta ausente/inactiva; tipo de cuenta no coincide
  /// con el método del tramo; producto no encontrado.
  ///
  /// Lanza [StockFailure] si no hay stock suficiente.
  Future<void> saveSale(SaveSaleParams params) async {
    try {
      final items = params.items;
      _stockMovementService.validateItems(items);
      final unitsByProduct = _stockMovementService.aggregateUnitsByProduct(
        items,
      );

      PaymentSplit.validateForSale(splits: params.paymentSplits);

      await _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;

        final accountRefs = <DocumentReference<Map<String, dynamic>>>[];
        for (final split in params.paymentSplits) {
          final accountRef =
              await FinancialAccountTransactionHelpers.assertAccountReadableForSaleCredit(
                transaction: transaction,
                fs: fs,
                split: split,
                userId: params.userId,
              );
          accountRefs.add(accountRef);
        }

        final currentStockByProduct = <String, int>{};
        for (final productId in unitsByProduct.keys) {
          final productRef = fs
              .collection(collectionNameProduct)
              .doc(productId);
          final productSnap = await transaction.get(productRef);
          if (!productSnap.exists) {
            throw ValidationFailure('Producto no encontrado: $productId');
          }
          final pdata = productSnap.data()!;
          final owner = (pdata['user_id'] as String? ?? '').trim();
          if (owner.isNotEmpty && owner != params.userId) {
            throw ValidationFailure(
              'Producto no autorizado para este usuario: $productId ${pdata['name']}',
            );
          }
          currentStockByProduct[productId] =
              (pdata['stockUnits'] as num?)?.toInt() ?? 0;
        }
        _stockMovementService.ensureEnoughStock(
          currentStockByProduct: currentStockByProduct,
          requiredUnitsByProduct: unitsByProduct,
        );

        final saleRef = fs.collection(collectionNameSales).doc();
        SaleFirestoreTransactionWrites.writeSaleDocumentsInTransaction(
          transaction: transaction,
          fs: fs,
          saleRef: saleRef,
          params: params,
          deductStockFromProducts: true,
        );

        for (var i = 0; i < params.paymentSplits.length; i++) {
          FinancialAccountTransactionHelpers.incrementAccountBalance(
            transaction,
            accountRefs[i],
            params.paymentSplits[i].amountCop,
          );
        }
      });
    } on AppFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Registra documento de venta, detalle y `payment_splits` **sin** descontar inventario ni
  /// acreditar cuentas financieras.
  ///
  /// Caso de uso: liquidación de deuda fiada cuando el stock ya salió al crear la deuda y
  /// el dinero ya entró por abonos (módulo deudas; ver `PROJECT_CONTEXT.md`).
  ///
  /// Valida [SaveSaleParams.items] y [SaveSaleParams.paymentSplits] igual que [saveSale],
  /// pero omite lecturas de producto y cuentas y no muta `stockUnits` ni `current_balance`.
  Future<void> recordSaleLedgerOnly(SaveSaleParams params) async {
    try {
      final items = params.items;
      _stockMovementService.validateItems(items);
      PaymentSplit.validateForSale(splits: params.paymentSplits);

      await _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;
        final saleRef = fs.collection(collectionNameSales).doc();
        SaleFirestoreTransactionWrites.writeSaleDocumentsInTransaction(
          transaction: transaction,
          fs: fs,
          saleRef: saleRef,
          params: params,
          deductStockFromProducts: false,
        );
      });
    } on AppFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Ventas ordenadas por `date` descendente; mismo criterio que [PurchaseFirestoreService.getPurchases].
  ///
  /// Parámetros:
  /// [onDate] - Si es **null**, devuelve **todas** las ventas. Si está definido, filtra al **día
  /// calendario** local (desde 00:00 hasta antes del día siguiente).
  ///
  /// Retorna: Lista de mapas con campos del documento más `'id'`. Los timestamps `date` llegan
  /// como [Timestamp] de Firestore.
  ///
  /// Lanza [AppFailure] mapeado si falla la consulta.
  ///
  /// Nota: El filtro por día puede requerir índice compuesto `date` + `orderBy` en consola Firebase.
  Future<List<Map<String, dynamic>>> getSales({
    DateTime? onDate,
    required String userId,
  }) async {
    try {
      final col = _firebaseService.firestore.collection(collectionNameSales);
      final base = col.where('user_id', isEqualTo: userId);
      late final QuerySnapshot<Map<String, dynamic>> snapshot;

      if (onDate == null) {
        snapshot = await base.orderBy('date', descending: true).get();
      } else {
        final start = DateTime(onDate.year, onDate.month, onDate.day);
        final end = start.add(const Duration(days: 1));
        snapshot = await base
            .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
            .where('date', isLessThan: Timestamp.fromDate(end))
            .orderBy('date', descending: true)
            .get();
      }

      return snapshot.docs.map((doc) {
        return <String, dynamic>{...doc.data(), 'id': doc.id};
      }).toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Lee todos los documentos de la subcolección de detalle de una venta.
  ///
  /// Parámetros:
  /// [saleId] - Id del documento padre en [collectionNameSales].
  ///
  /// Retorna: Lista de mapas (campos de cada línea: producto, cantidad, `units_deducted`, etc.).
  ///
  /// Lanza [AppFailure] mapeado si falla la lectura (red, permisos).
  Future<List<Map<String, dynamic>>> getSaleDetails(String saleId) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNameSales)
          .doc(saleId)
          .collection(collectionNameSalesDetail)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Tramos de pago de una venta en la subcolección [collectionNamePaymentSplits].
  ///
  /// Ordenados por `sort_order`. Documentos antiguos sin subcolección devuelven lista vacía
  /// (el padre puede seguir trayendo el array `payment_splits` vía [SaleModel.fromFirestore]).
  Future<List<Map<String, dynamic>>> getSalePaymentSplits(String saleId) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNameSales)
          .doc(saleId)
          .collection(collectionNamePaymentSplits)
          .orderBy('sort_order')
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
