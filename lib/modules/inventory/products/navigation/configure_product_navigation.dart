import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';

/// Abre **Configurar producto** en alta ([productId] null) o edición.
///
/// El [CreateProductBinding] está declarado en [AppPages] para las rutas
/// [Routes.CONFIGURE_PRODUCT] y [Routes.CONFIGURE_PRODUCT_EDIT].
void openConfigureProductPage({String? productId, ProductModel? product}) {
  if (!AuthorizationService.instance.capabilities.canEditProducts) {
    CustomSnackbar.showFailure(
      const PermissionFailure('Solo el dueño puede editar productos.'),
    );
    return;
  }
  final id = productId ?? product?.id;
  if (id != null && id.isNotEmpty) {
    Get.toNamed(Routes.configureProductEditPath(id), arguments: product ?? id);
    return;
  }
  // Limpia arguments de una edición anterior (GetX puede conservarlos).
  Get.toNamed(Routes.CONFIGURE_PRODUCT, arguments: null);
}
