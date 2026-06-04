import 'dart:typed_data';

import 'package:flutter/material.dart' show Color;
import 'package:pdf/pdf.dart';
import 'package:punto_frio_donde_angel/core/extensions/currency_extension.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/core/utils/formatters/date_format_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/products/product_sale_price_rows.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_sale_prices_catalog_data.dart';

/// Colores PDF alineados con [AppDesignColors] (paquete `pdf` no usa Flutter).
abstract final class _PdfPalette {
  static PdfColor _c(Color color) => PdfColor.fromInt(color.toARGB32());

  static final primaryDark = _c(AppDesignColors.primaryDark);
  static final secondary = _c(AppDesignColors.secondary);
  static final onPrimary = _c(AppDesignColors.onPrimary);
  static final background = _c(AppDesignColors.background);
  static final surface = _c(AppDesignColors.surface);
  static final primaryExtraLight = _c(AppDesignColors.primaryExtraLight);
  static final onSurface = _c(AppDesignColors.onSurface);
  static final onSurfaceVariant = _c(AppDesignColors.onSurfaceVariant);
  static final divider = _c(AppDesignColors.divider);
  static final outlineVariant = _c(AppDesignColors.outlineVariant);
}

/// Genera bytes PDF de la lista de precios de venta al cliente final.
class ProductSalePricesPdfBuilder {
  const ProductSalePricesPdfBuilder();

  static const _horizontalPadding = 28.0;
  static const _bodyTopPadding = 20.0;

  /// Construye el documento PDF.
  Future<Uint8List> build(ProductSalePricesCatalogData data) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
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
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(
              _horizontalPadding,
              _bodyTopPadding,
              _horizontalPadding,
              28,
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                ..._buildProductSections(data),
                pw.SizedBox(height: 20),
                pw.Center(
                  child: pw.Text(
                    'Generado desde Inventary Beer App · '
                    '${formatShortDateTime(data.generatedAt)}',
                    style: pw.TextStyle(
                      fontSize: 8,
                      color: _PdfPalette.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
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

  List<pw.Widget> _buildProductSections(ProductSalePricesCatalogData data) {
    if (data.sections.isEmpty) {
      return [_emptyStateCard('No hay precios de venta configurados.')];
    }

    return data.sections.map((section) => _productCard(section)).toList();
  }

  pw.Widget _emptyStateCard(String message) {
    return pw.Container(
      decoration: _cardDecoration(),
      padding: const pw.EdgeInsets.all(20),
      child: pw.Text(
        message,
        style: pw.TextStyle(fontSize: 11, color: _PdfPalette.onSurfaceVariant),
      ),
    );
  }

  pw.Widget _productCard(ProductSalePricesSection section) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 14),
      decoration: _cardDecoration(),
      padding: const pw.EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            section.productName,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _PdfPalette.onSurface,
            ),
          ),
          pw.SizedBox(height: 10),
          _buildPriceTable(section.mode, section.rows),
        ],
      ),
    );
  }

  pw.BoxDecoration _cardDecoration() {
    return pw.BoxDecoration(
      color: _PdfPalette.surface,
      borderRadius: pw.BorderRadius.circular(8),
      border: pw.Border.all(color: _PdfPalette.divider, width: 0.8),
    );
  }

  pw.Widget _buildPriceTable(
    ProductPricingUiMode mode,
    List<PresentationPriceRow> rows,
  ) {
    final showSingle = mode == ProductPricingUiMode.single;
    final showAmbient =
        mode == ProductPricingUiMode.dual ||
        mode == ProductPricingUiMode.ambientOnly;
    final showCold =
        mode == ProductPricingUiMode.dual ||
        mode == ProductPricingUiMode.coldOnly;

    final headers = <String>['PRESENTACIÓN'];
    if (showSingle) headers.add('PRECIO');
    if (showAmbient) headers.add('CALIENTE');
    if (showCold) headers.add('FRÍA');

    return pw.Column(
      children: [
        _tableHeaderRow(headers),
        ...rows.asMap().entries.map((entry) {
          final isLast = entry.key == rows.length - 1;
          return _dataRow(
            row: entry.value,
            showSingle: showSingle,
            showAmbient: showAmbient,
            showCold: showCold,
            showBottomBorder: !isLast,
          );
        }),
      ],
    );
  }

  pw.Widget _tableHeaderRow(List<String> headers) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: _PdfPalette.primaryExtraLight,
        borderRadius: const pw.BorderRadius.vertical(
          top: pw.Radius.circular(6),
        ),
      ),
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: pw.Row(
        children: [
          for (var i = 0; i < headers.length; i++)
            pw.Expanded(
              flex: i == 0 ? 3 : 2,
              child: pw.Text(
                headers[i],
                style: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                  color: _PdfPalette.onSurfaceVariant,
                  letterSpacing: 0.4,
                ),
                textAlign: i == 0 ? pw.TextAlign.left : pw.TextAlign.right,
              ),
            ),
        ],
      ),
    );
  }

  pw.Widget _dataRow({
    required PresentationPriceRow row,
    required bool showSingle,
    required bool showAmbient,
    required bool showCold,
    required bool showBottomBorder,
  }) {
    final children = <pw.Widget>[
      pw.Expanded(
        flex: 3,
        child: pw.Text(
          row.name,
          style: pw.TextStyle(fontSize: 9, color: _PdfPalette.onSurface),
        ),
      ),
    ];
    if (showSingle) {
      children.add(pw.Expanded(flex: 2, child: _priceCell(row.priceSingle)));
    }
    if (showAmbient) {
      children.add(pw.Expanded(flex: 2, child: _priceCell(row.priceAmbient)));
    }
    if (showCold) {
      children.add(pw.Expanded(flex: 2, child: _priceCell(row.priceCold)));
    }

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: pw.BoxDecoration(
        border: showBottomBorder
            ? pw.Border(
                bottom: pw.BorderSide(
                  color: _PdfPalette.outlineVariant,
                  width: 0.35,
                ),
              )
            : null,
      ),
      child: pw.Row(children: children),
    );
  }

  pw.Widget _priceCell(int cop) {
    final isEmpty = cop <= 0;
    return pw.Align(
      alignment: pw.Alignment.centerRight,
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
