import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/bindings.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/purchase/controllers/purchase_controller.dart';
import 'package:punto_frio_donde_angel/modules/supplier/supplier.dart';

/// Abre alta de proveedor desde compra y selecciona el creado en el borrador.
Future<void> openCreateSupplierSheetForPurchase() async {
  CreateSupplierBinding().dependencies();

  final saved = await Get.bottomSheet<bool>(
    const CreateSupplierPage(),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
  if (saved != true) return;

  final controller = PurchaseController.to;
  final createdId = CreateSupplierController.to.lastCreatedSupplierId;
  if (createdId == null || createdId.trim().isEmpty) return;

  final repo = Get.find<OperationalExpenseRepository>();
  final supplier = await repo.getSupplier(createdId.trim());
  if (supplier == null) return;

  controller.selectSupplier(supplier);
  CustomSnackbar.showSuccess(
    title: 'Proveedor creado',
    message: '${supplier.name} quedó seleccionado para esta compra.',
  );
}
