import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Matriz editable de precios por presentación y temperatura.
///
/// Si se pasan [costPerBoxController] y los controladores de % de margen, bajo cada celda
/// se muestra un **precio sugerido** `costo / (1 − %/100)` (margen bruto como % del precio)
/// y se puede **tocar** la sugerencia para copiarla al campo.
class BuildPriceMatrix extends StatefulWidget {
  const BuildPriceMatrix({
    super.key,
    required this.priceControllers,
    required this.costPerBoxController,
    required this.marginAmbientController,
    required this.marginColdController,
    required this.unitsPerBoxController,
  });

  final Map<String, TextEditingController> priceControllers;
  final TextEditingController costPerBoxController;
  final TextEditingController marginAmbientController;
  final TextEditingController marginColdController;
  final TextEditingController unitsPerBoxController;

  @override
  State<BuildPriceMatrix> createState() => _BuildPriceMatrixState();
}

class _BuildPriceMatrixState extends State<BuildPriceMatrix> {
  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.costPerBoxController.addListener(_refresh);
    widget.marginAmbientController.addListener(_refresh);
    widget.marginColdController.addListener(_refresh);
    widget.unitsPerBoxController.addListener(_refresh);
  }

  @override
  void didUpdateWidget(covariant BuildPriceMatrix oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.costPerBoxController != widget.costPerBoxController) {
      oldWidget.costPerBoxController.removeListener(_refresh);
      widget.costPerBoxController.addListener(_refresh);
    }
    if (oldWidget.marginAmbientController != widget.marginAmbientController) {
      oldWidget.marginAmbientController.removeListener(_refresh);
      widget.marginAmbientController.addListener(_refresh);
    }
    if (oldWidget.marginColdController != widget.marginColdController) {
      oldWidget.marginColdController.removeListener(_refresh);
      widget.marginColdController.addListener(_refresh);
    }
    if (oldWidget.unitsPerBoxController != widget.unitsPerBoxController) {
      oldWidget.unitsPerBoxController.removeListener(_refresh);
      widget.unitsPerBoxController.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    widget.costPerBoxController.removeListener(_refresh);
    widget.marginAmbientController.removeListener(_refresh);
    widget.marginColdController.removeListener(_refresh);
    widget.unitsPerBoxController.removeListener(_refresh);
    super.dispose();
  }

  int _unitsInBox() => ProductModel.normalizeStoredUnitsPerBox(
    int.tryParse(widget.unitsPerBoxController.text.trim()) ?? 24,
  );

  /// Costo COP de [presentation] según texto actual de costo por caja y unidades por caja.
  int _presentationCost(UnitType presentation) {
    final box = extractNumbersOnly(widget.costPerBoxController.text) ?? 0;
    if (box <= 0) return 0;
    final upb = _unitsInBox();
    final unit = box ~/ upb;
    final mult = presentation == UnitType.box ? upb : presentation.multiplier;
    return unit * mult;
  }

  /// % de margen bruto **sobre el precio de venta** para la columna (Caliente vs fría).
  int _marginPercent(bool coldColumn) {
    final raw = coldColumn
        ? widget.marginColdController.text
        : widget.marginAmbientController.text;
    return int.tryParse(raw.trim()) ?? 0;
  }

  /// Precio sugerido en COP (fórmula + [ProductModel.roundSuggestedPriceCOPUp]); `0` si no aplica.
  int _suggested(UnitType presentation, bool coldColumn) {
    final cost = _presentationCost(presentation);
    final m = _marginPercent(coldColumn);
    return ProductModel.suggestedPriceFromCostAndMarginPercent(cost, m);
  }

  @override
  Widget build(BuildContext context) {
    final upb = _unitsInBox();
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.2),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        const TableRow(
          children: [
            SizedBox(),
            Center(
              child: Text(
                'CALIENTE',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Center(
              child: Text(
                'FRÍA ❄️',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        _buildPriceRow('Unidad', UnitType.unit),
        _buildPriceRow('Sixpack', UnitType.sixpack),
        _buildPriceRow('Caja ($upb u.)', UnitType.box),
      ],
    );
  }

  /// Fila con etiqueta y dos celdas (ambiente / fría) con input + sugerencia opcional.
  TableRow _buildPriceRow(String label, UnitType keyPart) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        _buildPriceInputWithSuggestion(
          widget
              .priceControllers['${keyPart.value}_${Temperature.ambient.value}']!,
          _suggested(keyPart, false),
        ),
        _buildPriceInputWithSuggestion(
          widget
              .priceControllers['${keyPart.value}_${Temperature.cold.value}']!,
          _suggested(keyPart, true),
        ),
      ],
    );
  }

  /// Campo de precio y, si hay sugerencia, texto tocable para aplicarla.
  Widget _buildPriceInputWithSuggestion(
    TextEditingController ctrl,
    int suggested,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PriceInputField(controller: ctrl),
          if (suggested > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: InkWell(
                onTap: () {
                  ctrl.text = suggested.toString();
                  _refresh();
                },
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    'Sug.: ${suggested.toCOP} · tocar para usar',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.blueGrey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
