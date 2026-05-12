import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Tabla de cantidades físicas (unidad / sixpack / caja), alineada visualmente con [BuildPriceMatrix].
class BuildStockBreakdownTable extends StatelessWidget {
  const BuildStockBreakdownTable({
    super.key,
    required this.unitsController,
    required this.sixpacksController,
    required this.boxesController,
    required this.unitsPerBoxController,
  });

  final TextEditingController unitsController;
  final TextEditingController sixpacksController;
  final TextEditingController boxesController;
  final TextEditingController unitsPerBoxController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: unitsPerBoxController,
      builder: (context, _) {
        final upb = ProductModel.normalizeStoredUnitsPerBox(
          int.tryParse(unitsPerBoxController.text.trim()) ?? 24,
        );
        return Table(
          columnWidths: const {
            0: FlexColumnWidth(1.2),
            1: FlexColumnWidth(1),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            const TableRow(
              children: [
                SizedBox(),
                Center(
                  child: Text(
                    'CANTIDAD',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            _qtyRow('Unidad', unitsController, Icons.ad_units_outlined),
            _qtyRow('Sixpack', sixpacksController, Icons.sixty_fps_select_outlined),
            _qtyRow('Caja ($upb u.)', boxesController, Icons.add_box_outlined),
          ],
        );
      },
    );
  }

  TableRow _qtyRow(String label, TextEditingController ctrl, IconData icon) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(4),
          child: CustomTextField(
            controller: ctrl,
            label: 'Cantidad',
            icon: icon,
            isNumber: true,
            validator: (_) => null,
          ),
        ),
      ],
    );
  }
}
