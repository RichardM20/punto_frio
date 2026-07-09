import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/firestore_shift_id_field.dart';
import 'package:punto_frio_donde_angel/core/utils/sales/sale_cost_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/sales/sale_description_display.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Escritura transaccional del documento de venta, tramos y detalle de líneas.
///
/// Usado por [SalesFirestoreService.saveSale] y por [SalesFirestoreService.recordSaleLedgerOnly]
/// para no duplicar el shape de `sales` / `payment_splits` / `details`.
class SaleFirestoreTransactionWrites {
  SaleFirestoreTransactionWrites._();

  /// Persiste cabecera, subcolección [collectionNamePaymentSplits] y [collectionNameSalesDetail].
  ///
  /// Si [deductStockFromProducts] es `true`, aplica `stockUnits` negativo por línea en
  /// [collectionNameProduct] (misma semántica que venta normal).
  static void writeSaleDocumentsInTransaction({
    required Transaction transaction,
    required FirebaseFirestore fs,
    required DocumentReference<Map<String, dynamic>> saleRef,
    required SaveSaleParams params,
    required bool deductStockFromProducts,
  }) {
    final items = params.items;
    final totalCostCop =
        params.totalCostCop ?? totalSaleCostCopFromItems(items);

    transaction.set(saleRef, {
      'id': saleRef.id,
      'user_id': params.userId,
      'user_name': params.userName,
      'subtotal_before_discount': params.subtotalBeforeDiscount,
      'discount_amount': params.discountAmount,
      'total': params.total,
      'payment_mode': params.paymentSplits.length == 1 ? 'single' : 'split',
      'date': params.saleRecordedAt != null
          ? Timestamp.fromDate(params.saleRecordedAt!)
          : FieldValue.serverTimestamp(),
      'items_count': items.length,
      'description': items.map(saleHistoryDescriptionSegment).join(', '),
      'total_cost_cop': totalCostCop,
      ...firestoreShiftIdFields(params.shiftId),
    });

    for (var i = 0; i < params.paymentSplits.length; i++) {
      final splitRef = saleRef.collection(collectionNamePaymentSplits).doc();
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

      final detail = <String, dynamic>{
        'id': detailRef.id,
        'product_id': item.product.id,
        'product_name': item.product.name,
        'category_id': item.product.categoryId,
        'quantity': item.quantity,
        'unit_type': 'sale_presentation',
        'temperature': item.temperature.value,
        'subtotal': item.subtotal,
        'units_deducted': item.unitsToDeduct,
        'sale_presentation_id': item.salePresentationId,
        'presentation_name': item.presentationDisplayName,
        'conversion_factor': item.presentationConversionFactor,
        'unit_price_cop': item.unitPriceCop,
      };
      transaction.set(detailRef, detail);

      if (deductStockFromProducts) {
        transaction.update(productRef, {
          'stockUnits': FieldValue.increment(-item.unitsToDeduct),
        });
      }
    }
  }
}
