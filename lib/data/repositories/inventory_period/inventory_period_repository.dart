import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Casos de uso de arqueo de inventario por periodo.
class InventoryPeriodRepository {
  InventoryPeriodRepository({
    required InventoryPeriodFirestoreService periodService,
    required ProductRepository productRepository,
    required UserSessionStorageService userSessionStorage,
  }) : _periodService = periodService,
       _productRepository = productRepository,
       _userSessionStorage = userSessionStorage;

  final InventoryPeriodFirestoreService _periodService;
  final ProductRepository _productRepository;
  final UserSessionStorageService _userSessionStorage;

  String get _businessUserId => _userSessionStorage.businessUserId;

  String get _performedByName {
    final n = _userSessionStorage.userName.trim();
    return n.isEmpty ? 'Usuario' : n;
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
