import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

enum CloseShiftWizardStep3MetaLayout { column, webGrid }

/// Metadatos del paso de confirmación (período, caja mayor, operador).
class CloseShiftWizardStep3Meta extends StatelessWidget {
  const CloseShiftWizardStep3Meta({
    super.key,
    this.layout = CloseShiftWizardStep3MetaLayout.column,
  });

  final CloseShiftWizardStep3MetaLayout layout;

  @override
  Widget build(BuildContext context) {
    final shift = CashShiftController.to.currentOpenShift.value;
    final items = [
      CloseShiftWizardStep3MetaItem(
        label: 'Período',
        value: CloseShiftWizardDisplayUtils.periodLabel(
          openedAt: shift?.openedAt,
          untilNow: true,
        ),
      ),
      CloseShiftWizardStep3MetaItem(
        label: 'Caja mayor',
        value: _mainAccountLabel(shift?.mainAccountId),
        showMainBadge: true,
      ),
      CloseShiftWizardStep3MetaItem(
        label: 'Cerrado por',
        value: _operatorLabel(),
      ),
    ];

    if (layout == CloseShiftWizardStep3MetaLayout.webGrid) {
      return Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: CloseShiftWizardStep3MetaTile(item: items[0])),
              const SizedBox(width: 16),
              Expanded(child: CloseShiftWizardStep3MetaTile(item: items[1])),
            ],
          ),
          const SizedBox(height: 12),
          CloseShiftWizardStep3MetaTile(item: items[2]),
        ],
      );
    }

    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          CloseShiftWizardStep3MetaTile(item: items[i]),
        ],
      ],
    );
  }

  String _operatorLabel() {
    final name = UserSessionStorageService.instance.userName.trim();
    return name.isEmpty ? 'Operador' : name;
  }

  String _mainAccountLabel(String? mainAccountId) {
    if (mainAccountId == null || mainAccountId.isEmpty) return '-';
    if (!Get.isRegistered<FinancialAccountsController>()) return '-';
    for (final account in FinancialAccountsController.to.accounts) {
      if (account.id == mainAccountId) return account.name;
    }
    return '-';
  }
}

class CloseShiftWizardStep3MetaItem {
  const CloseShiftWizardStep3MetaItem({
    required this.label,
    required this.value,
    this.showMainBadge = false,
  });

  final String label;
  final String value;
  final bool showMainBadge;
}

class CloseShiftWizardStep3MetaTile extends StatelessWidget {
  const CloseShiftWizardStep3MetaTile({super.key, required this.item});

  final CloseShiftWizardStep3MetaItem item;

  @override
  Widget build(BuildContext context) {
    final showBadge =
        item.showMainBadge && item.value.isNotEmpty && item.value != '-';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.label,
            style: AppDesignTextStyles.semiboldInter12(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          if (showBadge)
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppDesignColors.primaryExtraLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'CAJA MAYOR',
                    style: AppDesignTextStyles.semiboldInter11(
                      AppDesignColors.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.value,
                    style: AppDesignTextStyles.semiboldInter14(
                      AppDesignColors.onSurface,
                    ),
                  ),
                ),
              ],
            )
          else
            Text(
              item.value,
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurface,
              ),
            ),
        ],
      ),
    );
  }
}
