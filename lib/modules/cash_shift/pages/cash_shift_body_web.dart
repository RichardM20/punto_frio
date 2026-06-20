import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shared/cash_shift_empty_screen.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_flow.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/cash_shift_closed_web.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/cash_shift_open_web.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shared/cash_shift_open_bank_info.dart';
import 'package:punto_frio_donde_angel/modules/financial/financial.dart';

/// Cuerpo web de [CashShiftPage] según estado del turno.
class CashShiftBodyWeb extends StatelessWidget {
  const CashShiftBodyWeb({super.key});

  @override
  Widget build(BuildContext context) {
    final shiftCtrl = CashShiftController.to;
    final fin = FinancialAccountsController.to;

    return Obx(() {
      if (!fin.hasMainCashAccount) {
        return CashShiftEmptyScreen(onGoToAccounts: () => Get.back<void>());
      }

      final shift = shiftCtrl.currentOpenShift.value;
      if (shift != null && shift.isOpen) {
        final main = fin.mainCashAccount;
        final openedAt = shift.openedAt;
        final bankInfo = cashShiftOpenBankInfo(shift, shiftCtrl);
        final banner = shiftCtrl.isShiftOverdue
            ? 'Turno vencido desde ${shiftCtrl.overdueShiftDateLabel ?? ''}. Debes cerrar la caja.'
            : openedAt != null
            ? 'Turno abierto desde ${formatShortDateTime(openedAt)} · ${shift.openedByName}'
            : 'Turno abierto · ${shift.openedByName}';

        return CashShiftOpenWeb(
          openedBannerText: banner,
          isOverdue: shiftCtrl.isShiftOverdue,
          isCloseLoading: shiftCtrl.isLoadingLedger.value,
          mainAccountName: main?.name ?? 'Caja mayor',
          mainAccountBalanceCop: main?.currentBalance ?? 0,
          openedByName: shift.openedByName,
          salesTotalCop: shiftCtrl.salesTotalCop,
          expensesTotalCop: shiftCtrl.expensesTotalCop,
          netTotalCop: shiftCtrl.netTotalCop,
          closedShifts: shiftCtrl.closedShifts,
          ledger: shiftCtrl.openShiftLedger.value,
          onClosePressed: startCashShiftCloseFlow,
          onViewMovementsPressed: openCashShiftMovementsFlow,
          bankAccountName: bankInfo?.accountName,
          bankOpeningBalanceCop: bankInfo?.openingBalanceCop,
          bankExpectedClosingCop: bankInfo?.expectedClosingCop,
        );
      }

      final last = shiftCtrl.lastClosedShift;
      final main = fin.mainCashAccount;
      return CashShiftClosedWeb(
        lastClosedAt: last?.closedAt,
        lastClosedBalanceCop: _mainCountedBalance(last),
        mainAccountBalanceCop: main?.currentBalance ?? 0,
        closedShifts: shiftCtrl.closedShifts,
        onOpenPressed: openCashShiftOpenFlow,
        canOpenShift: shiftCtrl.canOpenNewShift,
        openBlockedMessage: shiftCtrl.openShiftBlockedMessage,
      );
    });
  }

  int? _mainCountedBalance(CashShiftModel? last) {
    if (last == null) return null;
    return last.countedClosing[last.mainAccountId];
  }
}
