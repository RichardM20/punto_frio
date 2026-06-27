import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:punto_frio_donde_angel/core/utils/formatters/date_format_utils.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Genera PDF del estado de cuenta de un préstamo de cobra diarios.
class DailyLoanStatementPdfBuilder {
  const DailyLoanStatementPdfBuilder();

  static final _copFormat = NumberFormat('#,###', 'es_CO');

  Future<Uint8List> build(DailyLoanStatementData data) async {
    final loan = data.loan;
    final hideBreakdown = loan.hideInterestBreakdown;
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
            'Plan de cuotas',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.TableHelper.fromTextArray(
            headers: hideBreakdown
                ? ['Cuota', 'Vence', 'Total']
                : ['Cuota', 'Vence', 'Capital', 'Interés', 'Total'],
            data: data.installments
                .map(
                  (i) => hideBreakdown
                      ? [
                          '${i.installmentNumber}',
                          formatDayMonthAbbrYearEs(i.dueDate),
                          _cop(i.totalCop),
                        ]
                      : [
                          '${i.installmentNumber}',
                          formatShortDateTime(i.dueDate),
                          _cop(i.capitalCop),
                          _cop(i.interestCop),
                          _cop(i.totalCop),
                        ],
                )
                .toList(),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Abonos',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          if (data.payments.isEmpty)
            pw.Text('Sin abonos registrados.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Fecha', 'Monto', 'Capital', 'Interés', 'Cuenta'],
              data: data.payments
                  .map(
                    (p) => [
                      formatShortDateTime(p.createdAt),
                      _cop(p.amountCop),
                      _cop(p.capitalCop),
                      _cop(p.interestCop),
                      p.financialAccountName,
                    ],
                  )
                  .toList(),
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

  String _cop(int value) => '\$${_copFormat.format(value)}';
}
