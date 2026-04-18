import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/utils/input_formatters.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/create_debt_controller.dart';
import 'package:punto_frio_donde_angel/modules/inventory/controllers/inventory_controller.dart';

/// Diálogo para crear deudor (inputs custom del proyecto).
Future<void> showCreateDebtNewDebtorDialog(
  BuildContext context,
  CreateDebtController controller,
) async {
  final nameC = TextEditingController();
  final phoneC = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Nuevo deudor'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextField(controller: nameC, label: 'Nombre'),
          const SizedBox(height: 12),
          CustomTextField(controller: phoneC, label: 'Teléfono (opcional)'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Guardar'),
        ),
      ],
    ),
  );
  if (ok == true && nameC.text.trim().isNotEmpty) {
    final id = await controller.createDebtor(
      name: nameC.text.trim(),
      phone: phoneC.text.trim(),
    );
    if (id != null) {
      controller.selectedDebtorId.value = id;
    }
  }
  WidgetsBinding.instance.addPostFrameCallback((_) {
    nameC.dispose();
    phoneC.dispose();
  });
}

/// Diálogo para agregar línea al borrador ([CustomDropdownHideUnderline]).
Future<void> showCreateDebtAddLineDialog(
  BuildContext context,
  CreateDebtController controller,
) async {
  final inv = Get.find<InventoryController>();
  if (inv.products.isEmpty) {
    CustomSnackbar.showInfo(
      title: 'Inventario',
      message: 'No hay productos cargados. Abre Inventario primero.',
    );
    return;
  }
  ProductModel? chosen = inv.products.first;
  final qtyC = TextEditingController(text: '1');
  final priceC = TextEditingController();
  UnitType unit = UnitType.unit;
  Temperature temp = Temperature.cold;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => AlertDialog(
        title: const Text('Producto fiado'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomDropdownHideUnderline<ProductModel>(
                label: 'Producto',
                initialValue: chosen,
                items: inv.products
                    .map(
                      (p) => DropdownMenuItem<ProductModel>(
                        value: p,
                        child: Text(
                          p.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setSt(() => chosen = v);
                },
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: qtyC,
                label: 'Cantidad',
                isNumber: true,
              ),
              const SizedBox(height: 12),
              PriceInputField(
                labelText: 'Precio pactado (COP)',
                controller: priceC,
                showCurrencyPrefix: false,
              ),
              const SizedBox(height: 12),
              CustomDropdownHideUnderline<UnitType>(
                label: 'Presentación',
                initialValue: unit,
                items: UnitType.values
                    .map(
                      (u) => DropdownMenuItem<UnitType>(
                        value: u,
                        child: Text(u.label),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setSt(() => unit = v);
                },
              ),
              CustomDropdownHideUnderline<Temperature>(
                label: 'Temperatura',
                initialValue: temp,
                items: Temperature.values
                    .map(
                      (t) => DropdownMenuItem<Temperature>(
                        value: t,
                        child: Text(t.label),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setSt(() => temp = v);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Añadir'),
          ),
        ],
      ),
    ),
  );

  if (confirmed == true) {
    final product = chosen;
    if (product != null) {
      final q = int.tryParse(qtyC.text) ?? 0;
      final price = extractNumbersOnly(priceC.text) ?? 0;
      if (q <= 0 || price <= 0) {
        CustomSnackbar.showFailure(
          const ValidationFailure(
            'Cantidad y precio deben ser mayores a cero.',
          ),
        );
      } else {
        controller.addLine(
          CreateDebtLineInput(
            product: product,
            unitType: unit,
            temperature: temp,
            quantity: q,
            unitPriceCop: price,
          ),
        );
      }
    }
  }
  WidgetsBinding.instance.addPostFrameCallback((_) {
    qtyC.dispose();
    priceC.dispose();
  });
}
