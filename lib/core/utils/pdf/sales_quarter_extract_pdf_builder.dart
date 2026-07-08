import 'dart:typed_data';

import 'package:flutter/material.dart' show Color;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:punto_frio_donde_angel/core/extensions/currency_extension.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/core/utils/formatters/date_format_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sales_quarter_extract_data.dart';

abstract final class _SalesQuarterExtractPdfPalette {
  static PdfColor _c(Color color) => PdfColor.fromInt(color.toARGB32());

  static final tableHeader = _c(AppDesignColors.primaryExtraLight);
  static final totalRow = _c(AppDesignColors.surfaceContainerLow);
}

/// Genera bytes PDF del extracto trimestral de ventas.
class SalesQuarterExtractPdfBuilder {
  const SalesQuarterExtractPdfBuilder();

  Future<Uint8List> build(SalesQuarterExtractData data) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _buildHeader(data),
          pw.SizedBox(height: 16),
          _buildSummary(data),
          pw.SizedBox(height: 16),
          _buildLinesSection(data),
          pw.SizedBox(height: 24),
          pw.Text(
            'Generado desde Inventary Beer App - '
            '${formatShortDateTime(data.generatedAt)}',
            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ],
      ),
    );
    return doc.save();
  }

  pw.Widget _buildHeader(SalesQuarterExtractData data) {
    final business = data.businessDisplayName.trim();
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Extracto trimestral de ventas',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        if (business.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text(business, style: const pw.TextStyle(fontSize: 11)),
        ],
        pw.SizedBox(height: 4),
        pw.Text(
          '${quarterShortLabel(data.quarter)} - '
          '${quarterRangeLabel(data.quarter)}',
          style: const pw.TextStyle(fontSize: 10),
        ),
        pw.Text(
          'Emitido: ${formatShortDateTime(data.generatedAt)}',
          style: const pw.TextStyle(fontSize: 10),
        ),
      ],
    );
  }

  pw.Widget _buildSummary(SalesQuarterExtractData data) {
    return _sectionBox(
      title: 'Resumen del trimestre',
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: pw.BoxDecoration(
            color: _SalesQuarterExtractPdfPalette.totalRow,
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Total vendido',
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                _cop(data.totalVentasCop),
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          'Ventas registradas: ${data.transactionCount}',
          style: const pw.TextStyle(fontSize: 9),
        ),
        pw.Text(
          'Lineas de producto: ${data.lineRows.length}',
          style: const pw.TextStyle(fontSize: 9),
        ),
      ],
    );
  }

  pw.Widget _buildLinesSection(SalesQuarterExtractData data) {
    if (data.lineRows.isEmpty) {
      return _sectionBox(
        title: 'Detalle de ventas',
        children: [
          pw.Text(
            'Sin movimientos en el periodo.',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      );
    }

    return _sectionBox(
      title: 'Detalle de ventas',
      children: [
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
          columnWidths: {
            0: const pw.FlexColumnWidth(1.4),
            1: const pw.FlexColumnWidth(2.2),
            2: const pw.FlexColumnWidth(1.3),
            3: const pw.FlexColumnWidth(0.6),
            4: const pw.FlexColumnWidth(1.0),
            5: const pw.FlexColumnWidth(1.0),
          },
          children: [
            pw.TableRow(
              decoration: pw.BoxDecoration(
                color: _SalesQuarterExtractPdfPalette.tableHeader,
              ),
              children: [
                _headerCell('Fecha'),
                _headerCell('Producto'),
                _headerCell('Presentacion'),
                _headerCell('Cant.'),
                _headerCell('Precio u.'),
                _headerCell('Subtotal'),
              ],
            ),
            ...data.lineRows.map(
              (row) => pw.TableRow(
                children: [
                  _cell(formatShortDateTime(row.soldAt)),
                  _cell(row.productName),
                  _cell(row.presentationLabel),
                  _cell('${row.quantity}'),
                  _amountCell(_cop(row.unitPriceCop)),
                  _amountCell(_cop(row.subtotalCop)),
                ],
              ),
            ),
            pw.TableRow(
              decoration: pw.BoxDecoration(
                color: _SalesQuarterExtractPdfPalette.totalRow,
              ),
              children: [
                _cell('Total', header: true),
                _cell('', header: true),
                _cell('', header: true),
                _cell('', header: true),
                _cell('', header: true),
                _amountCell(_cop(data.totalVentasCop), bold: true),
              ],
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _sectionBox({
    required String title,
    required List<pw.Widget> children,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  pw.Widget _headerCell(String text) => pw.Padding(
    padding: const pw.EdgeInsets.all(5),
    child: pw.Text(
      text,
      style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
    ),
  );

  pw.Widget _cell(String text, {bool header = false}) => pw.Padding(
    padding: const pw.EdgeInsets.all(4),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: header ? 8 : 7,
        fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
      ),
    ),
  );

  pw.Widget _amountCell(String text, {bool bold = false}) => pw.Padding(
    padding: const pw.EdgeInsets.all(4),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 7,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      ),
      textAlign: pw.TextAlign.right,
    ),
  );

  String _cop(int amount) => amount.toCOP;
}
