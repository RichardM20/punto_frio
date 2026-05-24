import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory/inventory.dart';

/// Controlador de historial para ventas diarias y detalle por transacción.
class HistoryController extends GetxController {
  static HistoryController get to => Get.find<HistoryController>();

  HistoryController({required SalesRepository repository})
    : _repository = repository,
      selectedRange = Rx<DateTimeRange>(initialDayRange());

  final SalesRepository _repository;

  /// Rango activo **[inicio, fin)** para historial (compatible con [PeriodSelector]).
  final Rx<DateTimeRange> selectedRange;

  /// Ventas del periodo (sin filtro de categoría).
  final RxList<SaleModel> sales = <SaleModel>[].obs;

  /// Subconjunto tras filtro de categoría; vacío si [selectedCategoryId] es «Todas».
  final RxList<SaleModel> filteredSales = <SaleModel>[].obs;

  final RxBool isLoading = true.obs;

  /// Carga detalles para aplicar filtro por categoría.
  final RxBool isCategoryFilterLoading = false.obs;

  /// [kSalesHistoryCategoryAll] = todas las categorías.
  final RxString selectedCategoryId = kSalesHistoryCategoryAll.obs;

  /// Texto de búsqueda por nombre de producto (UI + filtro local).
  final RxString searchQuery = ''.obs;

  /// Campo «Buscar transacciones» enlazado con [SearchProductInput].
  final TextEditingController searchController = TextEditingController();

  final RxList<SaleDetailModel> details = <SaleDetailModel>[].obs;
  final RxList<PaymentSplit> paymentSplits = <PaymentSplit>[].obs;

  final Map<String, Set<String>> _saleCategoryIdsCache = {};

  /// Listado visible en UI según filtro de categoría.
  List<SaleModel> get displaySales {
    if (selectedCategoryId.value == kSalesHistoryCategoryAll) {
      return sales;
    }
    return filteredSales;
  }

  /// Ventas visibles tras categoría y búsqueda por nombre de producto.
  List<SaleModel> get visibleSales =>
      filterSalesByProductNameSearch(displaySales);

  /// Filtra [source] por [searchQuery] (nombres en [SaleModel.description]).
  List<SaleModel> filterSalesByProductNameSearch(List<SaleModel> source) {
    final q = searchQuery.value.trim();
    if (q.isEmpty) return source;
    return source
        .where((s) => saleMatchesProductNameSearch(s.description, q))
        .toList();
  }

  /// Actualiza el filtro de búsqueda desde [SearchProductInput.onChanged].
  void updateSearchQuery(String value) {
    searchQuery.value = value;
  }

  /// Suma de [SaleModel.totalFinal] del listado visible (periodo + categoría + búsqueda).
  int get periodTotal =>
      visibleSales.fold(0, (sum, sale) => sum + sale.totalFinal);

  /// Etiqueta bajo el total en la tarjeta verde (rango del filtro activo).
  String get periodBalanceLabel {
    final start = selectedRange.value.start;
    final endExclusive = selectedRange.value.end;
    final lastDay = endExclusive.subtract(const Duration(days: 1));
    String fmt(DateTime d) => formatDayMonthAbbrYearEs(d, titleCase: true);
    if (start.year == lastDay.year &&
        start.month == lastDay.month &&
        start.day == lastDay.day) {
      return fmt(start);
    }
    return '${fmt(start)} – ${fmt(lastDay)}';
  }

  String get selectedCategoryLabel {
    if (selectedCategoryId.value == kSalesHistoryCategoryAll) {
      return 'Todas las categorías';
    }
    return productCategoryLabel(selectedCategoryId.value);
  }

  @override
  void onInit() {
    super.onInit();
    LoggerService.info(
      'HistoryController',
      'Inicializando controlador de historial de ventas',
    );
    loadSalesForRange();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// Carga ventas del rango activo o del [range] recibido.
  ///
  /// Convención: [DateTimeRange.end] es exclusivo para consultas Firestore.
  Future<void> loadSalesForRange({DateTimeRange? range}) async {
    selectedRange.value = range ?? selectedRange.value;
    isLoading.value = true;
    _saleCategoryIdsCache.clear();
    try {
      sales.value = await _repository.getSales(
        startInclusive: selectedRange.value.start,
        endExclusive: selectedRange.value.end,
      );
      LoggerService.success(
        'HistoryController',
        'Ventas cargadas: ${sales.length} (rango ${selectedRange.value.start} - ${selectedRange.value.end})',
      );
      await _reapplyCategoryFilterIfNeeded();
    } catch (e) {
      LoggerService.error('HistoryController', 'Error cargando ventas', e);
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isLoading.value = false;
    }
  }

  /// Filtra ventas del periodo que incluyen al menos una línea de [categoryId].
  ///
  /// [kSalesHistoryCategoryAll] muestra todas sin consultar detalles.
  Future<void> setCategoryFilter(String categoryId) async {
    selectedCategoryId.value = categoryId;
    if (categoryId == kSalesHistoryCategoryAll) {
      filteredSales.clear();
      return;
    }
    await _applyCategoryFilter(categoryId);
  }

  Future<void> _reapplyCategoryFilterIfNeeded() async {
    final id = selectedCategoryId.value;
    if (id == kSalesHistoryCategoryAll) {
      filteredSales.clear();
      return;
    }
    await _applyCategoryFilter(id);
  }

  Future<void> _applyCategoryFilter(String categoryId) async {
    if (sales.isEmpty) {
      filteredSales.clear();
      return;
    }
    isCategoryFilterLoading.value = true;
    try {
      final productCats = _productCategoryByProductId();
      final matched = <SaleModel>[];
      for (final sale in sales) {
        final ids = await _categoryIdsForSale(sale.id, productCats);
        if (ids.contains(categoryId)) matched.add(sale);
      }
      filteredSales.assignAll(matched);
    } catch (e) {
      LoggerService.error(
        'HistoryController',
        'Error filtrando por categoría',
        e,
      );
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isCategoryFilterLoading.value = false;
    }
  }

  Map<String, String> _productCategoryByProductId() {
    final map = <String, String>{};
    if (Get.isRegistered<InventoryController>()) {
      for (final p in InventoryController.to.products) {
        map[p.id] = p.categoryId;
      }
    }
    return map;
  }

  Future<Set<String>> _categoryIdsForSale(
    String saleId,
    Map<String, String> productCategoryById,
  ) async {
    final cached = _saleCategoryIdsCache[saleId];
    if (cached != null) return cached;

    final details = await _repository.getSaleDetails(saleId);
    final ids = <String>{};
    for (final line in details) {
      final cid = line.categoryId ?? productCategoryById[line.productId];
      if (cid != null && cid.isNotEmpty) ids.add(cid);
    }
    _saleCategoryIdsCache[saleId] = ids;
    return ids;
  }

  Future<void> loadDetails(SaleModel sale) async {
    LoggerService.info(
      'HistoryController',
      'Cargando detalles de venta: ${sale.id}',
    );
    details.clear();
    paymentSplits.clear();
    try {
      final lines = _repository.getSaleDetails(sale.id);
      final splits = _repository.getSalePaymentSplits(sale.id);
      final results = await Future.wait([lines, splits]);
      details.value = results[0] as List<SaleDetailModel>;
      paymentSplits.value = results[1] as List<PaymentSplit>;
      LoggerService.success(
        'HistoryController',
        'Detalles cargados: ${details.length} ítems, ${paymentSplits.length} tramos (${sale.id})',
      );
    } catch (e) {
      LoggerService.error(
        'HistoryController',
        'Error cargando detalles de venta: ${sale.id}',
        e,
      );
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }

  void clearDetails() {
    details.clear();
    paymentSplits.clear();
  }
}
