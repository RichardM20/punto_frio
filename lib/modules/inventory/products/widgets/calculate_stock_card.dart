import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/controllers/product_configure_controller.dart';

/// **Calculadora de stock**: cantidad por presentación; total = Σ(qty × factor) en unidad base.
///
/// Escribe en [ProductConfigureController.setPresentationStockQuantity]; muestra [computedStockUnits].
class CalculateStockCard extends GetView<ProductConfigureController> {
  const CalculateStockCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white,
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(() {
            final items = c.presentations;
            if (items.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Agregue al menos una presentación de venta para calcular '
                  'el inventario inicial.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600, height: 1.35),
                ),
              );
            }
            return Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _PresentationStockRow(
                    presentation: items[i],
                    suffix: c.conversionSuffix,
                    quantity: c.stockQuantityFor(items[i].id),
                    onQuantityChanged: (qty) =>
                        c.setPresentationStockQuantity(items[i].id, qty),
                  ),
                ],
              ],
            );
          }),
          Obx(
            () => _MinimumStockRow(
              title: c.minimumStockInputLabelValue,
              subtitle: c.minimumStockSubtitleValue,
              suffix: c.conversionSuffix,
              controller: c.minimumStockController,
              enabled: c.presentations.isNotEmpty,
            ),
          ),
          Obx(
            () => PrimaryTotalFooter(
              title: 'Total Inventario Inicial',
              total: c.computedStockUnits,
              unitLabel: c.stockTotalLabel,
            ),
          ),
        ],
      ),
    );
  }
}

/// Umbral mínimo de inventario en unidad base ([ProductConfigureController.minimumStockBaseUnits]).
class _MinimumStockRow extends StatelessWidget {
  const _MinimumStockRow({
    required this.title,
    required this.subtitle,
    required this.suffix,
    required this.controller,
    required this.enabled,
  });

  final String title;
  final String subtitle;
  final String suffix;
  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                spacing: 2,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: AppDesignTokens.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            IgnorePointer(
              ignoring: !enabled,
              child: CompactNumericField(
                controller: controller,
                width: 96,
              ),
            ),
            IgnorePointer(
              ignoring: !enabled,
              child: Text(
                suffix,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fila editable: cantidad en unidades de presentación × factor → unidad base.
class _PresentationStockRow extends StatefulWidget {
  const _PresentationStockRow({
    required this.presentation,
    required this.suffix,
    required this.quantity,
    required this.onQuantityChanged,
  });

  /// Presentación cuya cantidad se edita.
  final SalePresentationModel presentation;

  /// Sufijo de unidad base (`conversionSuffix` del controller).
  final String suffix;

  /// Cantidad actual en unidades de presentación.
  final int quantity;

  /// Notifica cambio a [ProductConfigureController.setPresentationStockQuantity].
  final ValueChanged<int> onQuantityChanged;

  @override
  State<_PresentationStockRow> createState() => _PresentationStockRowState();
}

class _PresentationStockRowState extends State<_PresentationStockRow> {
  late final TextEditingController _qtyCtrl;

  @override
  void initState() {
    super.initState();
    _qtyCtrl = TextEditingController(text: '${widget.quantity}');
  }

  @override
  void didUpdateWidget(covariant _PresentationStockRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quantity != widget.quantity &&
        _qtyCtrl.text != '${widget.quantity}') {
      _qtyCtrl.text = '${widget.quantity}';
    }
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    super.dispose();
  }

  /// Propaga cantidad parseada (mínimo 0) al padre.
  void _emit() {
    final v = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    widget.onQuantityChanged(v < 0 ? 0 : v);
  }

  @override
  Widget build(BuildContext context) {
    final hint = '×${widget.presentation.conversionFactor} ${widget.suffix}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppDesignTokens.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              spacing: 2,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.presentation.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppDesignTokens.onSurface,
                  ),
                ),
                Text(
                  hint,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          CompactNumericField(
            controller: _qtyCtrl,
            onChanged: (_) => _emit(),
            onEditingComplete: _emit,
          ),
        ],
      ),
    );
  }
}
