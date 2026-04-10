import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

/// Controlador del flujo de ventas y gestión del carrito actual.
class SalesController extends GetxController {
  /// Instancia registrada en GetX (tras el binding de ventas).
  static SalesController get to => Get.find<SalesController>();

  SalesController({required SalesRepository repository})
    : _repository = repository;

  /// Persistencia de ventas y descuento de [ProductModel.stockUnits] vía capa de datos.
  final SalesRepository _repository;

  /// Acceso al catálogo de cuentas para sincronizar [selectedSaleAccount].
  FinancialAccountsController get _financial => FinancialAccountsController.to;

  /// Temperatura elegida en la UI para la siguiente línea que se agrega al carrito (fría / clima).
  final selectedTemp = Rx<Temperature>(Temperature.cold);

  /// Presentación elegida en la UI para la siguiente línea (unidad, sixpack, caja).
  final selectedType = Rx<UnitType>(UnitType.unit);

  /// Líneas del carrito actual; cada [CartItemModel] lleva producto, cantidad, tipo y temperatura.
  final RxList<CartItemModel> cart = <CartItemModel>[].obs;

  /// Descuento global de la venta en COP (antes de acotar en [effectiveDiscount]).
  final RxInt discountAmount = 0.obs;

  /// Campo de texto del descuento; se sincroniza con [discountAmount] en [updateDiscount].
  final TextEditingController discountController = TextEditingController();

  /// `true` mientras [confirmSale] ejecuta la escritura en el repositorio.
  final RxBool isProcessing = false.obs;

  /// Medio de pago de la venta (efectivo, transferencia, etc.); filtra cuentas elegibles.
  final Rx<AccountType> salePaymentMethod = AccountType.cash.obs;

  /// Cuenta financiera donde se imputa el ingreso; debe ser del tipo [salePaymentMethod].
  final Rx<FinancialAccountModel?> selectedSaleAccount =
      Rx<FinancialAccountModel?>(null);

  /// Registra listeners para mantener la cuenta de cobro alineada con el método
  /// de pago y el catálogo de cuentas financieras.
  @override
  void onInit() {
    super.onInit();
    ever(_financial.accounts, (_) => _syncSaleAccount());
    ever(salePaymentMethod, (_) => _syncSaleAccount());
    _syncSaleAccount();
  }

  /// Si la cuenta seleccionada no existe o no coincide con el tipo de pago,
  /// asigna la primera cuenta disponible de ese tipo (o `null` si no hay ninguna).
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

  /// Fija manualmente la cuenta donde se registrará el ingreso de la venta.
  void selectSaleAccount(FinancialAccountModel? account) {
    selectedSaleAccount.value = account;
  }

  /// Agrega un producto al carrito con la [type] y [temp] indicadas.
  ///
  /// Si ya hay una línea con el mismo producto, misma presentación y misma
  /// temperatura, incrementa su cantidad; si no, crea un nuevo [CartItemModel].
  /// No modifica el inventario hasta [confirmSale].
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

  /// Resta una unidad al ítem en [index] o lo elimina del carrito si queda en cero.
  ///
  /// Solo afecta el borrador local; el stock no cambia hasta confirmar la venta.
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

  /// Parsea texto de la UI (solo dígitos), actualiza [discountAmount] y acota al subtotal.
  void updateDiscount(String rawValue) {
    final normalized = rawValue.replaceAll(RegExp(r'[^0-9]'), '');
    final parsed = int.tryParse(normalized) ?? 0;
    discountAmount.value = parsed;
    _capDiscountToSubtotal();
    _syncDiscountInput();
  }

  /// Vacía el carrito, el descuento y el campo de texto del descuento.
  void clearSaleDraft() {
    cart.clear();
    discountAmount.value = 0;
    discountController.clear();
  }

  /// Evita que [discountAmount] supere el subtotal actual del carrito.
  void _capDiscountToSubtotal() {
    final subtotal = subtotalBeforeDiscount;
    if (discountAmount.value > subtotal) {
      discountAmount.value = subtotal;
    }
  }

  /// Alinea el texto de [discountController] con [discountAmount] sin disparar bucles.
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

  /// Persiste la venta y delega al repositorio el descuento de inventario.
  ///
  /// Valida carrito no vacío y cuenta financiera según [salePaymentMethod].
  /// La deducción en Firestore se hace en [SalesRepository.saveSale]: por cada
  /// línea se calculan unidades individuales a restar (`unitsToDeduct`, según
  /// presentación: unidad, sixpack ×6, caja ×24) sobre [ProductModel.stockUnits].
  /// Ante éxito limpia el borrador con [clearSaleDraft].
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

  /// Libera [discountController] antes de destruir el controlador.
  @override
  void onClose() {
    discountController.dispose();
    super.onClose();
  }
}
