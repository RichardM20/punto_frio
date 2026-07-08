import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_close_reminder_card.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_open_main_account_card.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_open_bank_account_card.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_open_status_banner.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_recent_closed_panel.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_shift_movements.dart';

class CashShiftOpenWeb extends StatelessWidget {
  const CashShiftOpenWeb({
    super.key,
    required this.openedBannerText,
    required this.mainAccountName,
    required this.mainAccountBalanceCop,
    required this.openedByName,
    required this.salesTotalCop,
    required this.expensesTotalCop,
    required this.netTotalCop,
    required this.closedShifts,
    required this.ledger,
    required this.onClosePressed,
    required this.onViewMovementsPressed,
    this.isCloseLoading = false,
    this.isOverdue = false,
    this.bankAccountName,
    this.bankOpeningBalanceCop,
    this.bankExpectedClosingCop,
  });

  final String openedBannerText;
  final String mainAccountName;
  final int mainAccountBalanceCop;
  final String openedByName;
  final int salesTotalCop;
  final int expensesTotalCop;
  final int netTotalCop;
  final List<CashShiftModel> closedShifts;
  final CashShiftLedgerSummary? ledger;
  final VoidCallback onClosePressed;
  final VoidCallback onViewMovementsPressed;
  final bool isCloseLoading;
  final bool isOverdue;
  final String? bankAccountName;
  final int? bankOpeningBalanceCop;
  final int? bankExpectedClosingCop;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 970),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    spacing: 20,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CashShiftOpenStatusBanner(
                        text: openedBannerText,
                        isOverdue: isOverdue,
                      ),
                      CashShiftOpenMainAccountCard(
                        style: CashShiftOpenMainAccountCardStyle.web,
                        mainAccountName: mainAccountName,
                        mainAccountBalanceCop: mainAccountBalanceCop,
                        openedByName: openedByName,
                        salesTotalCop: salesTotalCop,
                        expensesTotalCop: expensesTotalCop,
                        netTotalCop: netTotalCop,
                      ),
                      if (bankAccountName != null &&
                          bankOpeningBalanceCop != null) ...[
                        CashShiftOpenBankAccountCard(
                          bankAccountName: bankAccountName!,
                          openingBalanceCop: bankOpeningBalanceCop!,
                          expectedClosingCop: bankExpectedClosingCop,
                        ),
                      ],

                      Row(
                        spacing: 12,
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              label: 'Cerrar caja',
                              icon: Icons.lock_outline,
                              onPressed: isCloseLoading ? null : onClosePressed,
                              isLoading: isCloseLoading,
                              height: 48,
                            ),
                          ),
                          Expanded(
                            child: OutlinedPrimaryButton(
                              label: 'Ver movimientos del turno',
                              icon: Icons.receipt_long,
                              onPressed: onViewMovementsPressed,
                              height: 48,
                            ),
                          ),
                        ],
                      ),
                      const CashShiftCloseReminderCard(),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Column(
                    spacing: 20,
                    children: [
                      CashShiftRecentClosedPanel(closedShifts: closedShifts),
                      CashShiftShiftMovementsPanel(ledger: ledger),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
