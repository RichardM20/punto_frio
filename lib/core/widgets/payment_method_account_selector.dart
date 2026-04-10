import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import '../../modules/financial/controllers/financial_accounts_controller.dart';

/// Método de pago ([AccountType]) y cuenta financiera del mismo tipo.
///
/// Usar en resumen de **venta** y **compra** para mantener UI y reglas alineadas
/// con [FinancialAccountsController.accountsOfType].
class PaymentMethodAccountSelector extends StatelessWidget {
  const PaymentMethodAccountSelector({
    super.key,
    required this.paymentMethod,
    required this.selectedAccount,
    required this.onSelectAccount,
    required this.accountDropdownLabel,
    this.showBalanceNextToAccountName = true,
  });

  /// Tipo de pago reactivo (efectivo / banco, etc.).
  final Rx<AccountType> paymentMethod;

  /// Cuenta elegida dentro del tipo actual.
  final Rx<FinancialAccountModel?> selectedAccount;

  /// Asignación al elegir cuenta en el segundo desplegable.
  final void Function(FinancialAccountModel? account) onSelectAccount;

  /// Etiqueta del segundo campo (ej. «Cuenta de cobro» en venta, «Cuenta de pago» en compra).
  final String accountDropdownLabel;

  /// Si es verdadero, cada ítem muestra `nombre · saldo.toCOP`.
  final bool showBalanceNextToAccountName;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Obx(
          () => CustomDropdownHideUnderline(
            label: 'Método de pago',
            initialValue: paymentMethod.value,
            items: AccountType.values
                .map(
                  (t) => DropdownMenuItem(value: t, child: Text(t.displayName)),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) {
                paymentMethod.value = v;
              }
            },
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          final fin = FinancialAccountsController.to;
          final list = fin.accountsOfType(paymentMethod.value);
          if (list.isEmpty) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'No hay cuentas de ${paymentMethod.value.displayName}. '
                'Crea una en Inventario (panel Cuentas).',
                style: TextStyle(color: Colors.orange.shade800, fontSize: 13),
              ),
            );
          }
          return CustomDropdownHideUnderline(
            label: accountDropdownLabel,
            initialValue: selectedAccount.value,
            items: list
                .map(
                  (a) => DropdownMenuItem(
                    value: a,
                    child: Text(
                      showBalanceNextToAccountName
                          ? '${a.name} · ${a.currentBalance.toCOP}'
                          : a.name,
                    ),
                  ),
                )
                .toList(),
            onChanged: onSelectAccount,
          );
        }),
      ],
    );
  }
}
