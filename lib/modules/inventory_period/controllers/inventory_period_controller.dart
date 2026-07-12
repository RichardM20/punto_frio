import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Estado del módulo «Arqueo de inventario» (arqueo instantáneo en un paso).
class InventoryPeriodController extends GetxController {
  InventoryPeriodController({
    required InventoryPeriodRepository repository,
    required ProductRepository productRepository,
  }) : _repository = repository,
       _productRepository = productRepository;

  final InventoryPeriodRepository _repository;
  final ProductRepository _productRepository;

  final RxList<InventoryPeriodModel> closedPeriods =
      <InventoryPeriodModel>[].obs;
  final Rxn<InventoryPeriodModel> lastClosedPeriod =
      Rxn<InventoryPeriodModel>();
  final Rxn<InventoryPeriodSnapshot> activeSnapshot =
      Rxn<InventoryPeriodSnapshot>();

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxBool loading = false.obs;
  final RxBool submitting = false.obs;

  /// `true` tras la carga inicial (productos + último cierre).
  ///
  /// Permite decidir el arranque automático del arqueo sin condiciones de
  /// carrera con la primera lectura de Firestore.
  final RxBool ready = false.obs;

  @override
  void onInit() {
    super.onInit();
    _repository.watchClosedPeriods(limit: 15).listen(closedPeriods.assignAll);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await loadProducts();
    lastClosedPeriod.value = await _repository.fetchLastClosedPeriod();
    ready.value = true;
  }

  Future<void> loadProducts() async {
    try {
      products.assignAll(await _productRepository.fetchProductsOnce());
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    }
  }

  Future<void> reload() async {
    loading.value = true;
    try {
      await loadProducts();
      lastClosedPeriod.value = await _repository.fetchLastClosedPeriod();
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
  Future<bool> submitInstantCount(
    Map<String, int> physicalUnits, {
    int periodDiscountCop = 0,
  }) async {
    if (submitting.value) return false;
    submitting.value = true;
    try {
      final snapshot = await _repository.performInstantCount(
        physicalByProductId: physicalUnits,
        periodDiscountCop: periodDiscountCop,
      );
      activeSnapshot.value = snapshot;
      await loadProducts();
      lastClosedPeriod.value = await _repository.fetchLastClosedPeriod();
      return true;
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      return false;
    } finally {
      submitting.value = false;
    }
  }

  String? lastClosedLabel() {
    final closed = lastClosedPeriod.value?.closedAt;
    if (closed == null) return null;
    return 'Último cierre: ${formatShortDateTime(closed)}';
  }
}
