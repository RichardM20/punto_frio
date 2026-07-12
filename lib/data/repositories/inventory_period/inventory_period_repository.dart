import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Casos de uso de arqueo de inventario por periodo.
class InventoryPeriodRepository {
  InventoryPeriodRepository({
    required InventoryPeriodFirestoreService periodService,
    required PurchaseRepository purchaseRepository,
    required ProductRepository productRepository,
    required UserSessionStorageService userSessionStorage,
  }) : _periodService = periodService,
       _purchaseRepository = purchaseRepository,
       _productRepository = productRepository,
       _userSessionStorage = userSessionStorage;

  final InventoryPeriodFirestoreService _periodService;
  final PurchaseRepository _purchaseRepository;
  final ProductRepository _productRepository;
  final UserSessionStorageService _userSessionStorage;

  String get _businessUserId => _userSessionStorage.businessUserId;

  String get _performedByName {
    final n = _userSessionStorage.userName.trim();
    return n.isEmpty ? 'Usuario' : n;
  }

  Stream<InventoryPeriodModel?> watchOpenPeriod() {
    return _periodService.watchOpenPeriodMap(_businessUserId).map((map) {
      if (map == null) return null;
      final id = map['id'] as String? ?? '';
      return InventoryPeriodModel.fromFirestore(map, id);
    });
  }

  Stream<List<InventoryPeriodModel>> watchClosedPeriods({int limit = 20}) {
    return _periodService
        .watchClosedPeriodMaps(_businessUserId, limit: limit)
        .map(
          (maps) => maps
              .map(
                (m) => InventoryPeriodModel.fromFirestore(
                  m,
                  m['id'] as String? ?? '',
                ),
              )
              .toList(),
        );
  }

  /// Último periodo cerrado (para mostrar fecha de referencia).
  Future<InventoryPeriodModel?> fetchLastClosedPeriod() async {
    final closed = await _periodService
        .watchClosedPeriodMaps(_businessUserId, limit: 1)
        .first;
    if (closed.isEmpty) return null;
    final m = closed.first;
    return InventoryPeriodModel.fromFirestore(m, m['id'] as String? ?? '');
  }

  /// Líneas de apertura del periodo abierto.
  Future<Map<String, int>> fetchOpeningUnitsForPeriod(String periodId) async {
    final maps = await _periodService.fetchLineMaps(periodId);
    return {
      for (final m in maps)
        (m['id'] as String? ?? m['product_id'] as String? ?? ''):
            (m['opening_units'] as num?)?.toInt() ?? 0,
    }..removeWhere((key, _) => key.isEmpty);
  }

  /// Compras del rango **[startInclusive, endExclusive)**.
  Future<({int count, int totalCostCop})> previewPurchasesInRange({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final purchases = await _purchaseRepository.getPurchases(
      startInclusive: startInclusive,
      endExclusive: endExclusive,
    );
    return (
      count: purchases.length,
      totalCostCop: InventoryPeriodComposer.purchasesTotalCostCop(purchases),
    );
  }

  /// Abre periodo con conteo inicial por producto.
  Future<String> openPeriod({
    required Map<String, int> openingUnitsByProductId,
    String? previousPeriodId,
  }) async {
    final products = await _productRepository.fetchProductsOnce();
    final names = {for (final p in products) p.id: p.name};
    final filtered = {
      for (final e in openingUnitsByProductId.entries)
        if (e.value > 0) e.key: e.value,
    };
    return _periodService.openPeriod(
      params: OpenInventoryPeriodParams(
        userId: _businessUserId,
        openedByName: _performedByName,
        openingUnitsByProductId: filtered,
        previousPeriodId: previousPeriodId,
      ),
      productNamesById: names,
    );
  }

  /// Ejecuta un **arqueo instantáneo** (un solo paso).
  ///
  /// Toma como base el stock actual de la app (`opening`), lo compara con el
  /// conteo físico ingresado (`closing`) sin compras intermedias
  /// (`purchased = 0`), de modo que `inferredSold = enApp − físico` = faltante.
  /// Persiste el arqueo cerrado y **actualiza `stockUnits` al conteo físico**.
  Future<InventoryPeriodSnapshot> performInstantCount({
    required Map<String, int> physicalByProductId,
    int periodDiscountCop = 0,
  }) async {
    final discount = periodDiscountCop < 0 ? 0 : periodDiscountCop;
    final products = await _productRepository.fetchProductsOnce();
    if (products.isEmpty) {
      throw const ValidationFailure('No hay productos para arquear.');
    }
    final productsById = {for (final p in products) p.id: p};

    final openingUnits = {for (final p in products) p.id: p.stockUnits};
    final closingUnits = <String, int>{};
    for (final p in products) {
      final v = physicalByProductId[p.id] ?? p.stockUnits;
      closingUnits[p.id] = v < 0 ? 0 : v;
    }

    final lines = InventoryPeriodComposer.composeLines(
      openingUnitsByProductId: openingUnits,
      closingUnitsByProductId: closingUnits,
      purchasedUnitsByProductId: const {},
      productsById: productsById,
    );

    final computations = lines
        .map(
          (l) => computeInventoryPeriodLine(
            productId: l.productId,
            productName: l.productName,
            openingUnits: l.openingUnits,
            purchasedUnits: l.purchasedUnits,
            closingUnits: l.closingUnits,
            product: productsById[l.productId],
          ),
        )
        .toList();

    final totals = inventoryPeriodTotalsFromLines(
      lines: computations,
      periodDiscountCop: discount,
    );

    final periodId = await _periodService.saveInstantCount(
      userId: _businessUserId,
      performedByName: _performedByName,
      lines: lines,
      newStockByProductId: closingUnits,
      periodDiscountCop: discount,
      totalInferredRevenueCop: totals.totalInferredRevenueCop,
      totalInferredCmvCop: totals.totalInferredCmvCop,
      grossMarginCop: totals.grossMarginCop,
      netMarginCop: totals.netMarginCop,
      totalInferredSoldUnits: totals.totalInferredSoldUnits,
      anomalyProductCount: totals.anomalyProductCount,
    );

    final now = DateTime.now();
    final header = InventoryPeriodModel(
      id: periodId,
      userId: _businessUserId,
      status: InventoryPeriodStatus.closed,
      openedByName: _performedByName,
      openedAt: now,
      closedAt: now,
      closedByName: _performedByName,
      periodDiscountCop: discount,
      totalInferredRevenueCop: totals.totalInferredRevenueCop,
      totalInferredCmvCop: totals.totalInferredCmvCop,
      grossMarginCop: totals.grossMarginCop,
      netMarginCop: totals.netMarginCop,
      totalInferredSoldUnits: totals.totalInferredSoldUnits,
      purchaseCount: 0,
      purchasesTotalCostCop: 0,
      daysInPeriod: 1,
      anomalyProductCount: totals.anomalyProductCount,
    );

    return InventoryPeriodComposer.composeSnapshot(
      periodHeader: header,
      lines: lines,
    );
  }

  /// Cierra periodo: agrega compras del rango, infiere ventas y persiste resumen.
  Future<InventoryPeriodSnapshot> closePeriod({
    required String periodId,
    required Map<String, int> closingUnitsByProductId,
    required int periodDiscountCop,
    required DateTime openedAt,
  }) async {
    final endExclusive = DateTime.now();
    final purchases = await _purchaseRepository.getPurchases(
      startInclusive: openedAt,
      endExclusive: endExclusive,
    );
    final allDetails = <PurchaseDetailModel>[];
    for (final purchase in purchases) {
      final details = await _purchaseRepository.getPurchaseDetails(purchase.id);
      allDetails.addAll(details);
    }
    final purchasedByProduct =
        InventoryPeriodComposer.purchasedUnitsFromDetails(allDetails);

    final openingUnits = await fetchOpeningUnitsForPeriod(periodId);
    final products = await _productRepository.fetchProductsOnce();
    final productsById = {for (final p in products) p.id: p};

    final lines = InventoryPeriodComposer.composeLines(
      openingUnitsByProductId: openingUnits,
      closingUnitsByProductId: closingUnitsByProductId,
      purchasedUnitsByProductId: purchasedByProduct,
      productsById: productsById,
    );

    final computations = lines
        .map(
          (l) => computeInventoryPeriodLine(
            productId: l.productId,
            productName: l.productName,
            openingUnits: l.openingUnits,
            purchasedUnits: l.purchasedUnits,
            closingUnits: l.closingUnits,
            product: productsById[l.productId],
          ),
        )
        .toList();

    final totals = inventoryPeriodTotalsFromLines(
      lines: computations,
      periodDiscountCop: periodDiscountCop,
    );

    final days = inventoryPeriodDaysInclusive(openedAt, endExclusive);

    await _periodService.closePeriod(
      CloseInventoryPeriodParams(
        periodId: periodId,
        userId: _businessUserId,
        closedByName: _performedByName,
        periodDiscountCop: periodDiscountCop,
        lines: lines,
        totalInferredRevenueCop: totals.totalInferredRevenueCop,
        totalInferredCmvCop: totals.totalInferredCmvCop,
        grossMarginCop: totals.grossMarginCop,
        netMarginCop: totals.netMarginCop,
        totalInferredSoldUnits: totals.totalInferredSoldUnits,
        purchaseCount: purchases.length,
        purchasesTotalCostCop:
            InventoryPeriodComposer.purchasesTotalCostCop(purchases),
        daysInPeriod: days,
        anomalyProductCount: totals.anomalyProductCount,
      ),
    );

    final header = InventoryPeriodModel(
      id: periodId,
      userId: _businessUserId,
      status: InventoryPeriodStatus.closed,
      openedByName: _performedByName,
      openedAt: openedAt,
      closedAt: endExclusive,
      closedByName: _performedByName,
      periodDiscountCop: periodDiscountCop,
      totalInferredRevenueCop: totals.totalInferredRevenueCop,
      totalInferredCmvCop: totals.totalInferredCmvCop,
      grossMarginCop: totals.grossMarginCop,
      netMarginCop: totals.netMarginCop,
      totalInferredSoldUnits: totals.totalInferredSoldUnits,
      purchaseCount: purchases.length,
      purchasesTotalCostCop:
          InventoryPeriodComposer.purchasesTotalCostCop(purchases),
      daysInPeriod: days,
      anomalyProductCount: totals.anomalyProductCount,
    );

    return InventoryPeriodComposer.composeSnapshot(
      periodHeader: header,
      lines: lines,
    );
  }

  /// Lee snapshot de un periodo cerrado por id.
  Future<InventoryPeriodSnapshot> loadClosedSnapshot(String periodId) async {
    final raw = await _periodService.fetchPeriodWithLines(periodId);
    final header = InventoryPeriodModel.fromFirestore(
      raw.header,
      raw.header['id'] as String? ?? periodId,
    );
    final lines = raw.lines
        .map(
          (m) => InventoryPeriodLineModel.fromFirestore(
            m,
            m['id'] as String? ?? m['product_id'] as String? ?? '',
          ),
        )
        .toList();
    return InventoryPeriodComposer.composeSnapshot(
      periodHeader: header,
      lines: lines,
    );
  }
}
