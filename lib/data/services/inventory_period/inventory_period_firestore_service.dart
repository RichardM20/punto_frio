import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Persistencia de arqueos de inventario (`inventory_periods`).
class InventoryPeriodFirestoreService {
  InventoryPeriodFirestoreService({required FirebaseService firebaseService})
    : _firebaseService = firebaseService;

  final FirebaseService _firebaseService;

  static void _assertOwnedByUser(Map<String, dynamic> data, String userId) {
    final owner = data['user_id'] as String?;
    if (owner != null && owner.isNotEmpty && owner != userId) {
      throw const ValidationFailure('Este arqueo pertenece a otro usuario.');
    }
  }

  CollectionReference<Map<String, dynamic>> get _periodsCol =>
      _firebaseService.firestore.collection(collectionNameInventoryPeriods);

  /// Stream del periodo `open` del negocio, o `null`.
  Stream<Map<String, dynamic>?> watchOpenPeriodMap(String userId) {
    return _periodsCol
        .where('user_id', isEqualTo: userId)
        .where('status', isEqualTo: InventoryPeriodStatus.open.value)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return null;
          final doc = snapshot.docs.first;
          return <String, dynamic>{...doc.data(), 'id': doc.id};
        });
  }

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

  /// Abre periodo si no hay otro `open` para el mismo [userId].
  ///
  /// Stock: solo persiste conteo inicial por producto; no modifica `products.stockUnits`.
  Future<String> openPeriod({
    required OpenInventoryPeriodParams params,
    required Map<String, String> productNamesById,
  }) async {
    final userId = params.userId.trim();
    if (userId.isEmpty) {
      throw const ValidationFailure('Usuario de negocio no válido.');
    }
    final opener = params.openedByName.trim().isEmpty
        ? 'Operador'
        : params.openedByName.trim();
    if (params.openingUnitsByProductId.isEmpty) {
      throw const ValidationFailure(
        'Indica el inventario inicial de al menos un producto.',
      );
    }

    final openSnap = await _periodsCol
        .where('user_id', isEqualTo: userId)
        .where('status', isEqualTo: InventoryPeriodStatus.open.value)
        .limit(1)
        .get();
    if (openSnap.docs.isNotEmpty) {
      throw const ValidationFailure(
        'Ya hay un arqueo de inventario abierto. Ciérralo antes de iniciar otro.',
      );
    }

    final periodRef = _periodsCol.doc();
    final header = InventoryPeriodModel(
      id: periodRef.id,
      userId: userId,
      status: InventoryPeriodStatus.open,
      openedByName: opener,
      openedAt: null,
      previousPeriodId: params.previousPeriodId,
    );

    await _firebaseService.runTransaction((transaction) async {
      transaction.set(
        periodRef,
        header.toFirestoreOpen(openedAt: FieldValue.serverTimestamp()),
      );
      for (final entry in params.openingUnitsByProductId.entries) {
        if (entry.value < 0) {
          throw const ValidationFailure(
            'Las unidades iniciales no pueden ser negativas.',
          );
        }
        final lineRef = periodRef
            .collection(collectionNameInventoryPeriodLines)
            .doc(entry.key);
        final name = productNamesById[entry.key]?.trim() ?? 'Producto';
        transaction.set(lineRef, {
          'product_id': entry.key,
          'product_name': name,
          'opening_units': entry.value,
          'closing_units': 0,
          'purchased_units': 0,
          'inferred_sold_units': 0,
          'reference_sale_price_per_unit_cop': 0,
          'reference_cost_per_unit_cop': 0,
          'inferred_revenue_cop': 0,
          'inferred_cmv_cop': 0,
          'inferred_margin_cop': 0,
          'has_count_anomaly': false,
          'missing_sale_price': false,
        });
      }
    });

    return periodRef.id;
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

  /// Cierra periodo `open` con líneas y totales ya calculados.
  Future<void> closePeriod(CloseInventoryPeriodParams params) async {
    final userId = params.userId.trim();
    if (userId.isEmpty) {
      throw const ValidationFailure('Usuario de negocio no válido.');
    }
    if (params.lines.isEmpty) {
      throw const ValidationFailure(
        'Indica el conteo final de al menos un producto.',
      );
    }
    if (params.periodDiscountCop < 0) {
      throw const ValidationFailure('El descuento no puede ser negativo.');
    }

    final periodRef = _periodsCol.doc(params.periodId);

    await _firebaseService.runTransaction((transaction) async {
      final periodSnap = await transaction.get(periodRef);
      if (!periodSnap.exists) {
        throw const ValidationFailure('El arqueo no existe.');
      }
      final data = periodSnap.data()!;
      _assertOwnedByUser(data, userId);
      if (data['status'] != InventoryPeriodStatus.open.value) {
        throw const ValidationFailure('Este arqueo ya está cerrado.');
      }

      transaction.update(
        periodRef,
        InventoryPeriodModel(
          id: params.periodId,
          userId: userId,
          status: InventoryPeriodStatus.closed,
          openedByName: (data['opened_by_name'] as String?) ?? '',
          openedAt: null,
        ).toFirestoreClosed(
          closedAt: FieldValue.serverTimestamp(),
          closedByName: params.closedByName.trim().isEmpty
              ? 'Operador'
              : params.closedByName.trim(),
          periodDiscountCop: params.periodDiscountCop,
          totalInferredRevenueCop: params.totalInferredRevenueCop,
          totalInferredCmvCop: params.totalInferredCmvCop,
          grossMarginCop: params.grossMarginCop,
          netMarginCop: params.netMarginCop,
          totalInferredSoldUnits: params.totalInferredSoldUnits,
          purchaseCount: params.purchaseCount,
          purchasesTotalCostCop: params.purchasesTotalCostCop,
          daysInPeriod: params.daysInPeriod,
          anomalyProductCount: params.anomalyProductCount,
        ),
      );

      for (final line in params.lines) {
        final lineRef = periodRef
            .collection(collectionNameInventoryPeriodLines)
            .doc(line.productId);
        transaction.set(lineRef, line.toFirestore());
      }
    });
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
