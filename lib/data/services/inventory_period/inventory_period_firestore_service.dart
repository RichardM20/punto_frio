import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Persistencia de arqueos de inventario (`inventory_periods`).
class InventoryPeriodFirestoreService {
  InventoryPeriodFirestoreService({required FirebaseService firebaseService})
    : _firebaseService = firebaseService;

  final FirebaseService _firebaseService;

  CollectionReference<Map<String, dynamic>> get _periodsCol =>
      _firebaseService.firestore.collection(collectionNameInventoryPeriods);

  /// Historial de periodos cerrados, más recientes primero.
  Stream<List<Map<String, dynamic>>> watchClosedPeriodMaps(
    String userId, {
    int limit = 20,
  }) {
    return _periodsCol
        .where('user_id', isEqualTo: userId)
        .where('status', isEqualTo: InventoryPeriodStatus.closed.value)
        .orderBy('closed_at', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
              .toList(),
        );
  }

  /// Lectura puntual de líneas de apertura (`opening_units` > 0 o todas).
  Future<List<Map<String, dynamic>>> fetchLineMaps(String periodId) async {
    final snap = await _periodsCol
        .doc(periodId)
        .collection(collectionNameInventoryPeriodLines)
        .get();
    return snap.docs
        .map((d) => <String, dynamic>{...d.data(), 'id': d.id})
        .toList();
  }

  /// Guarda un **arqueo instantáneo** (un solo paso) ya calculado.
  ///
  /// Crea el documento del arqueo directamente en estado `closed` (apertura y
  /// cierre en el mismo instante), persiste las líneas y **actualiza
  /// `products.stockUnits`** al conteo físico en un único `WriteBatch`.
  Future<String> saveInstantCount({
    required String userId,
    required String performedByName,
    required List<InventoryPeriodLineModel> lines,
    required Map<String, int> newStockByProductId,
    required int periodDiscountCop,
    required int totalInferredRevenueCop,
    required int totalInferredCmvCop,
    required int grossMarginCop,
    required int netMarginCop,
    required int totalInferredSoldUnits,
    required int anomalyProductCount,
  }) async {
    final uid = userId.trim();
    if (uid.isEmpty) {
      throw const ValidationFailure('Usuario de negocio no válido.');
    }
    if (lines.isEmpty) {
      throw const ValidationFailure(
        'Indica el conteo físico de al menos un producto.',
      );
    }
    if (periodDiscountCop < 0) {
      throw const ValidationFailure('El descuento no puede ser negativo.');
    }
    final performer = performedByName.trim().isEmpty
        ? 'Operador'
        : performedByName.trim();

    final periodRef = _periodsCol.doc();
    final now = FieldValue.serverTimestamp();
    final batch = _firebaseService.firestore.batch();

    batch.set(periodRef, {
      'user_id': uid,
      'status': InventoryPeriodStatus.closed.value,
      'opened_by_name': performer,
      'opened_at': now,
      'closed_at': now,
      'closed_by_name': performer,
      'period_discount_cop': periodDiscountCop,
      'total_inferred_revenue_cop': totalInferredRevenueCop,
      'total_inferred_cmv_cop': totalInferredCmvCop,
      'gross_margin_cop': grossMarginCop,
      'net_margin_cop': netMarginCop,
      'total_inferred_sold_units': totalInferredSoldUnits,
      'purchase_count': 0,
      'purchases_total_cost_cop': 0,
      'days_in_period': 1,
      'anomaly_product_count': anomalyProductCount,
      'is_instant_count': true,
    });

    for (final line in lines) {
      final lineRef = periodRef
          .collection(collectionNameInventoryPeriodLines)
          .doc(line.productId);
      batch.set(lineRef, line.toFirestore());
    }

    final productsCol = _firebaseService.firestore.collection(
      collectionNameProduct,
    );
    newStockByProductId.forEach((productId, stock) {
      final id = productId.trim();
      if (id.isEmpty) return;
      batch.set(productsCol.doc(id), {
        'stockUnits': stock < 0 ? 0 : stock,
      }, SetOptions(merge: true));
    });

    await batch.commit();
    return periodRef.id;
  }

  /// Lee cabecera + líneas de un periodo cerrado.
  Future<({Map<String, dynamic> header, List<Map<String, dynamic>> lines})>
  fetchPeriodWithLines(String periodId) async {
    final headerSnap = await _periodsCol.doc(periodId).get();
    if (!headerSnap.exists) {
      throw const ValidationFailure('Arqueo no encontrado.');
    }
    final lines = await fetchLineMaps(periodId);
    return (
      header: <String, dynamic>{...headerSnap.data()!, 'id': headerSnap.id},
      lines: lines,
    );
  }
}
