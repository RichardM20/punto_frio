import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

/// Controlador del flujo de compras/surtido para aumentar inventario.
class PurchaseController extends GetxController {
  static PurchaseController get to => Get.find<PurchaseController>();
  PurchaseController({required PurchaseRepository repository})
    : _repository = repository;

  final PurchaseRepository _repository;
  FinancialAccountsController get _financial => FinancialAccountsController.to;

  // Lista de items a ingresar al inventario
  final RxList<CartItemModel> purchaseItems = <CartItemModel>[].obs;
  final RxBool isProcessing = false.obs;

  /// Tipo de pago de la compra (`AccountType.value` en Firestore).
  final Rx<AccountType> purchasePaymentMethod = AccountType.cash.obs;

  /// Cuenta desde la que sale el dinero (catálogo en Firestore).
  final Rx<FinancialAccountModel?> selectedPurchaseAccount =
      Rx<FinancialAccountModel?>(null);

  @override
  void onInit() {
    super.onInit();
    ever(_financial.accounts, (_) => _syncSelectedAccount());
    ever(purchasePaymentMethod, (_) => _syncSelectedAccount());
    _syncSelectedAccount();
  }

  void _syncSelectedAccount() {
    final candidates = _financial.accountsOfType(purchasePaymentMethod.value);
    if (candidates.isEmpty) {
      selectedPurchaseAccount.value = null;
      return;
    }
    final current = selectedPurchaseAccount.value;
    if (current != null && candidates.any((a) => a.id == current.id)) {
      return;
    }
    selectedPurchaseAccount.value = candidates.first;
  }

  /// Expuesto para la UI si el usuario elige otra cuenta del mismo tipo.
  void selectPurchaseAccount(FinancialAccountModel? account) {
    selectedPurchaseAccount.value = account;
  }

  /// Agrega un producto al carrito de compra con costo unitario/capturado.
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

  /// Calcula el costo total de los items cargados en la compra.
  int get totalPurchaseCost =>
      purchaseItems.fold(0, (sum, item) => sum + (item.cost ?? 0));

  /// Elimina un ítem del carrito de compra por índice.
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

  /// Confirma la compra y delega la adición de `stockUnits` al repositorio.
  Future<void> confirmPurchase() async {
    if (purchaseItems.isEmpty) {
      LoggerService.warning(
        'PurchaseController',
        'Intento de compra con carrito vacío',
      );
      return;
    }

    final account = selectedPurchaseAccount.value;
    if (account == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'No hay cuenta de este tipo. Crea una en Inventario (panel Cuentas).',
        ),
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
        paymentMethod: purchasePaymentMethod.value.value,
        paymentMethodLabel: purchasePaymentMethod.value.displayName,
        financialAccountId: account.id,
        financialAccountLabel: account.name,
      );
      LoggerService.success(
        'PurchaseController',
        'Compra completada exitosamente, costo total: $totalPurchaseCost',
      );
      purchaseItems.clear();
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
