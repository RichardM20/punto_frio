import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/widgets/buttons/custom_botton.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/cash_shift_closed_mobile.dart';

void main() {
  testWidgets('CashShiftClosedMobile deshabilita abrir y muestra aviso', (
    tester,
  ) async {
    const blockedMessage =
        'Solo puedes abrir un nuevo turno a partir del 18 jun 2026.';

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CashShiftClosedMobile(
            mainAccountBalanceCop: 100_000,
            closedShifts: [],
            onOpenPressed: _noop,
            canOpenShift: false,
            openBlockedMessage: blockedMessage,
          ),
        ),
      ),
    );

    expect(find.text('Abrir caja'), findsOneWidget);
    expect(find.textContaining('Solo puedes abrir'), findsOneWidget);
    expect(find.byIcon(Icons.schedule), findsOneWidget);

    final primary = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
    expect(primary.onPressed, isNull);
  });

  testWidgets('CashShiftClosedMobile permite abrir sin mensaje de bloqueo', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CashShiftClosedMobile(
            mainAccountBalanceCop: 50_000,
            closedShifts: const [],
            onOpenPressed: () {},
          ),
        ),
      ),
    );

    expect(find.text('Historial de turnos'), findsOneWidget);
    expect(find.byIcon(Icons.schedule), findsNothing);

    final primary = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
    expect(primary.onPressed, isNotNull);
  });
}

void _noop() {}
