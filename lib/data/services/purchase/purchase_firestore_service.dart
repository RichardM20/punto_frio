import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/utils/sales/sale_description_display.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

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
  /// `cost_per_base_unit_cop` derivado de [maybeWeightedPricingAfterPurchase] difiere
  /// del guardado (**disparador B**), en el mismo `update` se persiste costo base y
  /// `cost_reference_input_cop`. `sale_presentations` solo se escribe si
  /// [RegisterPurchaseParams.applyWeightedRetailPricesFor] es `true` para ese
  /// `productId` y el umbral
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
    RegisterPurchaseParams params, {
    required String userId,
    required String userName,
  }) async {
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

      final supplierId = params.supplierId.trim();
      final supplierName = params.supplierName.trim();
      if (supplierId.isEmpty || supplierName.isEmpty) {
        throw const ValidationFailure(
          'Selecciona un proveedor para registrar la compra.',
        );
      }

      final totalsByProduct = _stockMovementService
          .aggregatePurchaseLineTotalsByProduct(items);
      final recalculatedPriceProductNames = <String>[];
      final updatedWeightedCostOnlyProductNames = <String>[];

      await _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;

        final accountRefs = <DocumentReference<Map<String, dynamic>>>[];
        for (final split in params.paymentSplits) {
          final accountRef =
              await FinancialAccountTransactionHelpers.assertAccountReadableForPurchaseDebit(
                transaction: transaction,
                fs: fs,
                split: split,
                userId: userId,
              );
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

        final supplierReadable =
            await SupplierBalanceTransactionHelpers.assertSupplierReadableForUser(
              transaction: transaction,
              fs: fs,
              supplierId: supplierId,
              userId: userId,
            );

        final purchaseRef = fs.collection(collectionNamePurchases).doc();
        transaction.set(purchaseRef, {
          'id': purchaseRef.id,
          'user_id': userId,
          'user_name': userName,
          'total_cost': totalCost,
          'payment_mode': params.paymentSplits.length == 1 ? 'single' : 'split',
          'date': FieldValue.serverTimestamp(),
          'items_count': items.length,
          'description': items.map(saleHistoryDescriptionSegment).join(', '),
          'supplier_id': supplierId,
          'supplier_name': supplierName,
          ...firestoreShiftIdFields(params.shiftId),
        });

        SupplierBalanceTransactionHelpers.applyNewDebtInTransaction(
          transaction: transaction,
          supplierRef: supplierReadable.ref,
          supplierName: supplierReadable.supplierName,
          userId: userId,
          amountCop: totalCost,
          note: 'Compra surtido · ${items.length} ítem${items.length == 1 ? '' : 's'}',
          shiftId: params.shiftId,
          purchaseId: purchaseRef.id,
        );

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

          final detail = <String, dynamic>{
            'id': detailRef.id,
            'product_id': item.product.id,
            'product_name': item.product.name,
            'quantity': item.quantity,
            'temperature': item.temperature.value,
            'total_cost': item.cost,
            'units_added': item.unitsToDeduct,
          };
          detail['unit_type'] = 'sale_presentation';
          detail['sale_presentation_id'] = item.salePresentationId;
          detail['presentation_name'] = item.presentationDisplayName;
          detail['conversion_factor'] = item.presentationConversionFactor;
          transaction.set(detailRef, detail);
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
            applyRetailPricesFromWeightedCost:
                params.applyWeightedRetailPricesFor(productId),
            minCostPerBoxDeltaCopForRetailPrices:
                params.weightedMinCostPerBoxDeltaCopForRetailPrices,
          );
          if (outcome != null) {
            update['cost_per_base_unit_cop'] = outcome.newCostPerBaseUnitCop;
            if (outcome.newCostReferenceInputCop != null &&
                outcome.newCostReferenceInputCop! > 0) {
              update['cost_reference_input_cop'] =
                  outcome.newCostReferenceInputCop;
            }
            if (outcome.newSalePresentations != null) {
              update['sale_presentations'] = outcome.newSalePresentations!
                  .map((p) => salePresentationToFirestore(p, model.pricingUiMode))
                  .toList();
              recalculatedPriceProductNames.add(model.name);
            } else {
              updatedWeightedCostOnlyProductNames.add(model.name);
            }
          }

          transaction.update(productRef, update);
        }

        for (var i = 0; i < params.paymentSplits.length; i++) {
          FinancialAccountTransactionHelpers.decrementAccountBalance(
            transaction,
            accountRefs[i],
            params.paymentSplits[i].amountCop,
          );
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

  /// Obtiene compras del usuario en [collectionNamePurchases] dentro del rango de fechas del
  /// servidor (`date`).
  ///
  /// **Filtro:** `user_id` = [userId] y `date` en **[startInclusive, endExclusive)** (fin exclusivo),
  /// alineado con [PeriodSelector.onPeriodChanged], que envía inicio a medianoche del primer día
  /// y fin como medianoche del día **siguiente** al último día del periodo.
  ///
  /// **Orden:** `date` descendente (más recientes primero).
  ///
  /// Parámetros:
  /// - [startInclusive] - Inclusivo; típicamente medianoche local del ancla del periodo.
  /// - [endExclusive] - **Exclusivo**; mismo momento que usa el widget de periodo para el límite superior.
  /// - [userId] - Propietario del inventario / compras.
  ///
  /// Retorna: Lista de mapas (`data()` del doc + clave `'id'`). El campo `date` llega como [Timestamp].
  ///
  /// Lanza [AppFailure] mapeado si falla la consulta (red, permisos, índice faltante).
  ///
  /// Nota: puede requerirse índice compuesto en Firebase (`user_id` + `date` + `orderBy`) si la consola lo indica.
  Future<List<Map<String, dynamic>>> getPurchases({
    required DateTime startInclusive,
    required DateTime endExclusive,
    required String userId,
  }) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNamePurchases)
          .where('user_id', isEqualTo: userId)
          .where(
            'date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startInclusive),
          )
          .where('date', isLessThan: Timestamp.fromDate(endExclusive))
          .orderBy('date', descending: true)
          .get();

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
