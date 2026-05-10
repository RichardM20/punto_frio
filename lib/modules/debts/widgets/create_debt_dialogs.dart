import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

/// Diálogo para elegir producto, presentación y precio; el resultado llega por [onLineAdded].
///
/// Cierra solo si la validación interna OK; muestra mensaje cuando no hay productos en lista.
Future<void> showAddDebtLineDialog({
  required void Function(CreateDebtLineInput line) onLineAdded,
}) async {
  final inventoryController = InventoryController.to;
  if (inventoryController.products.isEmpty) {
    CustomSnackbar.showInfo(
      title: 'Inventario',
      message: 'No hay productos cargados. Abre Inventario primero.',
    );
    return;
  }

  await Get.dialog(_AddDebtLineDialog(onLineAdded: onLineAdded));
}

/// Diálogo para agregar línea al borrador de [CreateDebtController].
Future<void> showCreateDebtAddLineDialog() {
  return showAddDebtLineDialog(onLineAdded: CreateDebtController.to.addLine);
}

class _AddDebtLineDialog extends StatefulWidget {
  const _AddDebtLineDialog({required this.onLineAdded});

  final void Function(CreateDebtLineInput line) onLineAdded;

  @override
  State<_AddDebtLineDialog> createState() => _AddDebtLineDialogState();
}

class _AddDebtLineDialogState extends State<_AddDebtLineDialog> {
  final inventoryController = InventoryController.to;

  late final TextEditingController _productSearchC;
  late final FocusNode _productFocus;
  final qtyC = TextEditingController(text: '1');
  final priceC = TextEditingController();

  late ProductModel _chosen;
  UnitType _unit = UnitType.box;
  Temperature _temperature = Temperature.cold;

  @override
  void initState() {
    super.initState();
    _chosen = inventoryController.products.first;
    _productFocus = FocusNode();
    _productSearchC = TextEditingController(text: _chosen.name);
    _syncSuggestedPriceFromCatalog();
  }

  @override
  void dispose() {
    _productSearchC.dispose();
    _productFocus.dispose();
    qtyC.dispose();
    priceC.dispose();
    super.dispose();
  }

  void _syncSuggestedPriceFromCatalog() {
    final esFria = _temperature == Temperature.cold;
    final v = _chosen.getPrice(_unit, esFria);
    if (v > 0) {
      priceC.text = v.toString();
    }
  }

  ProductModel? _resolveProductForSave() {
    final typed = foldSpanishSearch(_productSearchC.text);
    if (typed.isEmpty) return null;
    ProductModel? exact;
    for (final p in inventoryController.products) {
      if (foldSpanishSearch(p.name) == typed) {
        if (exact != null && exact.id != p.id) {
          return null;
        }
        exact = p;
      }
    }
    return exact;
  }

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

    final resolved = _resolveProductForSave();
    if (resolved == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Busca y elige un producto de la lista (o escribe el nombre exacto).',
        ),
      );
      return;
    }

    widget.onLineAdded(
      CreateDebtLineInput(
        product: resolved,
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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    /// No usar [LayoutBuilder] dentro del contenido de [AlertDialog]: el diálogo pide
    /// dimensiones intrínsecas y [LayoutBuilder] no puede participar en ese cálculo.
    final unitDd = CustomDropdownHideUnderline<UnitType>(
      label: 'Presentación',
      initialValue: _unit,
      items: UnitType.values
          .map(
            (u) => DropdownMenuItem<UnitType>(value: u, child: Text(u.label)),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) {
          setState(() {
            _unit = v;
            _syncSuggestedPriceFromCatalog();
          });
        }
      },
    );
    final tempDd = CustomDropdownHideUnderline<Temperature>(
      label: 'Temperatura',
      initialValue: _temperature,
      items: Temperature.values
          .map(
            (t) =>
                DropdownMenuItem<Temperature>(value: t, child: Text(t.label)),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) {
          setState(() {
            _temperature = v;
            _syncSuggestedPriceFromCatalog();
          });
        }
      },
    );
    final sideBySide = MediaQuery.sizeOf(context).width >= 480;

    return CustomAlertDialog(
      title: 'Agregar producto',
      content: SingleChildScrollView(
        child: Column(
          spacing: 14,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Busca por nombre; puedes tocar una sugerencia o escribir el nombre completo.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            ProductAutocompleteField(
              textEditingController: _productSearchC,
              focusNode: _productFocus,
              products: inventoryController.products,
              onSelected: (ProductModel selection) {
                setState(() {
                  _chosen = selection;
                  _syncSuggestedPriceFromCatalog();
                });
              },
            ),
            sideBySide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: unitDd),
                      const SizedBox(width: 12),
                      Expanded(child: tempDd),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [unitDd, tempDd],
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
