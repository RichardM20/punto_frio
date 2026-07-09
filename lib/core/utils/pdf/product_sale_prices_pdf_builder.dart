import 'dart:typed_data';

import 'package:flutter/material.dart' show Color;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:punto_frio_donde_angel/core/extensions/currency_extension.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/core/utils/formatters/date_format_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/pdf/pdf_multi_page_limits.dart';
import 'package:punto_frio_donde_angel/core/utils/products/product_sale_prices_catalog_table.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_sale_prices_catalog_data.dart';

/// Colores PDF alineados con [AppDesignColors] (paquete `pdf` no usa Flutter).
abstract final class _PdfPalette {
  static PdfColor _c(Color color) => PdfColor.fromInt(color.toARGB32());

  static final primaryDark = _c(AppDesignColors.primaryDark);
  static final secondary = _c(AppDesignColors.secondary);
  static final onPrimary = _c(AppDesignColors.onPrimary);
  static final background = _c(AppDesignColors.background);
  static final primaryExtraLight = _c(AppDesignColors.primaryExtraLight);
  static final onSurface = _c(AppDesignColors.onSurface);
  static final onSurfaceVariant = _c(AppDesignColors.onSurfaceVariant);
}

/// Genera bytes PDF de la lista de precios de venta al cliente final.
class ProductSalePricesPdfBuilder {
  const ProductSalePricesPdfBuilder();

  static const _horizontalPadding = 28.0;
  static const _bodyTopPadding = 20.0;

  /// Construye el documento PDF.
  Future<Uint8List> build(ProductSalePricesCatalogData data) async {
    final doc = pw.Document();
    final columns = resolveCatalogTableColumns(data.sections);
    final rows = flattenCatalogSections(data.sections);
    final maxPages = pdfMultiPageMaxPagesForTableRows(rows.length);

    doc.addPage(
      pw.MultiPage(
        maxPages: maxPages,
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.letter,
          margin: pw.EdgeInsets.zero,
          buildBackground: (context) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Container(color: _PdfPalette.background),
          ),
        ),
        build: (context) => [
          _buildHeader(data),
          pw.SizedBox(height: _bodyTopPadding),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 16),
            child: _buildCatalogTable(columns: columns, rows: rows),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(
              _horizontalPadding,
              20,
              _horizontalPadding,
              28,
            ),
            child: _buildFooter(data),
          ),
        ],
      ),
    );
    return doc.save();
  }

  pw.Widget _buildHeader(ProductSalePricesCatalogData data) {
    final business = data.businessDisplayName.trim();
    final issued = formatShortDateTime(data.generatedAt);

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Container(
          width: double.infinity,
          color: _PdfPalette.primaryDark,
          padding: const pw.EdgeInsets.fromLTRB(
            _horizontalPadding,
            26,
            _horizontalPadding,
            22,
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Lista de Precios de Venta',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                  color: _PdfPalette.onPrimary,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Row(
                children: [
                  if (business.isNotEmpty)
                    _headerMetaLine(
                      label: 'Establecimiento: ',
                      value: business,
                    ),
                  pw.SizedBox(width: 12),
                  _headerMetaLine(label: 'Emitido: ', value: issued),
                ],
              ),
            ],
          ),
        ),
        pw.Container(
          width: double.infinity,
          height: 4,
          color: _PdfPalette.secondary,
        ),
      ],
    );
  }

  pw.Widget _headerMetaLine({required String label, required String value}) {
    return pw.RichText(
      text: pw.TextSpan(
        children: [
          pw.TextSpan(
            text: label,
            style: pw.TextStyle(fontSize: 10, color: _PdfPalette.onPrimary),
          ),
          pw.TextSpan(
            text: value,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: _PdfPalette.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(ProductSalePricesCatalogData data) {
    return pw.Center(
      child: pw.Text(
        'Generado desde Inventary Beer App · '
        '${formatShortDateTime(data.generatedAt)}',
        style: pw.TextStyle(fontSize: 8, color: _PdfPalette.onSurfaceVariant),
      ),
    );
  }

  pw.Widget _buildCatalogTable({
    required ProductSalePricesCatalogColumns columns,
    required List<ProductSalePricesCatalogTableRow> rows,
  }) {
    if (rows.isEmpty) {
      return pw.Text(
        'No hay precios de venta configurados.',
        style: pw.TextStyle(fontSize: 11, color: _PdfPalette.onSurfaceVariant),
      );
    }

    final columnWidths = _buildColumnWidths(columns);

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: columnWidths,
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: _PdfPalette.primaryExtraLight),
          children: _buildHeaderCells(columns),
        ),
        ...rows.map((row) => _buildDataRow(row, columns)),
      ],
    );
  }

  Map<int, pw.TableColumnWidth> _buildColumnWidths(
    ProductSalePricesCatalogColumns columns,
  ) {
    final widths = <int, pw.TableColumnWidth>{
      0: const pw.FlexColumnWidth(2.5),
      1: const pw.FlexColumnWidth(1.5),
    };
    var index = 2;
    if (columns.showSingle) {
      widths[index++] = const pw.FlexColumnWidth(1.2);
    }
    if (columns.showAmbient) {
      widths[index++] = const pw.FlexColumnWidth(1.2);
    }
    if (columns.showCold) {
      widths[index] = const pw.FlexColumnWidth(1.2);
    }
    return widths;
  }

  List<pw.Widget> _buildHeaderCells(ProductSalePricesCatalogColumns columns) {
    final headers = <String>['PRODUCTO', 'PRESENTACIÓN'];
    if (columns.showSingle) headers.add('PRECIO');
    if (columns.showAmbient) headers.add('CALIENTE');
    if (columns.showCold) headers.add('FRÍA');
    return headers.map(_headerCell).toList();
  }

  pw.TableRow _buildDataRow(
    ProductSalePricesCatalogTableRow row,
    ProductSalePricesCatalogColumns columns,
  ) {
    final cells = <pw.Widget>[
      _cell(row.productName),
      _cell(row.presentationName),
    ];

    if (columns.showSingle) {
      cells.add(
        _priceCell(
          row.mode == ProductPricingUiMode.single ? row.prices.priceSingle : 0,
        ),
      );
    }
    if (columns.showAmbient) {
      cells.add(
        _priceCell(
          row.mode == ProductPricingUiMode.ambientOnly ||
                  row.mode == ProductPricingUiMode.dual
              ? row.prices.priceAmbient
              : 0,
        ),
      );
    }
    if (columns.showCold) {
      cells.add(
        _priceCell(
          row.mode == ProductPricingUiMode.coldOnly ||
                  row.mode == ProductPricingUiMode.dual
              ? row.prices.priceCold
              : 0,
        ),
      );
    }

    return pw.TableRow(children: cells);
  }

  pw.Widget _headerCell(String text) => pw.Padding(
    padding: const pw.EdgeInsets.all(6),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 8,
        fontWeight: pw.FontWeight.bold,
        color: _PdfPalette.onSurfaceVariant,
        letterSpacing: 0.4,
      ),
    ),
  );

  pw.Widget _cell(String text) => pw.Padding(
    padding: const pw.EdgeInsets.all(5),
    child: pw.Text(
      text,
      style: pw.TextStyle(fontSize: 9, color: _PdfPalette.onSurface),
    ),
  );

  pw.Widget _priceCell(int cop) {
    final isEmpty = cop <= 0;
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        isEmpty ? '—' : cop.toCOP,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: isEmpty ? pw.FontWeight.normal : pw.FontWeight.bold,
          color: isEmpty ? _PdfPalette.onSurfaceVariant : _PdfPalette.onSurface,
        ),
        textAlign: pw.TextAlign.right,
      ),
    );
  }
}
