import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';
import 'package:punto_frio_donde_angel/core/services/stock_movement_service.dart';

import '../models/models.dart';
import 'firebase_service.dart';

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
          final trimmedId = split.financialAccountId.trim();
          final accountRef = fs
              .collection(collectionNameFinancialAccounts)
              .doc(trimmedId);
          final accountSnap = await transaction.get(accountRef);
          if (!accountSnap.exists) {
            throw const ValidationFailure('La cuenta financiera no existe.');
          }
          final accData = accountSnap.data()!;
          if (accData['is_active'] != true) {
            throw const ValidationFailure(
              'La cuenta financiera no está activa.',
            );
          }
          final accUserId = accData['user_id'] as String?;
          if (accUserId != null &&
              accUserId.isNotEmpty &&
              accUserId != params.userId) {
            throw const ValidationFailure(
              'La cuenta no pertenece a este usuario.',
            );
          }
          final accType = AccountType.fromValue(
            accData['account_type'] as String? ?? 'cash',
          );
          final splitType = AccountType.fromValue(split.paymentMethod);
          if (accType != splitType) {
            throw const ValidationFailure(
              'El tipo de cuenta no coincide con el método de pago del tramo.',
            );
          }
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
          currentStockByProduct[productId] =
              (pdata['stockUnits'] as num?)?.toInt() ?? 0;
        }
        _stockMovementService.ensureEnoughStock(
          currentStockByProduct: currentStockByProduct,
          requiredUnitsByProduct: unitsByProduct,
        );

        final first = params.paymentSplits.first;
        final saleRef = fs.collection(collectionNameSales).doc();
        transaction.set(saleRef, {
          'id': saleRef.id,
          'user_id': params.userId,
          'user_name': params.userName,
          'subtotal_before_discount': params.subtotalBeforeDiscount,
          'discount_amount': params.discountAmount,
          'total': params.total,
          'payment_mode':
              params.paymentSplits.length == 1 ? 'single' : 'split',
          'payment_method': first.paymentMethod,
          'payment_method_label': first.paymentMethodLabel,
          'financial_account_id': first.financialAccountId.trim(),
          'financial_account_name': first.financialAccountName,
          'date': FieldValue.serverTimestamp(),
          'items_count': items.length,
          'description': items
              .map((e) => '${e.quantity}x ${e.product.name}')
              .join(', '),
        });

        for (var i = 0; i < params.paymentSplits.length; i++) {
          final splitRef = saleRef
              .collection(collectionNamePaymentSplits)
              .doc();
          transaction.set(splitRef, {
            ...params.paymentSplits[i].toFirestoreMap(),
            'sort_order': i,
          });
        }

        for (final item in items) {
          final detailRef = saleRef.collection(collectionNameSalesDetail).doc();
          final productRef = fs
              .collection(collectionNameProduct)
              .doc(item.product.id);

          transaction.set(detailRef, {
            'id': detailRef.id,
            'product_id': item.product.id,
            'product_name': item.product.name,
            'quantity': item.quantity,
            'unit_type': item.unitType.value,
            'temperature': item.temperature.value,
            'subtotal': item.subtotal,
            'units_deducted': item.unitsToDeduct,
          });

          transaction.update(productRef, {
            'stockUnits': FieldValue.increment(-item.unitsToDeduct),
          });
        }

        for (var i = 0; i < params.paymentSplits.length; i++) {
          transaction.update(accountRefs[i], {
            'current_balance': FieldValue.increment(
              params.paymentSplits[i].amountCop,
            ),
            'updated_at': FieldValue.serverTimestamp(),
          });
        }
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
  Future<List<Map<String, dynamic>>> getSales({DateTime? onDate}) async {
    try {
      final col = _firebaseService.firestore.collection(collectionNameSales);
      late final QuerySnapshot<Map<String, dynamic>> snapshot;

      if (onDate == null) {
        snapshot = await col.orderBy('date', descending: true).get();
      } else {
        final start = DateTime(onDate.year, onDate.month, onDate.day);
        final end = start.add(const Duration(days: 1));
        snapshot = await col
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
