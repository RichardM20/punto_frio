import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

class BuildPriceMatrix extends StatelessWidget {
  const BuildPriceMatrix({super.key, required this.priceControllers});
  final Map<String, TextEditingController> priceControllers;
  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.2), // Espacio para el nombre (Unidad, Sixpack...)
        1: FlexColumnWidth(1), // Espacio para precio Al Clima
        2: FlexColumnWidth(1), // Espacio para precio Fría
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        // Encabezados de la tabla
        const TableRow(
          children: [
            SizedBox(),
            Center(
              child: Text(
                'AL CLIMA',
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
        // Filas generadas para cada presentación
        _buildPriceRow('Unidad', UnitType.unit),
        _buildPriceRow('Sixpack', UnitType.sixpack),
        _buildPriceRow('Caja (24)', UnitType.box),
      ],
    );
  }

  /// Crea una fila individual dentro de la matriz de precios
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
        _buildPriceInput(
          priceControllers['${keyPart.value}_${Temperature.ambient.value}']!,
        ),
        _buildPriceInput(
          priceControllers['${keyPart.value}_${Temperature.cold.value}']!,
        ),
      ],
    );
  }

  /// Crea el campo de entrada específico para dinero dentro de la tabla
  Widget _buildPriceInput(TextEditingController ctrl) {
    return PriceInputField(controller: ctrl);
  }
}
