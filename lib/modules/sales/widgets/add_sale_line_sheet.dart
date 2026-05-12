import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

/// Abre el bottom sheet para agregar una línea al carrito desde la grilla de ventas.
///
/// **Flujo:** temperatura (tarjetas) → **Continuar** → presentación con precios
/// ([ProductModel.getPrice]) → **Confirmar** ejecuta [SalesController.addToCart],
/// actualiza [SalesController.selectedTemp] / [SalesController.selectedType] y
/// cierra. **Cancelar** en paso 1 cierra sin tocar el carrito. En UI, «Al clima»
/// corresponde a [Temperature.ambient]; el mapa de precios sigue la clave
/// técnica `Caliente`.
///
/// **UI:** usa [SheetDragHandle] desde `core`; el contenedor redondeado y los pies
/// son propios del archivo (no [RoundedDraggableSheetShell]). Entrada habitual:
/// [ListProducts] en `lib/modules/sales/widgets/list_products.dart`.
void openAddSaleLineSheet(ProductModel product) {
  Get.bottomSheet<void>(
    AddSaleLineSheet(product: product),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

enum _SaleLineSheetStep { temperature, presentation }

/// Estado interno del flujo temperatura → presentación (ver [openAddSaleLineSheet]).
class AddSaleLineSheet extends StatefulWidget {
  const AddSaleLineSheet({super.key, required this.product});

  final ProductModel product;

  @override
  State<AddSaleLineSheet> createState() => _AddSaleLineSheetState();
}

class _AddSaleLineSheetState extends State<AddSaleLineSheet> {
  final SalesController _salesController = SalesController.to;

  _SaleLineSheetStep _step = _SaleLineSheetStep.temperature;
  Temperature? _temperature;
  UnitType? _unit;

  void _advanceToPresentation() {
    setState(() => _step = _SaleLineSheetStep.presentation);
  }

  void _goBackToPreviousStep() {
    setState(() => _step = _SaleLineSheetStep.temperature);
  }

  void _confirmAdd() {
    _salesController.selectedTemp.value = _temperature!;
    _salesController.selectedType.value = _unit!;
    _salesController.addToCart(
      product: widget.product,
      type: _unit!,
      temp: _temperature!,
    );
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final screenH = MediaQuery.sizeOf(context).height;
    final maxH = _step == _SaleLineSheetStep.temperature
        ? screenH * 0.41
        : screenH * 0.52;
    final name = widget.product.name.capitalizeFirst!;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          constraints: BoxConstraints(maxHeight: maxH),
          child: Material(
            color: Colors.transparent,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
                bottom: Radius.circular(16),
              ),
              child: ColoredBox(
                color: cs.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SheetDragHandle(color: cs.outlineVariant),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        4,
                        _step == _SaleLineSheetStep.presentation ? 4 : 20,
                        8,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              spacing: 6,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _step == _SaleLineSheetStep.temperature
                                      ? 'Temperatura'
                                      : 'Presentación',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface,
                                  ),
                                ),
                                LabeledRichText(
                                  label: 'Selecciona para ',
                                  value: name.capitalizeFirst ?? name,
                                  labelStyle: theme.textTheme.bodyMedium
                                      ?.copyWith(
                                        color: cs.onSurface.withValues(
                                          alpha: 0.55,
                                        ),
                                        fontWeight: FontWeight.w500,
                                      ),
                                  valueStyle: theme.textTheme.bodyMedium
                                      ?.copyWith(
                                        color: cs.onSurface,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          if (_step == _SaleLineSheetStep.presentation)
                            IconButton(
                              tooltip: 'Cerrar',
                              onPressed: () => Get.back<void>(),
                              icon: Icon(Icons.close, color: cs.onSurface),
                            ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: _step == _SaleLineSheetStep.temperature
                          ? TemperatureBody(
                              temperature: _temperature,
                              onTemperatureSelected: (temperature) {
                                setState(() => _temperature = temperature);
                                0.3.delay(() => _advanceToPresentation());
                              },
                            )
                          : PresentationBody(
                              temperature: _temperature,
                              product: widget.product,
                              unit: _unit,
                              onUnitSelected: (unit) {
                                setState(() => _unit = unit);
                                0.3.delay(() => _confirmAdd());
                              },
                            ),
                    ),

                    _footer(cs, theme),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _footer(ColorScheme cs, ThemeData theme) {
    if (_step == _SaleLineSheetStep.temperature) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Center(
          child: TextButton(
            onPressed: Get.back,
            child: Text(
              'Cancelar',
              style: TextStyle(
                color: cs.onSurface.withValues(alpha: 0.55),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TextButton.icon(
            onPressed: _goBackToPreviousStep,
            icon: Icon(Icons.arrow_back_rounded, size: 20, color: cs.primary),
            label: Text(
              'Cambiar temperatura',
              style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
