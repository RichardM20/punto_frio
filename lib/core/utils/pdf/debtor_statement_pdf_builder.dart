import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:punto_frio_donde_angel/core/utils/formatters/date_format_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/products/debt_line_display_utils.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Genera bytes PDF del estado de cuenta de fiados abiertos.
class DebtorStatementPdfBuilder {
  const DebtorStatementPdfBuilder();

  static final _copFormat = NumberFormat('#,###', 'es_CO');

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
            'Deudor',
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            data.debtorDisplayName,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          if (phone.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              'Teléfono: $phone',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ],
          pw.SizedBox(height: 4),
          pw.Text(
            'Registrado: $created',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryBlock(DebtorStatementData data) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(1),
      },
      children: [
        _summaryRow(
          'Saldo total pendiente',
          _formatCop(data.totalRemainingCop),
          bold: true,
        ),
        _summaryRow('Total por cobrar (abiertas)', _formatCop(data.totalDebtCop)),
        _summaryRow('Total abonado (abiertos)', _formatCop(data.totalPaidCop)),
        _summaryRow('Cuentas por cobrar con saldo', '${data.sections.length}'),
      ],
    );
  }

  pw.TableRow _summaryRow(String label, String value, {bool bold = false}) {
    final style = pw.TextStyle(
      fontSize: 10,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(label, style: style),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(value, style: style, textAlign: pw.TextAlign.right),
        ),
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
      widgets.add(_buildSectionHeader(section, index));
      widgets.add(pw.SizedBox(height: 8));
      widgets.add(_buildLinesTable(section));
      widgets.add(pw.SizedBox(height: 10));
      widgets.add(_buildPaymentsBlock(section));
    }
    return widgets;
  }

  pw.Widget _buildSectionHeader(DebtStatementSection section, int index) {
    final debt = section.debt;
    final ref = debt.id.length > 6
        ? debt.id.substring(debt.id.length - 6)
        : debt.id;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Cuenta por cobrar #$index - ref ...$ref',
          style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Cuenta del ${formatShortDateTime(debt.createdAt)} - Abierta',
          style: const pw.TextStyle(fontSize: 10),
        ),
        pw.Text(
          'Total: ${_formatCop(debt.totalAmountCop)} - '
          'Abonado: ${_formatCop(debt.paidAmountCop)} - '
          'Pendiente: ${_formatCop(debt.remainingAmountCop)}',
          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
        ),
      ],
    );
  }

  pw.Widget _buildLinesTable(DebtStatementSection section) {
    if (section.lines.isEmpty) {
      return pw.Text('Sin productos.', style: const pw.TextStyle(fontSize: 10));
    }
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
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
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
      ],
    );
  }

  pw.Widget _buildPaymentsBlock(DebtStatementSection section) {
    if (section.payments.isEmpty) {
      return pw.Text(
        'Abonos: ninguno registrado.',
        style: const pw.TextStyle(fontSize: 10),
      );
    }
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Abonos',
          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        ...section.payments.map((p) {
          final account = p.financialAccountName.trim().isNotEmpty
              ? p.financialAccountName
              : p.paymentMethodLabel;
          return pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  flex: 3,
                  child: pw.Text(
                    formatShortDateTime(p.createdAt),
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),
                pw.Expanded(
                  flex: 4,
                  child: pw.Text(
                    '$account - ${p.paymentMethodLabel}',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),
                pw.Expanded(
                  flex: 2,
                  child: pw.Text(
                    _formatCop(p.amountCop),
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                    ),
                    textAlign: pw.TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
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
        ),
      ),
    );
  }

  String _formatCop(int amount) {
    return '\$${_copFormat.format(amount).replaceAll(',', '.')}';
  }
}
