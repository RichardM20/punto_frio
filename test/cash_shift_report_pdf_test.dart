import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/pdf/cash_shift_report_pdf_builder.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

void main() {
  test('CashShiftReportPdfBuilder produces valid PDF bytes', () async {
    final data = CashShiftReportData(
      generatedAt: DateTime(2026, 6, 16, 22, 30),
      businessDisplayName: 'Punto Frío',
      shiftId: 'shift_test_001',
      openedAt: DateTime(2026, 6, 16, 8, 0),
      closedAt: DateTime(2026, 6, 16, 22, 30),
      openedByName: 'Ángel',
      closedByName: 'Ángel',
      mainAccountName: 'Caja principal',
      mainAccountCountedCop: 1218000,
      salesTotalCop: 450000,
      salesByAccountName: const {
        'Caja principal': 400000,
        'Banco': 50000,
      },
      salesByPaymentMethodLabel: const {
        'Efectivo': 400000,
        'Transferencia': 50000,
      },
      operationalExpensesCop: 32000,
      purchasesCop: 0,
      supplierPaymentsCop: 0,
      externalCreditsCop: 0,
      debtPaymentsCop: 0,
      ownerWithdrawalsCop: 0,
      transfersInCop: 0,
      transfersOutCop: 0,
      arqueoRows: const [
        CashShiftReportArqueoRow(
          accountName: 'Caja POS',
          isMainAccount: false,
          expectedCop: 50000,
          countedCop: 35000,
          varianceCop: -15000,
        ),
      ],
      bankReconciliation: const CashShiftReportBankReconciliation(
        accountName: 'Nequi',
        openingBalanceCop: 150000,
        expectedClosingCop: 200000,
        closingBalanceCop: 198000,
        varianceCop: -2000,
      ),
      notes: 'Faltante menor en caja auxiliar.',
    );

    final bytes = await const CashShiftReportPdfBuilder().build(data);

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
