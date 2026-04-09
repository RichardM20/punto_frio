import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/home/controllers/financial_accounts_controller.dart';

/// Controlador del flujo de ventas y gestión del carrito actual.
class SalesController extends GetxController {
  SalesController({required SalesRepository repository})
    : _repository = repository;

  final SalesRepository _repository;
  FinancialAccountsController get _financial =>
      Get.find<FinancialAccountsController>();

  // El "Carrito" de la venta actual
  // Usamos un mapa para manejar: Producto -> Cantidad

  // Selección de temperatura y presentación para la venta actual
  final selectedTemp = Rx<Temperature>(Temperature.cold); // 'fria' o 'clima'
  final selectedType = Rx<UnitType>(UnitType.unit); // 'unit', 'sixpack', 'box'

  // Ahora el carrito es una lista de items configurados
  final RxList<CartItemModel> cart = <CartItemModel>[].obs;
  final RxInt discountAmount = 0.obs;
  final TextEditingController discountController = TextEditingController();

  final RxBool isProcessing = false.obs;

  final Rx<AccountType> salePaymentMethod = AccountType.cash.obs;
  final Rx<FinancialAccountModel?> selectedSaleAccount =
      Rx<FinancialAccountModel?>(null);

  @override
  void onInit() {
    super.onInit();
    ever(_financial.accounts, (_) => _syncSaleAccount());
    ever(salePaymentMethod, (_) => _syncSaleAccount());
    _syncSaleAccount();
  }

  void _syncSaleAccount() {
    final candidates = _financial.accountsOfType(salePaymentMethod.value);
    if (candidates.isEmpty) {
      selectedSaleAccount.value = null;
      return;
    }
    final current = selectedSaleAccount.value;
    if (current != null && candidates.any((a) => a.id == current.id)) {
      return;
    }
    selectedSaleAccount.value = candidates.first;
  }

  void selectSaleAccount(FinancialAccountModel? account) {
    selectedSaleAccount.value = account;
  }

  /// Agrega un producto al carrito con la configuración actual de los chips
  /// (o la configuración por defecto)
  void addToCart({
    required ProductModel product,
    required UnitType type,
    required Temperature temp,
  }) {
    LoggerService.info(
      'SalesController',
      'Agregando al carrito: ${product.name} (${type.value}, ${temp.value})',
    );
    // Buscamos si ya existe ese mismo producto con ESA MISMA configuración
    final index = cart.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.unitType == type &&
          item.temperature == temp,
    );

    if (index != -1) {
      cart[index].quantity += 1;
      cart.refresh(); // Notificamos a GetX del cambio interno
      LoggerService.info(
        'SalesController',
        'Cantidad incrementada: ${product.name} ahora tiene ${cart[index].quantity}',
      );
    } else {
      cart.add(
        CartItemModel(product: product, unitType: type, temperature: temp),
      );
      LoggerService.success(
        'SalesController',
        'Producto agregado al carrito: ${product.name}',
      );
    }
    _capDiscountToSubtotal();
  }

  /// Remueve una unidad o elimina el item si llega a cero
  void decreaseQuantity(int index) {
    LoggerService.info(
      'SalesController',
      'Reduciendo cantidad del item en índice $index',
    );
    if (cart[index].quantity > 1) {
      cart[index].quantity -= 1;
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

  /// Subtotal antes de descuento.
  int get subtotalBeforeDiscount =>
      cart.fold(0, (sum, item) => sum + item.subtotal);

  /// Mantiene compatibilidad con widgets existentes.
  int get totalSales => total;

  /// Descuento efectivo acotado al subtotal.
  int get effectiveDiscount {
    final subtotal = subtotalBeforeDiscount;
    if (subtotal <= 0) return 0;
    final discount = discountAmount.value;
    if (discount < 0) return 0;
    return discount > subtotal ? subtotal : discount;
  }

  /// Total final a cobrar.
  int get total => subtotalBeforeDiscount - effectiveDiscount;

  /// Actualiza el descuento desde la UI en COP.
  void updateDiscount(String rawValue) {
    final normalized = rawValue.replaceAll(RegExp(r'[^0-9]'), '');
    final parsed = int.tryParse(normalized) ?? 0;
    discountAmount.value = parsed;
    _capDiscountToSubtotal();
    _syncDiscountInput();
  }

  /// Limpia borrador de venta.
  void clearSaleDraft() {
    cart.clear();
    discountAmount.value = 0;
    discountController.clear();
  }

  void _capDiscountToSubtotal() {
    final subtotal = subtotalBeforeDiscount;
    if (discountAmount.value > subtotal) {
      discountAmount.value = subtotal;
    }
  }

  void _syncDiscountInput() {
    final expected = discountAmount.value == 0
        ? ''
        : discountAmount.value.toString();
    if (discountController.text != expected) {
      discountController.value = TextEditingValue(
        text: expected,
        selection: TextSelection.collapsed(offset: expected.length),
      );
    }
  }

  /// Confirma la venta y delega el ajuste de stock en el repositorio.
  ///
  /// La deducción real de inventario ocurre en `saveSale` usando
  /// `unitsToDeduct` por item (unidades individuales de `stockUnits`).
  Future<void> confirmSale() async {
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

    final account = selectedSaleAccount.value;
    if (account == null) {
      CustomSnackbar.showError(
        title: 'Cuenta requerida',
        message:
            'No hay cuenta de ${salePaymentMethod.value.displayName}. Créala en Inventario (panel Cuentas).',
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

      await _repository.saveSale(
        cart,
        subtotalBeforeDiscount: subtotalBeforeDiscount,
        discountAmount: effectiveDiscount,
        total: totalSales,
        paymentMethod: salePaymentMethod.value.value,
        paymentMethodLabel: salePaymentMethod.value.displayName,
        financialAccountId: account.id,
        financialAccountName: account.name,
      );

      LoggerService.success(
        'SalesController',
        'Venta completada exitosamente, total: $totalSales',
      );
      CustomSnackbar.showSuccess(
        title: 'Venta Exitosa',
        message: 'Inventario actualizado',
      );
      clearSaleDraft();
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

  @override
  void onClose() {
    discountController.dispose();
    super.onClose();
  }
}
