import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Tarjeta de producto en inventario: stock en chips y tabla de precios (clima / fría).
///
/// - **[expandInGridCell]: true** (grid): ocupa toda la celda; scroll interno si el contenido no cabe.
/// - **[expandInGridCell]: false** (lista móvil): altura según contenido; el scroll lo hace el [ListView] padre.
class CardInventoryProduct extends StatelessWidget {
  const CardInventoryProduct({
    super.key,
    required this.product,
    this.expandInGridCell = true,
  });

  final ProductModel product;

  /// Si es false, la tarjeta define su altura por contenido (uso en lista, ancho típico ≤ 320).
  final bool expandInGridCell;

  /// En grid, celdas estrechas; en lista móvil el ancho suele ser ~320 → siempre “cómodo”.
  static const double _wideContentBreakpoint = 240;

  @override
  Widget build(BuildContext context) {
    final needsRestock = product.needsRestock;

    final card = Card(
      margin: EdgeInsets.zero,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: needsRestock
            ? const BorderSide(color: Colors.red, width: 2)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= _wideContentBreakpoint;
          final fs = wide ? 11.0 : 10.0;
          final fsSmall = wide ? 14.0 : 11.0;

          final content = _cardColumn(wide: wide, fs: fs, fsSmall: fsSmall);

          if (expandInGridCell) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(10, needsRestock ? 16 : 10, 10, 10),
              child: content,
            );
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(12, needsRestock ? 18 : 12, 12, 12),
            child: content,
          );
        },
      ),
    );

    return Stack(
      fit: expandInGridCell ? StackFit.expand : StackFit.loose,
      clipBehavior: Clip.none,
      children: [
        if (expandInGridCell) Positioned.fill(child: card) else card,
        if (needsRestock)
          Positioned(
            top: 4,
            right: 4,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.red.shade700,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: const Text(
                  'REABASTECER',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _cardColumn({
    required bool wide,
    required double fs,
    required double fsSmall,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.sports_bar_outlined,
              size: wide ? 36 : 32,
              color: Colors.amber.shade700,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: wide ? 14 : 13,
                      height: 1.2,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total: ${product.stockUnits} und.',
                    style: TextStyle(
                      fontSize: fsSmall,
                      color: Colors.grey.shade800,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _stockChip(
                'Unidad',
                product.stockLooseUnits,
                tooltip: UnitType.unit.label,
                compact: !wide,
              ),
            ),
            SizedBox(width: wide ? 8 : 6),
            Expanded(
              child: _stockChip(
                'Sixpack',
                product.stockSixpacks,
                tooltip: UnitType.sixpack.label,
                compact: !wide,
              ),
            ),
            SizedBox(width: wide ? 8 : 6),

            Expanded(
              child: _stockChip(
                'Caja',
                product.stockBoxes,
                tooltip: '${UnitType.box.label} (24)',
                compact: !wide,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Divider(
            height: 1,
            thickness: 1,
            color: Colors.blueGrey.shade100,
          ),
        ),
        Text(
          'Precios (COP)',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: fs,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        _priceTable(fs, fsSmall),
      ],
    );
  }

  static String _abbr(UnitType t) {
    switch (t) {
      case UnitType.unit:
        return 'Unidad';
      case UnitType.sixpack:
        return 'Sixpack';
      case UnitType.box:
        return 'Caja (24)';
    }
  }

  Widget _stockChip(
    String abbrev,
    int count, {
    required String tooltip,
    required bool compact,
  }) {
    return Tooltip(
      message: '$tooltip: $count',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.blueGrey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.blueGrey.shade100),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 5 : 7,
            vertical: compact ? 6 : 7,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$abbrev $count',
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: compact ? 10 : 11,
                fontWeight: FontWeight.w700,
                color: Colors.blueGrey.shade800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _priceTable(double fsHeader, double fsCell) {
    final borderColor = Colors.blueGrey.shade100;
    final headerStyle = TextStyle(
      fontSize: fsHeader - 0.5,
      fontWeight: FontWeight.w700,
      color: Colors.blueGrey.shade700,
    );
    final labelStyle = TextStyle(
      fontSize: fsCell,
      fontWeight: FontWeight.w700,
      color: Colors.blueGrey.shade800,
    );

    TableRow rowDivider(TableRow row) {
      return TableRow(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: borderColor, width: 0.5)),
        ),
        children: row.children,
      );
    }

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1),
        1: FlexColumnWidth(1.35),
        2: FlexColumnWidth(1.35),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          children: [
            const SizedBox(height: 22),
            Tooltip(
              message: 'Precio al clima',
              child: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'Clima',
                  textAlign: TextAlign.center,
                  style: headerStyle,
                ),
              ),
            ),
            Tooltip(
              message: 'Precio fría',
              child: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'Fría',
                  textAlign: TextAlign.center,
                  style: headerStyle,
                ),
              ),
            ),
          ],
        ),
        ...UnitType.values.map((ut) {
          final cli = product.getPrice(ut, false);
          final fria = product.getPrice(ut, true);
          return rowDivider(
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(_abbr(ut), style: labelStyle),
                  ),
                ),
                _priceTableCell(cli, fsCell),
                _priceTableCell(fria, fsCell),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _priceTableCell(int cop, double fs) {
    final text = cop <= 0 ? '—' : cop.toCOP;
    return Tooltip(
      message: cop <= 0 ? 'Sin precio' : text,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: cop <= 0 ? Colors.blueGrey.shade400 : Colors.green,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
