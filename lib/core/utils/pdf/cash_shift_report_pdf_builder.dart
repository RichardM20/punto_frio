import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:punto_frio_donde_angel/core/extensions/currency_extension.dart';
import 'package:punto_frio_donde_angel/core/utils/formatters/currency_format_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/formatters/date_format_utils.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Genera bytes PDF del Reporte Z de cierre de caja.
class CashShiftReportPdfBuilder {
  const CashShiftReportPdfBuilder();

  Future<Uint8List> build(CashShiftReportData data) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _buildHeader(data),
          pw.SizedBox(height: 16),
          _buildPeriodBlock(data),
          pw.SizedBox(height: 16),
          _buildSalesBlock(data),
          pw.SizedBox(height: 16),
          _buildOtherMovementsBlock(data),
          pw.SizedBox(height: 16),
          _buildArqueoBlock(data),
          if (data.bankReconciliation != null) ...[
            pw.SizedBox(height: 16),
            _buildBankReconciliationBlock(data.bankReconciliation!),
          ],
          if (data.notes != null && data.notes!.trim().isNotEmpty) ...[
            pw.SizedBox(height: 16),
            _buildNotesBlock(data.notes!.trim()),
          ],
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

  pw.Widget _buildHeader(CashShiftReportData data) {
    final business = data.businessDisplayName.trim();
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Reporte Z - Cierre de caja',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        if (business.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text(business, style: const pw.TextStyle(fontSize: 11)),
        ],
        pw.SizedBox(height: 4),
        pw.Text(
          'Turno: ${data.shiftId}',
          style: const pw.TextStyle(fontSize: 10),
        ),
        pw.Text(
          'Emitido: ${formatShortDateTime(data.generatedAt)}',
          style: const pw.TextStyle(fontSize: 10),
        ),
      ],
    );
  }

  pw.Widget _buildPeriodBlock(CashShiftReportData data) {
    return _sectionBox(
      title: 'Período del turno',
      children: [
        _detailRow(
          'Apertura',
          data.openedAt != null
              ? formatShortDateTime(data.openedAt!)
              : '-',
        ),
        _detailRow(
          'Cierre',
          data.closedAt != null
              ? formatShortDateTime(data.closedAt!)
              : '-',
        ),
        _detailRow('Abierto por', data.openedByName),
        _detailRow('Cerrado por', data.closedByName),
      ],
    );
  }

  pw.Widget _buildSalesBlock(CashShiftReportData data) {
    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColors.grey200),
        children: [
          _tableHeaderCell('Cuenta / método'),
          _tableHeaderCell('Monto'),
        ],
      ),
    ];

    final accountEntries = data.salesByAccountName.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    for (final entry in accountEntries) {
      rows.add(
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(6),
              child: pw.Text(entry.key, style: const pw.TextStyle(fontSize: 10)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(6),
              child: pw.Text(
                _formatCop(entry.value),
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
          ],
        ),
      );
    }

    if (accountEntries.isEmpty) {
      final methodEntries = data.salesByPaymentMethodLabel.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));
      for (final entry in methodEntries) {
        rows.add(
          pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(
                  entry.key,
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(
                  _formatCop(entry.value),
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
            ],
          ),
        );
      }
    }

    rows.add(
      pw.TableRow(
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.all(6),
            child: pw.Text(
              'Total ventas',
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.all(6),
            child: pw.Text(
              _formatCop(data.salesTotalCop),
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    return _sectionBox(
      title: 'Ventas del turno',
      children: [
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
          columnWidths: {
            0: const pw.FlexColumnWidth(2),
            1: const pw.FlexColumnWidth(1),
          },
          children: rows,
        ),
        if (data.cancelledSalesCount > 0)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 6),
            child: pw.Text(
              'Ventas anuladas: ${data.cancelledSalesCount}',
              style: const pw.TextStyle(fontSize: 9),
            ),
          ),
      ],
    );
  }

  pw.Widget _buildOtherMovementsBlock(CashShiftReportData data) {
    return _sectionBox(
      title: 'Otros movimientos',
      children: [
        _detailRow('Gastos operativos', formatSignedCopWithPrefix(-data.operationalExpensesCop)),
        _detailRow('Compras', formatSignedCopWithPrefix(-data.purchasesCop)),
        _detailRow('Pagos proveedor', formatSignedCopWithPrefix(-data.supplierPaymentsCop)),
        _detailRow('Ingresos de saldo', _formatCop(data.externalCreditsCop)),
        _detailRow('Abonos fiado', _formatCop(data.debtPaymentsCop)),
        _detailRow(
          'Retiros ganancia dueño',
          formatSignedCopWithPrefix(-data.ownerWithdrawalsCop),
        ),
        _detailRow('Transferencias entrantes', _formatCop(data.transfersInCop)),
        _detailRow('Transferencias salientes', formatSignedCopWithPrefix(-data.transfersOutCop)),
      ],
    );
  }

  pw.Widget _buildArqueoBlock(CashShiftReportData data) {
    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColors.grey200),
        children: [
          _tableHeaderCell('Cuenta'),
          _tableHeaderCell('Esperado'),
          _tableHeaderCell('Contado'),
          _tableHeaderCell('Diferencia'),
        ],
      ),
    ];

    for (final row in data.arqueoRows) {
      rows.add(
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(6),
              child: pw.Text(
                row.isMainAccount ? '${row.accountName} (mayor)' : row.accountName,
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(6),
              child: pw.Text(
                _formatCop(row.expectedCop),
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(6),
              child: pw.Text(
                _formatCop(row.countedCop),
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(6),
              child: pw.Text(
                formatSignedCopWithPrefix(row.varianceCop),
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
          ],
        ),
      );
    }

    return _sectionBox(
      title: 'Arqueo de efectivo',
      children: [
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
          columnWidths: {
            0: const pw.FlexColumnWidth(2),
            1: const pw.FlexColumnWidth(1),
            2: const pw.FlexColumnWidth(1),
            3: const pw.FlexColumnWidth(1),
          },
          children: rows,
        ),
        pw.SizedBox(height: 8),
        _detailRow(
          'Total en ${data.mainAccountName}',
          _formatCop(data.mainAccountCountedCop),
          bold: true,
        ),
        _detailRow(
          'Diferencia total',
          formatSignedCopWithPrefix(data.totalVarianceCop),
          bold: true,
        ),
      ],
    );
  }

  pw.Widget _buildBankReconciliationBlock(
    CashShiftReportBankReconciliation reconciliation,
  ) {
    return _sectionBox(
      title: 'Conciliación bancaria - ${reconciliation.accountName}',
      children: [
        _detailRow('Apertura (app)', _formatCop(reconciliation.openingBalanceCop)),
        _detailRow('Neto del día (según movimientos)', _formatCop(reconciliation.netMovementCop)),
        _detailRow('Esperado al cierre', _formatCop(reconciliation.expectedClosingCop)),
        _detailRow('Saldo app al cierre', _formatCop(reconciliation.closingBalanceCop)),
        _detailRow(
          'Diferencia',
          formatSignedCopWithPrefix(reconciliation.varianceCop),
          bold: true,
        ),
      ],
    );
  }

  pw.Widget _buildNotesBlock(String notes) {
    return _sectionBox(
      title: 'Notas del cajero',
      children: [
        pw.Text(notes, style: const pw.TextStyle(fontSize: 10)),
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
        style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  String _formatCop(int amount) => amount.toCOP;
}
