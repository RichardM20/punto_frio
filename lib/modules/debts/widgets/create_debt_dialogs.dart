import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/utils/input_formatters.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/create_debt_controller.dart';
import 'package:punto_frio_donde_angel/modules/inventory/controllers/inventory_controller.dart';

/// Diálogo para agregar línea al borrador ([CustomDropdownHideUnderline]).
Future<void> showCreateDebtAddLineDialog() async {
  final inv = InventoryController.to;
  if (inv.products.isEmpty) {
    CustomSnackbar.showInfo(
      title: 'Inventario',
      message: 'No hay productos cargados. Abre Inventario primero.',
    );
    return;
  }

  await Get.dialog(_AddDebtLineDialog());
}

class _AddDebtLineDialog extends StatefulWidget {
  const _AddDebtLineDialog();

  @override
  State<_AddDebtLineDialog> createState() => _AddDebtLineDialogState();
}

class _AddDebtLineDialogState extends State<_AddDebtLineDialog> {
  final controller = CreateDebtController.to;
  final inventoryController = InventoryController.to;

  final qtyC = TextEditingController(text: '1');
  final priceC = TextEditingController();

  late ProductModel _chosen;
  UnitType _unit = UnitType.unit;
  Temperature _temperature = Temperature.cold;

  @override
  void initState() {
    super.initState();
    _chosen = inventoryController.products.first;
  }

  @override
  void dispose() {
    qtyC.dispose();
    priceC.dispose();
    super.dispose();
  }

  /// Construye [CreateDebtLineInput] y lo añade al borrador del [CreateDebtController].
  void _addLine() {
    final q = int.tryParse(qtyC.text) ?? 0;
    final price = extractNumbersOnly(priceC.text) ?? 0;
    if (q <= 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure('La cantidad debe ser mayor a cero.'),
      );
      return;
    }
    if (price <= 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure('El precio debe ser mayor a cero.'),
      );
      return;
    }

    controller.addLine(
      CreateDebtLineInput(
        product: _chosen,
        unitType: _unit,
        temperature: _temperature,
        quantity: q,
        unitPriceCop: price,
      ),
    );

    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return CustomAlertDialog(
      title: 'Producto fiado',
      content: SingleChildScrollView(
        child: Column(
          spacing: 12,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomDropdownHideUnderline<ProductModel>(
              label: 'Producto',
              initialValue: _chosen,
              items: inventoryController.products
                  .map(
                    (p) => DropdownMenuItem<ProductModel>(
                      value: p,
                      child: Text(p.name, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _chosen = v);
              },
            ),
            CustomDropdownHideUnderline<UnitType>(
              label: 'Presentación',
              initialValue: _unit,
              items: UnitType.values
                  .map(
                    (u) => DropdownMenuItem<UnitType>(
                      value: u,
                      child: Text(u.label),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _unit = v);
              },
            ),
            CustomDropdownHideUnderline<Temperature>(
              label: 'Temperatura',
              initialValue: _temperature,
              items: Temperature.values
                  .map(
                    (t) => DropdownMenuItem<Temperature>(
                      value: t,
                      child: Text(t.label),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _temperature = v);
              },
            ),
            CustomTextField(
              controller: qtyC,
              label: 'Cantidad',
              isNumber: true,
            ),
            PriceInputField(
              padding: EdgeInsets.zero,
              labelText: 'Precio pactado (COP)',
              controller: priceC,
              showCurrencyPrefix: false,
            ),
          ],
        ),
      ),
      onSave: _addLine,
    );
  }
}
