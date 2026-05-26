import 'package:punto_frio_donde_angel/core/utils/products/cart_line_quantity_utils.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';

/// Línea parseada de [SaleModel.description] (`cantidad unidad nombre`).
class SaleDescriptionLine {
  const SaleDescriptionLine({
    required this.quantity,
    required this.name,
    this.unitSuffix = '',
  });

  final int quantity;

  /// Abreviatura de presentación (`und`, `L`, `caj`, …); vacío en ventas antiguas.
  final String unitSuffix;
  final String name;
}

/// Segmento para `sales.description`: `3 und Cerveza Corona`.
String saleHistoryDescriptionSegment(CartItemModel item) {
  final unit = presentationQuantitySuffix(item.presentationLabelForDisplay);
  return '${item.quantity} $unit ${item.product.name}';
}

/// Descompone la descripción guardada en venta.
///
/// Formatos: `3 und Cerveza` (actual) o legado `3x Cerveza`.
List<SaleDescriptionLine> parseSaleDescription(String description) {
  if (description.trim().isEmpty) return const [];
  final lines = <SaleDescriptionLine>[];
  for (final part in description.split(',')) {
    final trimmed = part.trim();
    if (trimmed.isEmpty) continue;

    final withUnit = RegExp(r'^(\d+)\s+(\S+)\s+(.+)$').firstMatch(trimmed);
    if (withUnit != null) {
      lines.add(
        SaleDescriptionLine(
          quantity: int.parse(withUnit.group(1)!),
          unitSuffix: withUnit.group(2)!,
          name: withUnit.group(3)!.trim(),
        ),
      );
      continue;
    }

    final legacy = RegExp(r'^(\d+)x\s*(.+)$').firstMatch(trimmed);
    if (legacy != null) {
      lines.add(
        SaleDescriptionLine(
          quantity: int.parse(legacy.group(1)!),
          name: legacy.group(2)!.trim(),
        ),
      );
      continue;
    }

    lines.add(SaleDescriptionLine(quantity: 1, name: trimmed));
  }
  return lines;
}

/// Texto de cantidad para tarjetas de historial (`x3 und`).
String saleDescriptionQuantityLabel(SaleDescriptionLine line) {
  final unit = line.unitSuffix.trim();
  if (unit.isEmpty) return 'x${line.quantity}';
  return 'x${line.quantity}/$unit';
}
