import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/utils/input_formatters.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Matriz de solo lectura que muestra el **margen bruto en COP** por cada celda de la matriz
/// de precios (misma forma que [BuildPriceMatrix]).
///
/// **Fórmula por celda:** `precio de venta − costo de esa presentación`, donde el costo de
/// presentación es `(costo por caja ÷ 24) × multiplicador` (1, 6 o 24), alineado con
/// [ProductModel.costPerUnitFromBox] y [ProductModel.costCOPForPresentation].
///
/// Registra listeners en [costPerBoxController] y en cada valor de [priceControllers] para
/// recalcular al escribir en el formulario. Las llaves de [priceControllers] deben seguir el
/// patrón `{presentation}_{temperature}` (mismo criterio que el formulario de producto).
class BuildMarginMatrix extends StatefulWidget {
  const BuildMarginMatrix({
    super.key,
    required this.costPerBoxController,
    required this.priceControllers,
  });

  /// Texto con el costo COP de una caja (24 unidades). Vacío o inválido se trata como 0.
  final TextEditingController costPerBoxController;

  /// Controladores de precio por celda; mismas claves que la matriz editable de precios.
  final Map<String, TextEditingController> priceControllers;

  @override
  State<BuildMarginMatrix> createState() => _BuildMarginMatrixState();
}

/// Estado que mantiene la suscripción a los controladores y construye la tabla de márgenes.
class _BuildMarginMatrixState extends State<BuildMarginMatrix> {
  /// Fuerza un [setState] si el widget sigue montado; callback compartido por todos los listeners.
  void _refresh() {
    if (mounted) setState(() {});
  }

  /// Suscribe [_refresh] al costo por caja y a cada precio para actualizar márgenes en vivo.
  @override
  void initState() {
    super.initState();
    widget.costPerBoxController.addListener(_refresh);
    for (final c in widget.priceControllers.values) {
      c.addListener(_refresh);
    }
  }

  /// Si el padre sustituye controladores o el mapa de precios, remueve listeners viejos y
  /// registra los nuevos para evitar fugas y cálculos con instancias obsoletas.
  @override
  void didUpdateWidget(covariant BuildMarginMatrix oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.costPerBoxController != widget.costPerBoxController) {
      oldWidget.costPerBoxController.removeListener(_refresh);
      widget.costPerBoxController.addListener(_refresh);
    }
    if (oldWidget.priceControllers != widget.priceControllers) {
      for (final c in oldWidget.priceControllers.values) {
        c.removeListener(_refresh);
      }
      for (final c in widget.priceControllers.values) {
        c.addListener(_refresh);
      }
    }
  }

  /// Cancela todas las suscripciones a [TextEditingController] creadas en [initState].
  @override
  void dispose() {
    widget.costPerBoxController.removeListener(_refresh);
    for (final c in widget.priceControllers.values) {
      c.removeListener(_refresh);
    }
    super.dispose();
  }

  /// Lee el costo por caja desde texto; valores no numéricos o vacíos → `0`.
  int _costPerBox() =>
      extractNumbersOnly(widget.costPerBoxController.text) ?? 0;

  /// Costo COP por unidad base: `costPerBox ~/ 24` si hay caja > 0; si no, `0`.
  int _unitCost() => _costPerBox() > 0 ? _costPerBox() ~/ 24 : 0;

  /// Margen bruto COP: precio en la celda `[presentation]_[tempKey]` menos costo de esa presentación.
  ///
  /// [tempKey] debe coincidir con [Temperature.value] usado en las claves del formulario.
  int _marginFor(UnitType presentation, String tempKey) {
    final key = '${presentation.value}_$tempKey';
    final ctrl = widget.priceControllers[key];
    final price = extractNumbersOnly(ctrl?.text ?? '') ?? 0;
    final cost = _unitCost() * presentation.multiplier;
    return price - cost;
  }

  /// Construye la leyenda de costo unitario (si aplica) y la [Table] de márgenes por temperatura.
  @override
  Widget build(BuildContext context) {
    final unitCost = _unitCost();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_costPerBox() > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Costo referencial por unidad: ${unitCost.toCOP} (caja ${_costPerBox().toCOP} ÷ 24)',
              style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade700),
            ),
          ),
        Table(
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
            _marginRow('Unidad', UnitType.unit),
            _marginRow('Sixpack', UnitType.sixpack),
            _marginRow('Caja (24)', UnitType.box),
          ],
        ),
      ],
    );
  }

  /// Una fila de la tabla: [label] en la primera columna y márgenes para temperatura ambiente y fría.
  TableRow _marginRow(String label, UnitType presentation) {
    final a = _marginFor(presentation, Temperature.ambient.value);
    final c = _marginFor(presentation, Temperature.cold.value);
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        _marginCell(a),
        _marginCell(c),
      ],
    );
  }

  /// Celda con el margen formateado en COP; rojo si [margin] es negativo, verde si es ≥ 0.
  Widget _marginCell(int margin) {
    final color = margin < 0 ? Colors.red.shade700 : Colors.green.shade800;
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Center(
        child: Text(
          margin.toCOP,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: color,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
