import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/pages/product_form_page.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';
part './app_routes.dart';

abstract class AppPages {
  static final pages = [
    GetPage(
      name: Routes.HOME,
      page: () => HomePage(),
      binding: InventoryBinding(),
    ),

    GetPage(name: Routes.INVENTORYPAGE, page: () => InventoryPage()),
    GetPage(name: Routes.PRODUCTFORMPAGE, page: () => ProductFormPage()),
  ];
}
