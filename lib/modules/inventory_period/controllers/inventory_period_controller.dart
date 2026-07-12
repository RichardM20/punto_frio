import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Estado del módulo «Arqueo de inventario».
class InventoryPeriodController extends GetxController {
  InventoryPeriodController({
    required InventoryPeriodRepository repository,
    required ProductRepository productRepository,
  }) : _repository = repository,
       _productRepository = productRepository;

  final InventoryPeriodRepository _repository;
  final ProductRepository _productRepository;

  final Rxn<InventoryPeriodModel> openPeriod = Rxn<InventoryPeriodModel>();
  final RxList<InventoryPeriodModel> closedPeriods =
      <InventoryPeriodModel>[].obs;
  final Rxn<InventoryPeriodModel> lastClosedPeriod =
      Rxn<InventoryPeriodModel>();
  final Rxn<InventoryPeriodSnapshot> activeSnapshot =
      Rxn<InventoryPeriodSnapshot>();

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxBool loading = false.obs;
  final RxBool submitting = false.obs;
  final RxInt purchaseCountPreview = 0.obs;
  final RxInt purchasesCostPreviewCop = 0.obs;

  /// `true` tras la primera emisión del stream de periodo abierto.
  ///
  /// Permite decidir el arranque automático del arqueo sin condiciones de carrera
  /// (el valor inicial de [openPeriod] es `null` antes de que Firestore responda).
  final RxBool openPeriodLoaded = false.obs;

  @override
  void onInit() {
    super.onInit();
    _bindStreams();
    loadProducts();
    refreshPurchasePreview();
  }

  void _bindStreams() {
    ever(openPeriod, (_) => refreshPurchasePreview());
    _repository.watchOpenPeriod().listen((period) {
      openPeriod.value = period;
      openPeriodLoaded.value = true;
    });
    _repository.watchClosedPeriods(limit: 15).listen(closedPeriods.assignAll);
    _repository.fetchLastClosedPeriod().then((p) => lastClosedPeriod.value = p);
  }

  Future<void> loadProducts() async {
    try {
      products.assignAll(await _productRepository.fetchProductsOnce());
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    }
  }

  Future<void> refreshPurchasePreview() async {
    final period = openPeriod.value;
    if (period == null || period.openedAt == null) {
      purchaseCountPreview.value = 0;
      purchasesCostPreviewCop.value = 0;
      return;
    }
    try {
      final preview = await _repository.previewPurchasesInRange(
        startInclusive: period.openedAt!,
        endExclusive: DateTime.now(),
      );
      purchaseCountPreview.value = preview.count;
      purchasesCostPreviewCop.value = preview.totalCostCop;
    } catch (_) {
      purchaseCountPreview.value = 0;
      purchasesCostPreviewCop.value = 0;
    }
  }

  Future<void> reload() async {
    loading.value = true;
    try {
      await loadProducts();
      lastClosedPeriod.value = await _repository.fetchLastClosedPeriod();
      await refreshPurchasePreview();
      if (activeSnapshot.value != null) {
        final id = activeSnapshot.value!.period.id;
        activeSnapshot.value = await _repository.loadClosedSnapshot(id);
      }
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      loading.value = false;
    }
  }

  void clearActiveSnapshot() => activeSnapshot.value = null;

  Future<void> viewClosedPeriod(String periodId) async {
    loading.value = true;
    try {
      activeSnapshot.value = await _repository.loadClosedSnapshot(periodId);
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      loading.value = false;
    }
  }

  /// Ejecuta un arqueo instantáneo: compara físico vs stock de la app,
  /// persiste el resumen y actualiza el stock al conteo físico.
  Future<void> submitInstantCount(
    Map<String, int> physicalUnits, {
    int periodDiscountCop = 0,
  }) async {
    if (submitting.value) return;
    submitting.value = true;
    try {
      final snapshot = await _repository.performInstantCount(
        physicalByProductId: physicalUnits,
        periodDiscountCop: periodDiscountCop,
      );
      activeSnapshot.value = snapshot;
      await loadProducts();
      lastClosedPeriod.value = await _repository.fetchLastClosedPeriod();
      CustomSnackbar.showSuccess(
        title: 'Arqueo',
        message: 'Arqueo guardado. Stock actualizado al conteo físico.',
      );
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      submitting.value = false;
    }
  }

  /// Abre periodo con conteo inicial por producto.
  Future<void> submitOpenPeriod(Map<String, int> openingUnits) async {
    if (submitting.value) return;
    submitting.value = true;
    try {
      await _repository.openPeriod(
        openingUnitsByProductId: openingUnits,
        previousPeriodId: lastClosedPeriod.value?.id,
      );
      activeSnapshot.value = null;
      CustomSnackbar.showSuccess(
        title: 'Arqueo',
        message: 'Arqueo iniciado correctamente.',
      );
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      submitting.value = false;
    }
  }

  /// Cierra periodo abierto con conteo final y descuento.
  Future<void> submitClosePeriod({
    required Map<String, int> closingUnits,
    required int periodDiscountCop,
  }) async {
    final period = openPeriod.value;
    if (period == null || period.openedAt == null || submitting.value) return;
    submitting.value = true;
    try {
      final snapshot = await _repository.closePeriod(
        periodId: period.id,
        closingUnitsByProductId: closingUnits,
        periodDiscountCop: periodDiscountCop,
        openedAt: period.openedAt!,
      );
      activeSnapshot.value = snapshot;
      CustomSnackbar.showSuccess(
        title: 'Arqueo',
        message: 'Arqueo cerrado. Resumen listo.',
      );
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      submitting.value = false;
    }
  }

  Map<String, int> stockUnitsByProductId() {
    return {for (final p in products) p.id: p.stockUnits};
  }

  String? lastClosedLabel() {
    final closed = lastClosedPeriod.value?.closedAt;
    if (closed == null) return null;
    return 'Último cierre: ${formatShortDateTime(closed)}';
  }
}
