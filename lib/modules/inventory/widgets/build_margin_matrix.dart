import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Matriz de solo lectura que muestra el **margen bruto en COP** por cada celda de la matriz
/// de precios (misma forma que [BuildPriceMatrix]).
///
/// **Fórmula por celda:** `precio de venta − costo de esa presentación`, donde el costo de
/// presentación es `(costo por caja ÷ unidades por caja) ×` multiplicador (1, 6 o unidades por caja),
/// alineado con [ProductModel.costPerUnitFromBox] y [ProductModel.costCOPForPresentation].
///
/// Registra listeners en [costPerBoxController], [unitsPerBoxController] y en cada valor de
/// [priceControllers] para recalcular al escribir en el formulario.
class BuildMarginMatrix extends StatefulWidget {
  const BuildMarginMatrix({
    super.key,
    required this.costPerBoxController,
    required this.priceControllers,
    required this.unitsPerBoxController,
  });

  /// Texto con el costo COP de una caja (según [unitsPerBoxController] unidades).
  final TextEditingController costPerBoxController;

  /// Unidades mínimas que equivalen a una caja en este formulario.
  final TextEditingController unitsPerBoxController;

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

  @override
  void initState() {
    super.initState();
    widget.costPerBoxController.addListener(_refresh);
    widget.unitsPerBoxController.addListener(_refresh);
    for (final c in widget.priceControllers.values) {
      c.addListener(_refresh);
    }
  }

  @override
  void didUpdateWidget(covariant BuildMarginMatrix oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.costPerBoxController != widget.costPerBoxController) {
      oldWidget.costPerBoxController.removeListener(_refresh);
      widget.costPerBoxController.addListener(_refresh);
    }
    if (oldWidget.unitsPerBoxController != widget.unitsPerBoxController) {
      oldWidget.unitsPerBoxController.removeListener(_refresh);
      widget.unitsPerBoxController.addListener(_refresh);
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

  @override
  void dispose() {
    widget.costPerBoxController.removeListener(_refresh);
    widget.unitsPerBoxController.removeListener(_refresh);
    for (final c in widget.priceControllers.values) {
      c.removeListener(_refresh);
    }
    super.dispose();
  }

  int _costPerBox() =>
      extractNumbersOnly(widget.costPerBoxController.text) ?? 0;

  int _unitsInBox() => ProductModel.normalizeStoredUnitsPerBox(
        int.tryParse(widget.unitsPerBoxController.text.trim()) ?? 24,
      );

  int _unitCost() =>
      _costPerBox() > 0 ? _costPerBox() ~/ _unitsInBox() : 0;

  int _marginFor(UnitType presentation, String tempKey) {
    final key = '${presentation.value}_$tempKey';
    final ctrl = widget.priceControllers[key];
    final price = extractNumbersOnly(ctrl?.text ?? '') ?? 0;
    final upb = _unitsInBox();
    final mult =
        presentation == UnitType.box ? upb : presentation.multiplier;
    final cost = _unitCost() * mult;
    return price - cost;
  }

  @override
  Widget build(BuildContext context) {
    final unitCost = _unitCost();
    final upb = _unitsInBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_costPerBox() > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Costo referencial por unidad: ${unitCost.toCOP} (caja ${_costPerBox().toCOP} ÷ $upb)',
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
            _marginRow('Caja ($upb u.)', UnitType.box),
          ],
        ),
      ],
    );
  }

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
