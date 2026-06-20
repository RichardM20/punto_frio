import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_close_reminder_card.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_open_kpi_stats.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_open_main_account_card.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_open_bank_account_card.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_open/cash_shift_open_status_banner.dart';

class CashShiftOpenMobile extends StatelessWidget {
  const CashShiftOpenMobile({
    super.key,
    required this.openedBannerText,
    required this.mainAccountName,
    required this.mainAccountBalanceCop,
    required this.salesTotalCop,
    required this.expensesTotalCop,
    required this.netTotalCop,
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
  final int salesTotalCop;
  final int expensesTotalCop;
  final int netTotalCop;
  final VoidCallback onClosePressed;
  final VoidCallback onViewMovementsPressed;
  final bool isCloseLoading;
  final bool isOverdue;
  final String? bankAccountName;
  final int? bankOpeningBalanceCop;
  final int? bankExpectedClosingCop;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CashShiftOpenStatusBanner(
            text: openedBannerText,
            isOverdue: isOverdue,
          ),
          const SizedBox(height: 20),
          CashShiftOpenMainAccountCard(
            style: CashShiftOpenMainAccountCardStyle.mobile,
            mainAccountName: mainAccountName,
            mainAccountBalanceCop: mainAccountBalanceCop,
          ),
          if (bankAccountName != null && bankOpeningBalanceCop != null) ...[
            const SizedBox(height: 16),
            CashShiftOpenBankAccountCard(
              bankAccountName: bankAccountName!,
              openingBalanceCop: bankOpeningBalanceCop!,
              expectedClosingCop: bankExpectedClosingCop,
            ),
          ],
          const SizedBox(height: 20),
          CashShiftOpenKpiChips(
            salesTotalCop: salesTotalCop,
            expensesTotalCop: expensesTotalCop,
            netTotalCop: netTotalCop,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Cerrar caja',
            icon: Icons.lock_outline,
            onPressed: isCloseLoading ? null : onClosePressed,
            isLoading: isCloseLoading,
            height: 48,
          ),
          const SizedBox(height: 12),
          Center(
            child: InkWell(
              onTap: onViewMovementsPressed,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                child: Text(
                  'Ver movimientos del turno',
                  style: AppDesignTextStyles.semiboldInter14(
                    AppDesignColors.primary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const CashShiftCloseReminderCard(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
