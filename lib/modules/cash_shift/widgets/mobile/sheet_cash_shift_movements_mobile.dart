import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_loading_dialog.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_shift_movements.dart';

/// Sheet mobile con movimientos del turno abierto.
class SheetCashShiftMovementsMobile extends StatelessWidget {
  const SheetCashShiftMovementsMobile({
    super.key,
    required this.ledger,
  });

  final CashShiftLedgerSummary? ledger;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.75;

    return RoundedDraggableSheetShell(
      maxHeight: maxHeight,
      title: 'Movimientos del turno',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        children: [
          CashShiftShiftMovementsBody(ledger: ledger),
        ],
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: PrimaryButton(
          label: 'Cerrar',
          icon: Icons.close,
          onPressed: () => Get.back<void>(),
          height: 48,
        ),
      ),
    );
  }
}

void openSheetCashShiftMovementsMobile({required CashShiftLedgerSummary? ledger}) {
  openCashShiftSheet(SheetCashShiftMovementsMobile(ledger: ledger));
}
