import 'dart:typed_data';

import 'package:flutter/material.dart' show Color;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/daily_loan_statement_schedule_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/formatters/date_format_utils.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Colores PDF alineados con [AppDesignColors] (paquete `pdf` no usa Flutter).
abstract final class _DailyLoanStatementPdfPalette {
  static PdfColor _c(Color color) => PdfColor.fromInt(color.toARGB32());

  static final tableHeader = _c(AppDesignColors.primary);
  static final totalRow = _c(AppDesignColors.errorLight);
}

/// Genera PDF del estado de cuenta de un préstamo de cobra diarios.
class DailyLoanStatementPdfBuilder {
  const DailyLoanStatementPdfBuilder();

  static final _copFormat = NumberFormat('#,###', 'es_CO');

  Future<Uint8List> build(DailyLoanStatementData data) async {
    final loan = data.loan;
    final hideBreakdown = loan.hideInterestBreakdown;
    final scheduleRows = buildDailyLoanStatementScheduleRows(
      installments: data.installments,
      payments: data.payments,
      totalDueCop: loan.totalDueCop,
    );

    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Text(
            'Estado de cuenta — Cobra diarios',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Deudor: ${data.loan.borrowerName}'),
          if (data.borrower?.phone.isNotEmpty == true)
            pw.Text('Teléfono: ${data.borrower!.phone}'),
          if (data.borrower?.address.isNotEmpty == true)
            pw.Text('Dirección: ${data.borrower!.address}'),
          pw.SizedBox(height: 12),
          if (hideBreakdown) ...[
            pw.Text('Total pactado: ${_cop(loan.totalDueCop)}'),
          ] else ...[
            pw.Text('Capital: ${_cop(loan.principalCop)}'),
            pw.Text('Interés: ${_cop(loan.totalInterestCop)}'),
            pw.Text('Total: ${_cop(loan.totalDueCop)}'),
          ],
          pw.Text('Pagado: ${_cop(loan.paidAmountCop)}'),
          pw.Text('Pendiente: ${_cop(loan.remainingAmountCop)}'),
          pw.SizedBox(height: 16),
          pw.Text(
            'Estado de pagos',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          if (scheduleRows.isEmpty)
            pw.Text('Sin cuotas registradas.')
          else
            _buildScheduleTable(
              rows: scheduleRows,
              totalPaidCop: loan.paidAmountCop,
              remainingAmountCop: loan.remainingAmountCop,
              showInterestPercent: !hideBreakdown,
              interestRatePercent: loan.interestRatePercent,
            ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Saldo pendiente = Total del prestamo - abonos acumulados',
            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 24),
          pw.Text(
            'Generado: ${formatShortDateTime(data.generatedAt)}',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );
    return doc.save();
  }

  pw.Widget _buildScheduleTable({
    required List<DailyLoanStatementScheduleRow> rows,
    required int totalPaidCop,
    required int remainingAmountCop,
    required bool showInterestPercent,
    required double interestRatePercent,
  }) {
    final interestPercentLabel = interestRatePercent > 0
        ? '${interestRatePercent.toStringAsFixed(0)}%'
        : '-';

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: showInterestPercent
          ? {
              0: const pw.FlexColumnWidth(1.3),
              1: const pw.FlexColumnWidth(1),
              2: const pw.FlexColumnWidth(0.8),
              3: const pw.FlexColumnWidth(1.4),
              4: const pw.FlexColumnWidth(1),
              5: const pw.FlexColumnWidth(1.1),
            }
          : {
              0: const pw.FlexColumnWidth(1.4),
              1: const pw.FlexColumnWidth(1.1),
              2: const pw.FlexColumnWidth(1.4),
              3: const pw.FlexColumnWidth(1.1),
              4: const pw.FlexColumnWidth(1.2),
            },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(
            color: _DailyLoanStatementPdfPalette.tableHeader,
          ),
          children: [
            _tableHeaderCell('Fecha cuota'),
            _tableHeaderCell('Cuota'),
            if (showInterestPercent) _tableHeaderCell('Interes %'),
            _tableHeaderCell('Fecha abono'),
            _tableHeaderCell('Abono'),
            _tableHeaderCell('Saldo pendiente'),
          ],
        ),
        ...rows.map((row) {
          return pw.TableRow(
            children: [
              _cell(formatDayMonthAbbrYearEs(row.dueDate)),
              _amountCell(_cop(row.installmentAmountCop)),
              if (showInterestPercent) _cell(interestPercentLabel),
              _cell(
                row.paymentDate != null
                    ? formatPdfPaymentDateTime(row.paymentDate!)
                    : '-',
              ),
              _amountCell(
                row.appliedPaymentCop > 0 ? _cop(row.appliedPaymentCop) : '-',
              ),
              _amountCell(_cop(row.remainingBalanceCop), bold: true),
            ],
          );
        }),
        pw.TableRow(
          decoration: pw.BoxDecoration(
            color: _DailyLoanStatementPdfPalette.totalRow,
          ),
          children: [
            _cell('Total abonado', header: true),
            _cell('', header: true),
            if (showInterestPercent) _cell('', header: true),
            _cell('', header: true),
            _amountCell(_cop(totalPaidCop), bold: true),
            _amountCell(_cop(remainingAmountCop), bold: true),
          ],
        ),
      ],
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

  String _cop(int value) => '\$${_copFormat.format(value)}';
}
