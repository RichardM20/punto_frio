import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// DTO para una fila de la tabla de precios (configurable o legacy).
class PresentationPriceRow {
  const PresentationPriceRow({
    required this.name,
    this.priceSingle = 0,
    this.priceAmbient = 0,
    this.priceCold = 0,
  });

  final String name;
  final int priceSingle;
  final int priceAmbient;
  final int priceCold;
}

/// Construye las filas de precios a partir de las presentaciones del producto.
List<PresentationPriceRow> buildPresentationPriceRows(ProductModel product) {
  return product.salePresentations.map((p) {
    return PresentationPriceRow(
      name: p.name,
      priceSingle: p.priceSingleCop,
      priceAmbient: p.priceAmbientCop,
      priceCold: p.priceColdCop,
    );
  }).toList();
}

/// Sección de precios con contenedor, acento primario y tabla adaptada al modo.
class CardProductPriceSection extends StatelessWidget {
  const CardProductPriceSection({
    super.key,
    required this.rows,
    required this.mode,
  });

  final List<PresentationPriceRow> rows;
  final ProductPricingUiMode mode;

  @override
  Widget build(BuildContext context) {
    final showAmbient =
        mode == ProductPricingUiMode.dual ||
        mode == ProductPricingUiMode.ambientOnly;
    final showCold =
        mode == ProductPricingUiMode.dual ||
        mode == ProductPricingUiMode.coldOnly;
    final showSingle = mode == ProductPricingUiMode.single;

    final columnCount =
        1 + (showAmbient ? 1 : 0) + (showCold ? 1 : 0) + (showSingle ? 1 : 0);

    if (columnCount <= 1 && !showSingle) {
      return const SizedBox.shrink();
    }

    return Container(
      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(12),
            color: AppDesignColors.surfaceContainerLow,

            child: Row(
              children: [
                const Text(
                  'Precios (COP)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppDesignColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),

            child: Table(
              columnWidths: _columnWidths(columnCount),
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                _headerRow(
                  showAmbient: showAmbient,
                  showCold: showCold,
                  showSingle: showSingle,
                ),
                ...rows.map(
                  (row) => _priceRow(
                    row: row,
                    showAmbient: showAmbient,
                    showCold: showCold,
                    showSingle: showSingle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _headerStyle = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: AppDesignColors.onSurfaceVariant,
  );

  static const _labelStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppDesignColors.onSurface,
  );

  Map<int, TableColumnWidth> _columnWidths(int totalCols) {
    if (totalCols == 2) {
      return const {0: FlexColumnWidth(1.2), 1: FlexColumnWidth(1)};
    }
    return const {
      0: FlexColumnWidth(1),
      1: FlexColumnWidth(1.35),
      2: FlexColumnWidth(1.35),
    };
  }

  TableRow _headerRow({
    required bool showAmbient,
    required bool showCold,
    required bool showSingle,
  }) {
    return TableRow(
      children: [
        const SizedBox(height: 22),
        if (showSingle)
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Text(
              'Precio',
              textAlign: TextAlign.right,
              style: _headerStyle,
            ),
          ),
        if (showAmbient)
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Text(
              'Caliente',
              textAlign: TextAlign.right,
              style: _headerStyle,
            ),
          ),
        if (showCold)
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Text(
              'Fría',
              textAlign: TextAlign.right,
              style: _headerStyle,
            ),
          ),
      ],
    );
  }

  TableRow _priceRow({
    required PresentationPriceRow row,
    required bool showAmbient,
    required bool showCold,
    required bool showSingle,
  }) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(row.name, style: _labelStyle),
        ),
        if (showSingle) _PriceCell(cop: row.priceSingle),
        if (showAmbient) _PriceCell(cop: row.priceAmbient),
        if (showCold) _PriceCell(cop: row.priceCold),
      ],
    );
  }
}

class _PriceCell extends StatelessWidget {
  const _PriceCell({required this.cop});

  final int cop;

  @override
  Widget build(BuildContext context) {
    final text = cop <= 0 ? '—' : cop.toCOP;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      child: Align(
        alignment: Alignment.centerRight,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            textAlign: TextAlign.right,
            maxLines: 1,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: cop <= 0
                  ? AppDesignColors.onSurfaceVariant
                  : AppDesignColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
