import 'dart:typed_data';

import 'package:flutter/material.dart' show Color;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:punto_frio_donde_angel/core/extensions/currency_extension.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/core/utils/formatters/date_format_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/products/debt_line_display_utils.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Colores PDF alineados con [AppDesignColors] (paquete `pdf` no usa Flutter).
abstract final class _DebtorStatementPdfPalette {
  static PdfColor _c(Color color) => PdfColor.fromInt(color.toARGB32());

  static final tableHeader = _c(AppDesignColors.primary);
  static final totalRow = _c(AppDesignColors.errorLight);
}

/// Genera bytes PDF del estado de cuenta de fiados abiertos.
class DebtorStatementPdfBuilder {
  const DebtorStatementPdfBuilder();

  /// Construye el documento PDF.
  Future<Uint8List> build(DebtorStatementData data) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _buildHeader(data),
          pw.SizedBox(height: 16),
          _buildDebtorBlock(data),
          pw.SizedBox(height: 16),
          _buildSummaryBlock(data),
          ..._buildDebtSections(data),
          pw.SizedBox(height: 24),
          pw.Text(
            'Generado desde Inventary Beer App - ${formatShortDateTime(data.generatedAt)}',
            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ],
      ),
    );
    return doc.save();
  }

  pw.Widget _buildHeader(DebtorStatementData data) {
    final business = data.businessDisplayName.trim();
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Estado de cuenta',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        if (business.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text(business, style: const pw.TextStyle(fontSize: 11)),
        ],
        pw.SizedBox(height: 4),
        pw.Text(
          'Emitido: ${formatShortDateTime(data.generatedAt)}',
          style: const pw.TextStyle(fontSize: 10),
        ),
      ],
    );
  }

  pw.Widget _buildDebtorBlock(DebtorStatementData data) {
    final debtor = data.debtor;
    final phone = debtor?.phone.trim() ?? '';
    final created = debtor != null
        ? formatShortDateTime(debtor.createdAt)
        : '-';
    return _sectionBox(
      title: 'Deudor',
      children: [
        pw.Text(
          data.debtorDisplayName,
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        if (phone.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text('Teléfono: $phone', style: const pw.TextStyle(fontSize: 10)),
        ],
        pw.SizedBox(height: 4),
        pw.Text(
          'Registrado: $created',
          style: const pw.TextStyle(fontSize: 10),
        ),
      ],
    );
  }

  pw.Widget _buildSummaryBlock(DebtorStatementData data) {
    final accountCount = data.sections.length;
    final accountLabel = accountCount == 1
        ? '1 cuenta por cobrar con saldo'
        : '$accountCount cuentas por cobrar con saldo';

    return _sectionBox(
      title: 'Resumen general',
      children: [
        _detailRow('Total de la deuda', _formatCop(data.totalDebtCop)),
        _detailRow('Total abonado', '- ${_formatCop(data.totalPaidCop)}'),
        pw.SizedBox(height: 4),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: pw.BoxDecoration(
            color: _DebtorStatementPdfPalette.totalRow,
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Saldo pendiente',
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                _formatCop(data.totalRemainingCop),
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          'Saldo pendiente = Total de la deuda - Total abonado',
          style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
        if (accountCount > 0) ...[
          pw.SizedBox(height: 4),
          pw.Text(
            accountLabel,
            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ],
      ],
    );
  }

  List<pw.Widget> _buildDebtSections(DebtorStatementData data) {
    if (data.sections.isEmpty) {
      return [
        pw.SizedBox(height: 16),
        pw.Text(
          'No hay cuentas por cobrar abiertas con saldo.',
          style: const pw.TextStyle(fontSize: 11),
        ),
      ];
    }
    final widgets = <pw.Widget>[];
    var index = 0;
    for (final section in data.sections) {
      index++;
      widgets.add(pw.SizedBox(height: 20));
      widgets.add(_buildDebtSectionBox(section, index));
    }
    return widgets;
  }

  pw.Widget _buildDebtSectionBox(DebtStatementSection section, int index) {
    final debt = section.debt;
    final ref = debt.id.length > 6
        ? debt.id.substring(debt.id.length - 6)
        : debt.id;

    return _sectionBox(
      title: 'Cuenta #$index - ${formatShortDateTime(debt.createdAt)}',
      children: [
        pw.Text(
          'Ref. ...$ref - Abierta',
          style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 10),
        _buildDebtAmountsTable(debt),
        pw.SizedBox(height: 12),
        pw.Text(
          'Productos fiados',
          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        _buildLinesTable(section),
        pw.SizedBox(height: 12),
        pw.Text(
          'Abonos',
          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        _buildPaymentsTable(section),
      ],
    );
  }

  pw.Widget _buildDebtAmountsTable(DebtModel debt) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(1),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(1),
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(
            color: _DebtorStatementPdfPalette.tableHeader,
          ),
          children: [
            _tableHeaderCell('Total de la deuda'),
            _tableHeaderCell('Abonado'),
            _tableHeaderCell('Pendiente'),
          ],
        ),
        pw.TableRow(
          children: [
            _amountCell(_formatCop(debt.totalAmountCop)),
            _amountCell(_formatCop(debt.paidAmountCop)),
            _amountCell(_formatCop(debt.remainingAmountCop), bold: true),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildLinesTable(DebtStatementSection section) {
    final debt = section.debt;
    if (section.lines.isEmpty) {
      return pw.Text('Sin productos.', style: const pw.TextStyle(fontSize: 10));
    }

    final linesSubtotal = section.lines.fold<int>(
      0,
      (sum, line) => sum + line.lineTotalCop,
    );
    final subtotalCop = debt.totalAmountCop > 0
        ? debt.totalAmountCop
        : linesSubtotal;

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(2),
        2: const pw.FlexColumnWidth(1),
        3: const pw.FlexColumnWidth(1.2),
        4: const pw.FlexColumnWidth(1.2),
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(
            color: _DebtorStatementPdfPalette.tableHeader,
          ),
          children: [
            _cell('Producto', header: true),
            _cell('Detalle', header: true),
            _cell('Cant.', header: true),
            _cell('P. unit.', header: true),
            _cell('Subtotal', header: true),
          ],
        ),
        ...section.lines.map((line) {
          return pw.TableRow(
            children: [
              _cell(line.productNameSnapshot),
              _cell(debtLineModelSubtitle(line)),
              _cell('${line.quantity}'),
              _cell(_formatCop(line.unitPriceCop)),
              _cell(_formatCop(line.lineTotalCop)),
            ],
          );
        }),
        pw.TableRow(
          decoration: pw.BoxDecoration(
            color: _DebtorStatementPdfPalette.totalRow,
          ),
          children: [
            _cell('Subtotal productos'),
            _cell(''),
            _cell(''),
            _cell(_formatCop(subtotalCop)),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildPaymentsTable(DebtStatementSection section) {
    final debt = section.debt;
    if (section.payments.isEmpty) {
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Sin abonos registrados.',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 6),
          _detailRow('Total abonado en esta cuenta', _formatCop(0)),
        ],
      );
    }

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(3),
        2: const pw.FlexColumnWidth(1.2),
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(
            color: _DebtorStatementPdfPalette.tableHeader,
          ),
          children: [
            _tableHeaderCell('Fecha'),
            _tableHeaderCell('Cuenta / método'),
            _tableHeaderCell('Monto'),
          ],
        ),
        ...section.payments.map((p) {
          final account = p.financialAccountName.trim().isNotEmpty
              ? p.financialAccountName
              : p.paymentMethodLabel;
          final methodSuffix = p.financialAccountName.trim().isNotEmpty
              ? ' - ${p.paymentMethodLabel}'
              : '';
          return pw.TableRow(
            children: [
              _cell(formatShortDateTime(p.createdAt)),
              _cell('$account$methodSuffix'),
              _amountCell(_formatCop(p.amountCop)),
            ],
          );
        }),
        pw.TableRow(
          decoration: pw.BoxDecoration(
            color: _DebtorStatementPdfPalette.totalRow,
          ),
          children: [
            _cell('Total abonado en esta cuenta', header: true),
            _cell('', header: true),
            _cell(_formatCop(debt.paidAmountCop), header: true),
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

  pw.Widget _detailRow(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _tableHeaderCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  pw.Widget _amountCell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
        textAlign: pw.TextAlign.right,
      ),
    );
  }

  pw.Widget _cell(String text, {bool header = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: header ? 9 : 8,
          fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: header ? PdfColors.white : null,
        ),
      ),
    );
  }

  String _formatCop(int amount) => amount.toCOP;
}
