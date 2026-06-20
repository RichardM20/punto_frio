import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_shift_movements.dart';

/// Modal web con movimientos del turno abierto.
class ModalCashShiftMovementsWeb extends StatelessWidget {
  const ModalCashShiftMovementsWeb({
    super.key,
    required this.ledger,
  });

  final CashShiftLedgerSummary? ledger;

  @override
  Widget build(BuildContext context) {
    return CustomAlertDialog(
      title: 'Movimientos del turno',
      showCancelButton: false,
      saveButtonLabel: 'CERRAR',
      onSave: () => Get.back<void>(),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 420),
        child: SingleChildScrollView(
          child: CashShiftShiftMovementsBody(ledger: ledger),
        ),
      ),
    );
  }
}
