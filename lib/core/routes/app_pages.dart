import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/middleware/auth_middleware.dart';
import 'package:punto_frio_donde_angel/modules/inventory/pages/product_form_page.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

abstract class Routes {
  static const INITIAL = '/';
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const HOME = '/home';
  static const INVENTORYPAGE = '/inventory_page';
  static const PRODUCTFORMPAGE = '/product_form_page';
  static const BALANCE_TRANSFER = '/balance_transfer';
  static const BALANCE_TRANSFER_HISTORY = '/balance_transfer_history';

  /// Alta de fiado (deudor + líneas).
  static const DEBT_CREATE = '/debt_create';

  /// Detalle de deuda; parámetro de ruta [debtId].
  static const DEBT_DETAIL = '/debt_detail/:debtId';

  /// Ruta concreta para navegar al detalle de la deuda [debtId].
  static String debtDetailPath(String debtId) => '/debt_detail/$debtId';
}

abstract class AppPages {
  static final pages = [
    GetPage(
      name: Routes.INITIAL,
      page: () => const SizedBox.shrink(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.LOGIN,
      page: () => LoginPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(name: Routes.REGISTER, page: () => RegisterPage()),
    GetPage(
      name: Routes.HOME,
      page: () => HomePage(),
      binding: InventoryBinding(),
    ),

    GetPage(name: Routes.INVENTORYPAGE, page: () => InventoryPage()),
    GetPage(name: Routes.PRODUCTFORMPAGE, page: () => ProductFormPage()),
    GetPage(
      name: Routes.BALANCE_TRANSFER,
      page: () => const BalanceTransferPage(),
      binding: BalanceTransferBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.BALANCE_TRANSFER_HISTORY,
      page: () => const BalanceTransferHistoryPage(),
      binding: BalanceTransferHistoryBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.DEBT_CREATE,
      page: () => const CreateDebtPage(),
      binding: CreateDebtBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.DEBT_DETAIL,
      page: () => const DebtDetailPage(),
      binding: DebtDetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
