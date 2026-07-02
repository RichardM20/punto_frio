import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/modules/financial/financial.dart';
import 'package:punto_frio_donde_angel/modules/inventory/controllers/inventory_controller.dart';
import 'package:punto_frio_donde_angel/modules/sales/utils/sale_product_lookup_options.dart';
import 'package:punto_frio_donde_angel/modules/sales/utils/sales_cash_change.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/add_sale_line_sheet.dart';

/// Controlador del flujo de ventas y gestión del carrito actual.
///
/// Soporta **uno o dos** tramos de cobro ([salePaymentSplits]): pago simple o mixto
/// (efectivo + banco). Debe haber al menos un tramo antes de [confirmSale] (sin exigir
/// que la suma iguale [total], p. ej. si el descuento cambia después de cargar montos).
class SalesController extends GetxController {
  /// Instancia registrada en GetX (tras el binding de ventas).
  static SalesController get to => Get.find<SalesController>();

  SalesController({
    required SalesRepository repository,
    required SalesShortcutRepository shortcutRepository,
  }) : _repository = repository,
       _shortcutRepository = shortcutRepository;

  /// Persistencia de ventas y descuento de [ProductModel.stockUnits] vía capa de datos.
  final SalesRepository _repository;

  /// Atajos de venta (top semanal y recientes de hoy), local-first.
  final SalesShortcutRepository _shortcutRepository;

  /// Temperatura elegida en la UI para la siguiente línea que se agrega al carrito (fría / clima).
  final selectedTemp = Rx<Temperature>(Temperature.cold);

  /// Líneas del carrito actual; cada [CartItemModel] lleva producto, cantidad, tipo y temperatura.
  final RxList<CartItemModel> cart = <CartItemModel>[].obs;

  /// Descuento global de la venta en COP (antes de acotar en [effectiveDiscount]).
  final RxInt discountAmount = 0.obs;

  /// Campo de texto del descuento; se sincroniza con [discountAmount] en [updateDiscount].
  final TextEditingController discountController = TextEditingController();

  /// Monto que el cliente entregó (COP); solo UI para calcular vuelto informativo.
  final RxInt amountPaidCop = 0.obs;

  /// Campo «Pagó con»; no se persiste en [confirmSale].
  final TextEditingController amountPaidController = TextEditingController();

  /// Texto de búsqueda activo para filtrar productos por nombre en ventas.
  final RxString productSearchQuery = ''.obs;

  /// Incrementa al vaciar el buscador; fuerza recrear [SalesProductSearchDropfield]
  /// y el estado interno de [RawAutocomplete] (`_selection` + texto anterior).
  final RxInt saleSearchFieldEpoch = 0.obs;

  /// `true` mientras [confirmSale] ejecuta la escritura en el repositorio.
  final RxBool isProcessing = false.obs;

  /// Tramos de cobro (máx. 2 en UI); vacío hasta que el usuario usa «Agregar método de pago».
  final RxList<PaymentSplit> salePaymentSplits = <PaymentSplit>[].obs;

  /// Día contable de la venta (hora local, sin hora de reloj); por defecto hoy. Se combina con
  /// la hora actual al persistir en [confirmSale] para conservar orden dentro del día.
  final Rx<DateTime> saleBusinessDate = Rx<DateTime>(_dateOnlyLocal(DateTime.now()));

  /// Top 5 productos/presentaciones más vendidos en la semana actual.
  final RxList<SaleShortcutEntry> weeklyTopShortcuts = <SaleShortcutEntry>[].obs;

  /// Últimos vendidos hoy (carrito vacío).
  final RxList<SaleShortcutEntry> todayRecentShortcuts = <SaleShortcutEntry>[].obs;

  /// `true` mientras se cargan atajos al abrir ventas.
  final RxBool isLoadingShortcuts = false.obs;

  /// Origen de los atajos mostrados (local, remoto, calculado).
  final Rx<SalesShortcutSource> shortcutsSource = SalesShortcutSource.empty.obs;

  /// Hay al menos un tramo de cobro y como máximo dos (no se exige suma = [total]).
  bool get salePaymentsMatchTotal {
    if (salePaymentSplits.isEmpty) return false;
    if (salePaymentSplits.length > 2) return false;
    return true;
  }

  static DateTime _dateOnlyLocal(DateTime d) =>
      DateTime(d.year, d.month, d.day);

  @override
  void onInit() {
    super.onInit();
    loadSaleShortcuts();
  }

  /// Carga atajos desde cache local, respaldo remoto o historial de ventas.
  Future<void> loadSaleShortcuts() async {
    if (isLoadingShortcuts.value) return;
    isLoadingShortcuts.value = true;
    try {
      final result = await _shortcutRepository.loadShortcuts();
      final products = _inventoryProductsOrEmpty();
      weeklyTopShortcuts.assignAll(
        filterValidSaleShortcuts(
          shortcuts: result.weeklyTop,
          products: products,
        ).take(salesShortcutWeeklyDisplayLimit),
      );
      todayRecentShortcuts.assignAll(
        filterValidSaleShortcuts(
          shortcuts: result.todayRecent,
          products: products,
        ).take(salesShortcutRecentDisplayLimit),
      );
      shortcutsSource.value = result.source;
    } catch (e) {
      LoggerService.warning(
        'SalesController',
        'No se pudieron cargar atajos de venta: $e',
      );
      weeklyTopShortcuts.clear();
      todayRecentShortcuts.clear();
      shortcutsSource.value = SalesShortcutSource.empty;
    } finally {
      isLoadingShortcuts.value = false;
    }
  }

  List<ProductModel> _inventoryProductsOrEmpty() {
    if (!Get.isRegistered<InventoryController>()) return const [];
    return InventoryController.to.products.toList();
  }

  /// Agrega al carrito desde un chip de atajo (top semanal o reciente).
  void openSaleLineForShortcut(SaleShortcutEntry shortcut) {
    final products = _inventoryProductsOrEmpty();
    final product = products.firstWhereOrNull((p) => p.id == shortcut.productId);
    if (product == null) {
      CustomSnackbar.showError(
        title: 'Producto no disponible',
        message: 'El producto ya no está en inventario.',
      );
      loadSaleShortcuts();
      return;
    }

    resetProductSearch();
    selectedTemp.value = shortcut.temperatureEnum;

    final presId = shortcut.salePresentationId.trim();
    if (presId.isEmpty) {
      CustomSnackbar.showError(
        title: 'Atajo no disponible',
        message: 'Este atajo ya no es válido. Se actualizará la lista.',
      );
      loadSaleShortcuts();
      return;
    }

    if (tryQuickAddSaleLineToCart(
      product,
      preselectedPresentationId: presId,
      preselectedTemperature: shortcut.temperatureEnum,
    )) {
      return;
    }
    openAddSaleLineSheet(
      product,
      preselectedPresentationId: presId,
      preselectedTemperature: shortcut.temperatureEnum,
    );
  }

  /// [saleBusinessDate] + hora local actual (misma semántica que `sales.date` con servidor).
  DateTime get _saleRecordedAtForPersistence {
    final d = saleBusinessDate.value;
    final now = DateTime.now();
    return DateTime(
      d.year,
      d.month,
      d.day,
      now.hour,
      now.minute,
      now.second,
      now.millisecond,
      now.microsecond,
    );
  }

  /// Abre el selector de día; no permite fechas futuras (mismo criterio que filtros históricos).
  Future<void> pickSaleBusinessDate(BuildContext context) async {
    final picked = await pickCalendarDayForFilter(
      context,
      initialDate: saleBusinessDate.value,
    );
    if (picked != null) {
      saleBusinessDate.value = picked;
    }
  }

  /// Quita un tramo del resumen (vuelve a mostrar «Agregar método de pago» si queda &lt; 2).
  void removeSalePaymentSplit(int index) {
    if (index < 0 || index >= salePaymentSplits.length) return;
    salePaymentSplits.removeAt(index);
  }

  /// Reparte el [total] actual 50/50 (enteros) entre los dos tramos existentes.
  void splitSalePaymentsFiftyFifty() {
    if (salePaymentSplits.length != 2) return;
    final t = total;
    final a = t ~/ 2;
    final b = t - a;
    final s0 = salePaymentSplits[0];
    final s1 = salePaymentSplits[1];
    salePaymentSplits[0] = s0.copyWith(amountCop: a);
    salePaymentSplits[1] = s1.copyWith(amountCop: b);
    salePaymentSplits.refresh();
  }

  /// Agrega un producto al carrito con la [type] y [temp] indicadas.
  ///
  /// Si ya hay una línea con el mismo producto, misma presentación y misma
  /// temperatura, incrementa su cantidad; si no, crea un nuevo [CartItemModel].
  /// No modifica el inventario hasta [confirmSale].
  void addToCart({
    required ProductModel product,
    UnitType? type,
    Temperature? temp,
    String? salePresentationId,
    String? presentationDisplayName,
    int? presentationConversionFactor,
    int? unitPriceCop,
  }) {
    final isConfigurable = salePresentationId != null &&
        salePresentationId.isNotEmpty &&
        unitPriceCop != null &&
        presentationConversionFactor != null;

    if (!isConfigurable && (type == null || temp == null)) {
      LoggerService.warning(
        'SalesController',
        'addToCart legacy requiere type y temp',
      );
      return;
    }

    final resolvedTemp = temp ?? defaultTemperatureForSale(product);
    final resolvedType = type ?? UnitType.unit;

    LoggerService.info(
      'SalesController',
      isConfigurable
          ? 'Agregando al carrito: ${product.name} ($presentationDisplayName, ${resolvedTemp.value})'
          : 'Agregando al carrito: ${product.name} (${resolvedType.value}, ${resolvedTemp.value})',
    );
    final index = cart.indexWhere(
      (item) => item.matchesCartLine(
        productId: product.id,
        temp: resolvedTemp,
        type: resolvedType,
        presentationId: salePresentationId,
      ),
    );

    if (index != -1) {
      cart[index].quantity += 1;
      cart.refresh();
      LoggerService.info(
        'SalesController',
        'Cantidad incrementada: ${product.name} ahora tiene ${cart[index].quantity}',
      );
    } else {
      cart.add(
        CartItemModel(
          product: product,
          unitType: resolvedType,
          temperature: resolvedTemp,
          salePresentationId: salePresentationId,
          presentationDisplayName: presentationDisplayName,
          presentationConversionFactor: presentationConversionFactor,
          unitPriceCop: unitPriceCop,
        ),
      );
      LoggerService.success(
        'SalesController',
        'Producto agregado al carrito: ${product.name}',
      );
    }
    _capDiscountToSubtotal();
  }

  /// Asigna cantidad manual en el resumen (mín. 1).
  void setCartLineQuantity(int index, int value) {
    if (index < 0 || index >= cart.length) return;
    final qty = value < 1 ? 1 : value;
    cart[index].quantity = qty;
    cart.refresh();
    _capDiscountToSubtotal();
  }

  /// Parsea texto del campo cantidad en el resumen.
  void updateCartLineQuantityFromInput(int index, String raw) {
    final parsed = int.tryParse(raw.trim());
    if (parsed == null || parsed < 1) return;
    setCartLineQuantity(index, parsed);
  }

  /// Suma [cartQuantityStep] a la línea en [index] (misma configuración).
  void increaseCartLineQuantity(int index) {
    if (index < 0 || index >= cart.length) return;
    final item = cart[index];
    final step = cartQuantityStep(item);
    setCartLineQuantity(index, item.quantity + step);
  }

  /// Resta una unidad al ítem en [index] o lo elimina del carrito si queda en cero.
  void decreaseQuantity(int index) {
    LoggerService.info(
      'SalesController',
      'Reduciendo cantidad del item en índice $index',
    );
    final item = cart[index];
    final step = cartQuantityStep(item);
    if (item.quantity > step) {
      cart[index].quantity -= step;
      cart.refresh();
      LoggerService.info(
        'SalesController',
        'Cantidad reducida, ahora tiene ${cart[index].quantity}',
      );
    } else {
      final productName = cart[index].product.name;
      cart.removeAt(index);
      LoggerService.warning(
        'SalesController',
        'Producto removido del carrito: $productName',
      );
    }
    _capDiscountToSubtotal();
  }

  /// Suma de subtotales de cada línea del carrito (precio × cantidad × multiplicador
  /// de presentación), sin aplicar descuento.
  int get subtotalBeforeDiscount =>
      cart.fold(0, (sum, item) => sum + item.subtotal);

  /// Alias de [total] para compatibilidad con widgets que nombran el monto así.
  int get totalSales => total;

  /// Valor del descuento en COP listo para aplicar: no negativo y como máximo el subtotal.
  int get effectiveDiscount {
    final subtotal = subtotalBeforeDiscount;
    if (subtotal <= 0) return 0;
    final discount = discountAmount.value;
    if (discount < 0) return 0;
    return discount > subtotal ? subtotal : discount;
  }

  /// Monto final a cobrar: [subtotalBeforeDiscount] menos [effectiveDiscount].
  int get total => subtotalBeforeDiscount - effectiveDiscount;

  /// Vuelto o faltante según [amountPaidCop] y [total]; no afecta persistencia.
  SalesCashChangeHint get cashChangeHint => salesCashChangeHint(
    amountPaidCop: amountPaidCop.value,
    totalDueCop: total,
  );

  /// Parsea «Pagó con» y actualiza [amountPaidCop] (solo informativo).
  void updateAmountPaid(String rawValue) {
    amountPaidCop.value = extractNumbersOnly(rawValue) ?? 0;
  }

  /// Actualiza el texto de búsqueda para ubicar productos en la grilla de ventas.
  void updateProductSearchQuery(String query) {
    productSearchQuery.value = query.trim().toLowerCase();
  }

  /// Vacía el buscador de productos en ventas (campo compartido + query reactivo).
  void resetProductSearch() {
    productSearchQuery.value = '';
    if (Get.isRegistered<InventoryController>()) {
      InventoryController.to.productSearchController.clear();
    }
    // Post-frame: recrear el dropfield sin interrumpir el callback de RawAutocomplete.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      saleSearchFieldEpoch.value++;
    });
  }

  /// Filtra y ordena alfabéticamente (A-Z) los [source] para la UI de ventas.
  List<ProductModel> filterProductsForSale(List<ProductModel> source) {
    final query = productSearchQuery.value;
    final filtered = query.isEmpty
        ? source
        : source.where((p) => p.name.toLowerCase().contains(query)).toList();
    filtered.sort(
      (a, b) =>
          a.name.trim().toLowerCase().compareTo(b.name.trim().toLowerCase()),
    );
    return filtered;
  }

  /// Resuelve producto + presentación por código de barras en memoria.
  PresentationBarcodeMatch? resolvePresentationByBarcode(
    List<ProductModel> products,
    String code,
  ) {
    return findPresentationByBarcode(products, code);
  }

  /// @deprecated Use [resolvePresentationByBarcode].
  ProductModel? resolveProductByBarcode(List<ProductModel> products, String code) {
    return resolvePresentationByBarcode(products, code)?.product;
  }

  /// Abre línea de venta desde opción del buscador (nombre o barcode de presentación).
  void openSaleLineForLookupOption(SaleProductLookupOption option) {
    resetProductSearch();
    final presentationId = option.presentationId?.trim();
    if (presentationId != null && presentationId.isNotEmpty) {
      if (tryQuickAddSaleLineToCart(
        option.product,
        preselectedPresentationId: presentationId,
      )) {
        return;
      }
      openAddSaleLineSheet(
        option.product,
        preselectedPresentationId: presentationId,
      );
      return;
    }
    openSaleLineForProductOrNotify(option.product);
  }

  /// Abre línea desde match de escáner; snackbar si no hay coincidencia.
  void openSaleLineForBarcodeMatch(PresentationBarcodeMatch? match) {
    if (match == null) {
      CustomSnackbar.showError(
        title: 'Producto no encontrado',
        message: 'No hay presentación con ese código de barras.',
      );
      return;
    }
    openSaleLineForLookupOption(
      saleProductLookupOptionFromBarcodeMatch(match),
    );
  }

  /// Abre el sheet de línea si hay producto; si no, snackbar.
  void openSaleLineForProductOrNotify(ProductModel? product) {
    if (product == null) {
      CustomSnackbar.showError(
        title: 'Producto no encontrado',
        message: 'No hay producto con ese código o nombre.',
      );
      return;
    }
    openAddSaleLineSheet(product);
  }

  /// Parsea texto de la UI (solo dígitos), actualiza [discountAmount] y acota al subtotal.
  void updateDiscount(String rawValue) {
    final parsed = extractNumbersOnly(rawValue) ?? 0;
    discountAmount.value = parsed;
    _capDiscountToSubtotal();
    _syncDiscountInput();
  }

  /// Vacía el carrito, tramos de pago, descuento, «Pagó con» y campos de texto.
  void clearSaleDraft() {
    cart.clear();
    salePaymentSplits.clear();
    discountAmount.value = 0;
    discountController.clear();
    amountPaidCop.value = 0;
    amountPaidController.clear();
    saleBusinessDate.value = _dateOnlyLocal(DateTime.now());
  }

  void _capDiscountToSubtotal() {
    final subtotal = subtotalBeforeDiscount;
    if (discountAmount.value > subtotal) {
      discountAmount.value = subtotal;
      _syncDiscountInput();
    }
  }

  void _syncDiscountInput() {
    final v = discountAmount.value;
    final fromField = extractNumbersOnly(discountController.text) ?? 0;
    if (fromField == v) return;
    final expected = v == 0 ? '' : v.toString();
    discountController.value = TextEditingValue(
      text: expected,
      selection: TextSelection.collapsed(offset: expected.length),
    );
  }

  /// Persiste la venta y delega al repositorio el descuento de inventario.
  ///
  /// Exige [salePaymentSplits] no vacío y como máximo 2 tramos (mixto = efectivo+banco).
  /// La deducción en Firestore está en [SalesRepository.saveSale].
  Future<void> confirmSale() async {
    if (!requireValidCashShiftForSaleLikeOperation()) return;
    if (cart.isEmpty) {
      LoggerService.warning(
        'SalesController',
        'Intento de venta con carrito vacío',
      );
      CustomSnackbar.showError(
        title: 'Carrito vacío',
        message: 'Agrega productos',
      );
      return;
    }

    if (salePaymentSplits.isEmpty) {
      CustomSnackbar.showError(
        title: 'Método de pago',
        message: 'Agrega al menos un método de pago con su monto.',
      );
      return;
    }

    if (salePaymentSplits.length > 2) {
      CustomSnackbar.showError(
        title: 'Métodos de pago',
        message: 'Solo se permiten hasta dos métodos por venta.',
      );
      return;
    }

    LoggerService.info(
      'SalesController',
      'Confirmando venta de ${cart.length} items, total: $totalSales',
    );
    try {
      isProcessing.value = true;
      _capDiscountToSubtotal();

      validatePaymentSplitsForActiveShiftRouting(
        splits: salePaymentSplits.toList(),
        operation: CashShiftRoutingOperation.inboundCollection,
        catalog: FinancialAccountsController.to.accounts,
      );

      await _repository.saveSale(
        cart.toList(),
        subtotalBeforeDiscount: subtotalBeforeDiscount,
        discountAmount: effectiveDiscount,
        total: totalSales,
        paymentSplits: salePaymentSplits.toList(),
        saleRecordedAt: _saleRecordedAtForPersistence,
        shiftId: activeCashShiftIdOrNull(),
      );

      final soldAt = _saleRecordedAtForPersistence;
      final cartSnapshot = cart.toList();
      unawaited(
        _shortcutRepository
            .recordSaleSignals(
              signals: saleShortcutSignalsFromCart(cartSnapshot, soldAt),
              soldAt: soldAt,
            )
            .then((_) => loadSaleShortcuts()),
      );

      LoggerService.success(
        'SalesController',
        'Venta completada exitosamente, total: $totalSales',
      );
      SchedulerBinding.instance.addPostFrameCallback((_) {
        CustomSnackbar.showSuccess(
          title: 'Venta Exitosa',
          message: 'Inventario actualizado',
        );
        clearSaleDraft();
      });
    } catch (e) {
      LoggerService.error(
        'SalesController',
        'Error en confirmación de venta',
        e,
      );
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isProcessing.value = false;
    }
  }

  /// Libera controladores de texto al destruir el controlador.
  @override
  void onClose() {
    discountController.dispose();
    amountPaidController.dispose();
    super.onClose();
  }
}
