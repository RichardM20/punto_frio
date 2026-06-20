import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

/// Selector de caja menor operativa para perfil de ayudante.
class AssistantOperatingCashDropdown extends StatelessWidget {
  const AssistantOperatingCashDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.allowEmpty = true,
    this.emptyLabel = 'Sin asignar',
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final bool allowEmpty;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final minors = minorOperatingCashAccounts(
        FinancialAccountsController.to.accounts,
      ).toList()
        ..sort((a, b) => a.name.compareTo(b.name));

      if (minors.isEmpty) {
        return Text(
          'Crea al menos una caja menor (efectivo sin «caja mayor») en Inventario → Cuentas.',
          style: AppDesignTextStyles.regularInter13(
            AppDesignColors.onWarning,
          ),
        );
      }

      final items = <DropdownMenuItem<String?>>[
        if (allowEmpty)
          DropdownMenuItem<String?>(
            value: null,
            child: Text(emptyLabel),
          ),
        for (final account in minors)
          DropdownMenuItem<String?>(
            value: account.id,
            child: Text(account.name),
          ),
      ];

      final safeValue = minors.any((a) => a.id == value) ? value : null;

      return CustomDropdownHideUnderline<String?>(
        label: 'Caja menor para cobros en efectivo',
        initialValue: safeValue,
        items: items,
        onChanged: onChanged,
      );
    });
  }
}
