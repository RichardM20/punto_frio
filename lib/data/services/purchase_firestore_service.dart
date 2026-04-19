import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';
import 'package:punto_frio_donde_angel/core/services/stock_movement_service.dart';

import '../mappers/product_firestore_mapper.dart';
import '../models/models.dart';
import 'firebase_service.dart';

/// Registro de compras/surtido: stock, documento de compra y egreso de una o dos cuentas.
///
/// Escribe en [collectionNamePurchases], detalles bajo la misma subcolección de detalle
/// que ventas ([collectionNameSalesDetail]), incrementa `stockUnits` en [collectionNameProduct]
/// y descuenta costos en [collectionNameFinancialAccounts] en una **transacción**.
///
/// Con [RegisterPurchaseParams.paymentSplits] de longitud 2, el saldo se valida **por cuenta**
/// respecto al monto de cada tramo antes de debitar; no puede repetirse la misma cuenta en dos tramos.
class PurchaseFirestoreService {
  final FirebaseService _firebaseService;
  final StockMovementService _stockMovementService;

  /// Inyecta Firestore y reglas de movimiento de stock.
  ///
  /// Parámetros:
  /// [firebaseService] - Firestore y ejecución transaccional.
  /// [stockMovementService] - Validación previa de ítems del carrito.
  PurchaseFirestoreService({
    required FirebaseService firebaseService,
    required StockMovementService stockMovementService,
  }) : _firebaseService = firebaseService,
       _stockMovementService = stockMovementService;

  /// Registra la compra, suma stock y debita el costo desde una o dos cuentas.
  ///
  /// **Costo total:** suma de `(item.cost ?? 0)` por línea; debe coincidir con la suma de
  /// [RegisterPurchaseParams.paymentSplits] (`[PaymentSplit.validateForPurchase]`).
  ///
  /// **Promedio ponderado de costo (por producto):** antes de escribir, se lee cada producto
  /// único del carrito. Por `productId` se agregan unidades y COP de línea
  /// ([StockMovementService.aggregatePurchaseLineTotalsByProduct]). Si el nuevo
  /// `costPerBoxCOP` derivado de [maybeWeightedPricingAfterPurchase] difiere del guardado
  /// (**disparador B**), en el mismo `update` se persiste `costPerBoxCOP`. El mapa `prices`
  /// solo se escribe si [RegisterPurchaseParams.applyWeightedRetailPrices] y el umbral
  /// [RegisterPurchaseParams.weightedMinCostPerBoxDeltaCopForRetailPrices] lo permiten
  /// (véase [kWeightedAverageMinCostPerBoxDeltaCopForRetailPrices]).
  ///
  /// Flujo transaccional:
  /// 1. [StockMovementService.validateItems] sobre [RegisterPurchaseParams.items].
  /// 2. Calcula [totalCost] y valida tramos (1–2, efectivo+banco si hay 2, ids únicos, suma exacta).
  /// 3. Por cada tramo: **lee** cuenta activa, comprueba `current_balance >= amountCop` de ese tramo
  ///    y que `account_type` coincida con el método del tramo.
  /// 4. **Lee** cada documento de producto involucrado (ids del mapa agregado) y lo
  ///    materializa con [ProductFirestoreMapper.fromMap] para [maybeWeightedPricingAfterPurchase].
  /// 5. **Escribe** documento de compra (legacy primer tramo; tramos en subcolección
  ///    [collectionNamePaymentSplits]), detalle por ítem, **un** `update` por producto
  ///    (`stockUnits` + costo/precios si aplica) y `increment(-amountCop)` por cuenta.
  ///
  /// Retorna [RegisterPurchaseResult] con listas de nombres (precios recalculados vs solo costo).
  ///
  /// Lanza [ValidationFailure] si: tramos inválidos; cuenta inexistente/inactiva; saldo insuficiente
  /// en alguna cuenta; tipo de cuenta incoherente con el método del tramo; producto del carrito
  /// sin documento en inventario.
  Future<RegisterPurchaseResult> registerPurchase(
    RegisterPurchaseParams params,
  ) async {
    try {
      final items = params.items;
      _stockMovementService.validateItems(items);

      final totalCost = items.fold<int>(
        0,
        (acc, item) => acc + (item.cost ?? 0),
      );

      PaymentSplit.validateForPurchase(
        splits: params.paymentSplits,
        totalCost: totalCost,
      );

      final totalsByProduct = _stockMovementService
          .aggregatePurchaseLineTotalsByProduct(items);
      final recalculatedPriceProductNames = <String>[];
      final updatedWeightedCostOnlyProductNames = <String>[];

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
          final balance = (accData['current_balance'] as num?)?.toInt() ?? 0;
          if (balance < split.amountCop) {
            throw const ValidationFailure(
              'Saldo insuficiente en una de las cuentas para esta compra.',
            );
          }
          accountRefs.add(accountRef);
        }

        final productRefs = <String, DocumentReference<Map<String, dynamic>>>{};
        final productSnaps = <String, DocumentSnapshot<Map<String, dynamic>>>{};
        for (final productId in totalsByProduct.keys) {
          final productRef = fs
              .collection(collectionNameProduct)
              .doc(productId);
          productRefs[productId] = productRef;
          final productSnap = await transaction.get(productRef);
          if (!productSnap.exists) {
            throw const ValidationFailure(
              'Un producto del carrito no existe en inventario.',
            );
          }
          productSnaps[productId] = productSnap;
        }

        final purchaseRef = fs.collection(collectionNamePurchases).doc();
        transaction.set(purchaseRef, {
          'id': purchaseRef.id,
          'user_id': params.userId,
          'user_name': params.userName,
          'total_cost': totalCost,
          'payment_mode': params.paymentSplits.length == 1 ? 'single' : 'split',
          'date': FieldValue.serverTimestamp(),
          'items_count': items.length,
          'description': items
              .map((e) => '${e.quantity}x ${e.product.name}')
              .join(', '),
        });

        for (var i = 0; i < params.paymentSplits.length; i++) {
          final splitRef = purchaseRef
              .collection(collectionNamePaymentSplits)
              .doc();
          transaction.set(splitRef, {
            ...params.paymentSplits[i].toFirestoreMap(),
            'sort_order': i,
          });
        }

        for (final item in items) {
          final detailRef = purchaseRef
              .collection(collectionNameSalesDetail)
              .doc();

          transaction.set(detailRef, {
            'id': detailRef.id,
            'product_id': item.product.id,
            'product_name': item.product.name,
            'quantity': item.quantity,
            'unit_type': item.unitType.value,
            'temperature': item.temperature.value,
            'total_cost': item.cost,
            'units_added': item.unitsToDeduct,
          });
        }

        for (final entry in totalsByProduct.entries) {
          final productId = entry.key;
          final totals = entry.value;
          final productRef = productRefs[productId]!;
          final snap = productSnaps[productId]!;
          final data = snap.data()!;
          final model = ProductFirestoreMapper.fromMap(data, productId);

          final update = <String, dynamic>{
            'stockUnits': FieldValue.increment(totals.totalUnits),
          };

          final outcome = maybeWeightedPricingAfterPurchase(
            productFromDoc: model,
            stockUnitsBefore: model.stockUnits,
            purchaseTotalUnits: totals.totalUnits,
            purchaseTotalLineCostCop: totals.totalLineCostCop,
            applyRetailPricesFromWeightedCost: params.applyWeightedRetailPrices,
            minCostPerBoxDeltaCopForRetailPrices:
                params.weightedMinCostPerBoxDeltaCopForRetailPrices,
          );
          if (outcome != null) {
            update['costPerBoxCOP'] = outcome.newCostPerBoxCOP;
            if (outcome.newPricesMap != null) {
              update['prices'] = outcome.newPricesMap;
              recalculatedPriceProductNames.add(model.name);
            } else {
              updatedWeightedCostOnlyProductNames.add(model.name);
            }
          }

          transaction.update(productRef, update);
        }

        for (var i = 0; i < params.paymentSplits.length; i++) {
          transaction.update(accountRefs[i], {
            'current_balance': FieldValue.increment(
              -params.paymentSplits[i].amountCop,
            ),
            'updated_at': FieldValue.serverTimestamp(),
          });
        }
      });

      recalculatedPriceProductNames.sort();
      updatedWeightedCostOnlyProductNames.sort();
      return RegisterPurchaseResult(
        recalculatedPriceProductNames: recalculatedPriceProductNames,
        updatedWeightedCostOnlyProductNames:
            updatedWeightedCostOnlyProductNames,
      );
    } on AppFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Obtiene compras registradas en [collectionNamePurchases].
  ///
  /// Parámetros:
  /// [onDate] - Si es **null**, devuelve **todas** las compras ordenadas por `date`
  /// descendente (más recientes primero). Si está definido, filtra al **día calendario**
  /// en hora local (`[onDate]` año/mes/día, desde 00:00 hasta antes del día siguiente).
  ///
  /// Retorna: Lista de mapas con campos del documento más `'id'` (id del doc). Los
  /// timestamps `date` llegan como [Timestamp] de Firestore.
  ///
  /// Lanza [AppFailure] mapeado si falla la consulta (red, permisos, índice faltante).
  ///
  /// Nota: El filtro por día puede requerer índice compuesto `date` + `orderBy` en consola Firebase.
  Future<List<Map<String, dynamic>>> getPurchases({
    DateTime? onDate,
    required String userId,
  }) async {
    try {
      final col = _firebaseService.firestore.collection(
        collectionNamePurchases,
      );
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

  /// Lee todos los documentos de la subcolección de detalle de una compra.
  ///
  /// Parámetros:
  /// [purchaseId] - Id del documento padre en [collectionNamePurchases].
  ///
  /// Retorna: Lista de mapas listos para [PurchaseDetailModel.fromFirestore].
  ///
  /// Lanza [AppFailure] mapeado si falla la lectura (red, permisos).
  Future<List<Map<String, dynamic>>> getPurchaseDetails(
    String purchaseId,
  ) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNamePurchases)
          .doc(purchaseId)
          .collection(collectionNameSalesDetail)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Tramos de pago de una compra en la subcolección [collectionNamePaymentSplits].
  ///
  /// Orden por `sort_order`. Docs sin subcolección devuelven vacío (array legacy en el padre).
  Future<List<Map<String, dynamic>>> getPurchasePaymentSplits(
    String purchaseId,
  ) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNamePurchases)
          .doc(purchaseId)
          .collection(collectionNamePaymentSplits)
          .orderBy('sort_order')
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
