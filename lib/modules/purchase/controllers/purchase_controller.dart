import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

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

  /// Suma de tramos igual a [totalPurchaseCost] y al menos un tramo.
  bool get purchasePaymentsMatchTotal {
    if (purchasePaymentSplits.isEmpty) return false;
    if (purchasePaymentSplits.length > 2) return false;
    final sum = purchasePaymentSplits.fold<int>(0, (a, s) => a + s.amountCop);
    return sum == totalPurchaseCost;
  }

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

  void addProductToPurchase(
    ProductModel product,
    UnitType type,
    int quantity,
    int cost,
  ) {
    LoggerService.info(
      'PurchaseController',
      'Agregando producto a compra: ${product.name}, cantidad: $quantity, costo: $cost',
    );
    purchaseItems.add(
      CartItemModel(
        product: product,
        unitType: type,
        temperature: Temperature.ambient,
        quantity: quantity,
        cost: cost,
      ),
    );
    LoggerService.success(
      'PurchaseController',
      'Producto agregado a compra: ${product.name}',
    );
  }

  int get totalPurchaseCost =>
      purchaseItems.fold(0, (sum, item) => sum + (item.cost ?? 0));

  void removeItem(int index) {
    final productName = purchaseItems[index].product.name;
    LoggerService.warning(
      'PurchaseController',
      'Removiendo producto de compra: $productName',
    );
    purchaseItems.removeAt(index);
    LoggerService.info(
      'PurchaseController',
      'Producto removido de compra: $productName',
    );
  }

  /// Confirma la compra con 1–2 tramos cuya suma coincide con el costo total.
  Future<void> confirmPurchase() async {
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

    LoggerService.info(
      'PurchaseController',
      'Confirmando compra de ${purchaseItems.length} items, costo total: $totalPurchaseCost',
    );

    try {
      isProcessing.value = true;
      await _repository.savePurchase(
        purchaseItems.toList(),
        paymentSplits: purchasePaymentSplits.toList(),
      );
      LoggerService.success(
        'PurchaseController',
        'Compra completada exitosamente, costo total: $totalPurchaseCost',
      );
      purchaseItems.clear();
      purchasePaymentSplits.clear();
      Get.back();
      CustomSnackbar.showSuccess(
        title: 'Éxito',
        message: 'Inventario actualizado',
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
