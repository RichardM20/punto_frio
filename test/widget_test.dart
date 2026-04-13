import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/balance_transfer/widgets/transfer_card.dart';

/// Widgets del módulo de transferencias de saldo ([docs/ROADMAP_BALANCE_TRANSFERS.md]).
void main() {
  testWidgets('TransferCard muestra cuentas, monto COP y registrado por', (tester) async {
    final transfer = BalanceTransferRecord(
      id: '1',
      userId: 'u',
      fromAccountId: 'f',
      toAccountId: 't',
      amountCop: 50000,
      performedByName: 'Ana',
      fromAccountName: 'Banco',
      toAccountName: 'Caja',
      note: 'Retiro',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TransferCard(transfer: transfer)),
      ),
    );
    expect(find.textContaining('Banco -> Caja'), findsOneWidget);
    expect(find.textContaining(r'$50.000'), findsOneWidget);
    expect(find.text('Registrado por: Ana'), findsOneWidget);
    expect(find.textContaining('Nota: Retiro'), findsOneWidget);
  });

  testWidgets('TransferCard sin fecha ni nombres usa ids y etiqueta de fecha', (tester) async {
    final transfer = BalanceTransferRecord(
      id: '1',
      userId: 'u',
      fromAccountId: 'acc_from',
      toAccountId: 'acc_to',
      amountCop: 1,
      performedByName: 'X',
    );
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TransferCard(transfer: transfer))),
    );
    expect(find.text('Fecha pendiente'), findsOneWidget);
    expect(find.textContaining('acc_from -> acc_to'), findsOneWidget);
  });
}
