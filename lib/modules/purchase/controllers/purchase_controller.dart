import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/modules/financial/financial.dart';

import '../../inventory/controllers/inventory_controller.dart';

/// Controlador del flujo de compras/surtido para aumentar inventario.
///
/// Soporta uno o dos tramos de pago ([purchasePaymentSplits]); en mixto, efectivo + banco.
class PurchaseController extends GetxController {
  static PurchaseController get to => Get.find<PurchaseController>();
  PurchaseController({required PurchaseRepository repository})
    : _repository = repository;

  final PurchaseRepository _repository;

  final RxList<CartItemModel> purchaseItems = <CartItemModel>[].obs;
  final RxBool isProcessing = false.obs;

  /// Tramos desde los que se debita el costo (máx. 2 en UI).
  final RxList<PaymentSplit> purchasePaymentSplits = <PaymentSplit>[].obs;

  /// Por `productId`: `false` evita recalcular `prices` en ese producto al confirmar la compra.
  /// Ausente → `true`. Se depura al quitar todas las líneas de ese producto del carrito.
  final RxMap<String, bool> applyWeightedRetailPricesByProductId =
      <String, bool>{}.obs;

  /// Proveedor obligatorio para confirmar la compra.
  final Rxn<SupplierModel> selectedSupplier = Rxn<SupplierModel>();

  final supplierSearchController = TextEditingController();
  final supplierSearchQuery = ''.obs;
  final supplierSearchFieldEpoch = 0.obs;

  /// Suma de tramos igual a [totalPurchaseCost] y al menos un tramo.
  bool get purchasePaymentsMatchTotal {
    if (purchasePaymentSplits.isEmpty) return false;
    if (purchasePaymentSplits.length > 2) return false;
    final sum = purchasePaymentSplits.fold<int>(0, (a, s) => a + s.amountCop);
    return sum == totalPurchaseCost;
  }

  bool get canConfirmPurchase =>
      purchasePaymentsMatchTotal && selectedSupplier.value != null;

  /// Quita el tramo de pago en [index] si está en rango.
  void removePurchasePaymentSplit(int index) {
    if (index < 0 || index >= purchasePaymentSplits.length) return;
    purchasePaymentSplits.removeAt(index);
  }

  /// Reparte [totalPurchaseCost] en dos partes enteras entre los dos tramos.
  void splitPurchasePaymentsFiftyFifty() {
    if (purchasePaymentSplits.length != 2) return;
    final t = totalPurchaseCost;
    final a = t ~/ 2;
    final b = t - a;
    final s0 = purchasePaymentSplits[0];
    final s1 = purchasePaymentSplits[1];
    purchasePaymentSplits[0] = s0.copyWith(amountCop: a);
    purchasePaymentSplits[1] = s1.copyWith(amountCop: b);
    purchasePaymentSplits.refresh();
  }

  /// Añade línea con [sale_presentations] (cantidad × factor → `stockUnits`).
  void addConfigurableProductToPurchase({
    required ProductModel product,
    required String salePresentationId,
    required String presentationDisplayName,
    required int presentationConversionFactor,
    required int quantity,
    required int costCop,
  }) {
    _addPurchaseLine(
      CartItemModel(
        product: product,
        unitType: UnitType.unit,
        temperature: Temperature.ambient,
        quantity: quantity,
        cost: costCop,
        salePresentationId: salePresentationId,
        presentationDisplayName: presentationDisplayName,
        presentationConversionFactor: presentationConversionFactor,
      ),
    );
  }

  void _addPurchaseLine(CartItemModel line) {
    LoggerService.info(
      'PurchaseController',
      'Agregando a compra: ${line.product.name}, qty ${line.quantity}, '
      'costo ${line.cost}, unidades base ${line.unitsToDeduct}',
    );
    purchaseItems.add(line);
    LoggerService.success(
      'PurchaseController',
      'Producto agregado a compra: ${line.product.name}',
    );
  }

  int get totalPurchaseCost =>
      purchaseItems.fold(0, (sum, item) => sum + (item.cost ?? 0));

  /// Limpia el borrador de compra local al cerrar el modal de resumen.
  ///
  /// Restablece ítems, tramos de pago y preferencias de recálculo de precios por producto.
  void clearPurchaseDraft() {
    purchaseItems.clear();
    purchasePaymentSplits.clear();
    applyWeightedRetailPricesByProductId.clear();
    clearSelectedSupplier();
  }

  void updateSupplierSearchQuery(String query) {
    supplierSearchQuery.value = query.trim();
  }

  void resetSupplierSearch() {
    supplierSearchQuery.value = '';
    supplierSearchController.clear();
    supplierSearchFieldEpoch.value++;
  }

  void selectSupplier(SupplierModel supplier) {
    selectedSupplier.value = supplier;
    resetSupplierSearch();
  }

  void clearSelectedSupplier() {
    selectedSupplier.value = null;
    resetSupplierSearch();
  }

  @override
  void onClose() {
    supplierSearchController.dispose();
    super.onClose();
  }

  /// Define si, al confirmar, este producto debe persistir precios de venta desde el nuevo costo.
  void setApplyWeightedRetailPricesForProduct(String productId, bool value) {
    if (value) {
      applyWeightedRetailPricesByProductId.remove(productId);
    } else {
      applyWeightedRetailPricesByProductId[productId] = false;
    }
    applyWeightedRetailPricesByProductId.refresh();
  }

  void _pruneRetailApplyMapToCartProductIds() {
    final ids = purchaseItems.map((e) => e.product.id).toSet();
    applyWeightedRetailPricesByProductId.removeWhere((k, _) => !ids.contains(k));
    applyWeightedRetailPricesByProductId.refresh();
  }

  /// Vista previa local de costo/precios por producto (misma regla que el servicio de compra).
  ///
  /// Usa [InventoryController.products] para stock y costo actuales; si un id no está en
  /// inventario, cae al [CartItemModel.product] del carrito. Puede desalinearse del
  /// servidor solo si otro cliente cambió el mismo producto al mismo tiempo.
  List<PurchaseWeightedPreviewRow> computeWeightedPurchasePreview() {
    if (purchaseItems.isEmpty) return const [];
    final agg = Get.find<StockMovementService>()
        .aggregatePurchaseLineTotalsByProduct(purchaseItems.toList());
    final byId = <String, ProductModel>{};
    for (final p in InventoryController.to.products) {
      byId[p.id] = p;
    }
    for (final item in purchaseItems) {
      byId.putIfAbsent(item.product.id, () => item.product);
    }
    return buildWeightedPurchasePreview(
      aggregated: agg,
      productById: byId,
      applyRetailPricesByProductId:
          Map<String, bool>.from(applyWeightedRetailPricesByProductId),
      minCostDeltaForRetailPrices:
          kWeightedAverageMinCostPerBoxDeltaCopForRetailPrices,
    );
  }

  /// Reemplaza la línea del carrito en [index].
  void updatePurchaseLineAt(int index, CartItemModel line) {
    if (index < 0 || index >= purchaseItems.length) return;
    purchaseItems[index] = line;
    purchaseItems.refresh();
    _pruneRetailApplyMapToCartProductIds();
  }

  /// Elimina la línea del carrito en [index].
  void removeItem(int index) {
    final productName = purchaseItems[index].product.name;
    LoggerService.warning(
      'PurchaseController',
      'Removiendo producto de compra: $productName',
    );
    purchaseItems.removeAt(index);
    _pruneRetailApplyMapToCartProductIds();
    LoggerService.info(
      'PurchaseController',
      'Producto removido de compra: $productName',
    );
  }

  /// Confirma la compra con 1–2 tramos cuya suma coincide con el costo total.
  ///
  /// Tras el éxito, el snackbar resume precios recalculados y/o solo costo por caja
  /// (`RegisterPurchaseResult`).
  Future<void> confirmPurchase() async {
    if (!requireValidCashShiftForSaleLikeOperation(
      actionLabel: 'registrar compras',
    )) {
      return;
    }
    if (purchaseItems.isEmpty) {
      LoggerService.warning(
        'PurchaseController',
        'Intento de compra con carrito vacío',
      );
      return;
    }

    if (purchasePaymentSplits.isEmpty) {
      CustomSnackbar.showError(
        title: 'Método de pago',
        message: 'Agrega al menos un método de pago con su monto.',
      );
      return;
    }

    if (purchasePaymentSplits.length > 2) {
      CustomSnackbar.showError(
        title: 'Métodos de pago',
        message: 'Solo se permiten hasta dos métodos por compra.',
      );
      return;
    }

    if (!purchasePaymentsMatchTotal) {
      CustomSnackbar.showError(
        title: 'Montos',
        message:
            'La suma de los pagos debe coincidir con el total de la compra (${totalPurchaseCost.toCOP}).',
      );
      return;
    }

    final supplier = selectedSupplier.value;
    if (supplier == null) {
      CustomSnackbar.showError(
        title: 'Proveedor',
        message: 'Selecciona el proveedor de esta compra.',
      );
      return;
    }

    LoggerService.info(
      'PurchaseController',
      'Confirmando compra de ${purchaseItems.length} items, costo total: $totalPurchaseCost',
    );

    try {
      isProcessing.value = true;
      validatePaymentSplitsForCashShiftRouting(
        splits: purchasePaymentSplits.toList(),
        operation: CashShiftRoutingOperation.outboundPayment,
        catalog: FinancialAccountsController.to.accounts,
        routing: activeCashShiftRoutingContextOrNull(),
      );
      final agg = Get.find<StockMovementService>()
          .aggregatePurchaseLineTotalsByProduct(purchaseItems.toList());
      final retailFlags = <String, bool>{};
      for (final id in agg.keys) {
        final on = applyWeightedRetailPricesByProductId[id] ?? true;
        if (!on) retailFlags[id] = false;
      }
      final result = await _repository.savePurchase(
        purchaseItems.toList(),
        paymentSplits: purchasePaymentSplits.toList(),
        supplierId: supplier.id,
        supplierName: supplier.name,
        applyWeightedRetailPricesByProductId: retailFlags,
        shiftId: activeCashShiftIdOrNull(),
      );
      LoggerService.success(
        'PurchaseController',
        'Compra completada exitosamente, costo total: $totalPurchaseCost',
      );
      clearPurchaseDraft();
      Get.back();
      final priceNames = result.recalculatedPriceProductNames;
      final costOnlyNames = result.updatedWeightedCostOnlyProductNames;
      final parts = <String>[];
      if (priceNames.isNotEmpty) {
        parts.add(
          'Precios de venta actualizados (nuevo costo): ${priceNames.join(', ')}.',
        );
      }
      if (costOnlyNames.isNotEmpty) {
        parts.add(
          'Costo por caja actualizado sin cambiar precios: ${costOnlyNames.join(', ')}.',
        );
      }
      final extra = parts.isEmpty ? '' : '\n\n${parts.join('\n')}';
      CustomSnackbar.showSuccess(
        title: 'Éxito',
        message: 'Inventario actualizado.$extra',
      );
    } catch (e) {
      LoggerService.error(
        'PurchaseController',
        'Error en confirmación de compra',
        e,
      );
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isProcessing.value = false;
    }
  }
}
