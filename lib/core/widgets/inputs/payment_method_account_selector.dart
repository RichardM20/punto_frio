import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';

import '../../../modules/financial/controllers/financial_accounts_controller.dart';

/// Método de pago ([AccountType]) y cuenta financiera del mismo tipo.
///
/// Usar en resumen de **venta** y **compra** para mantener UI y reglas alineadas
/// con [FinancialAccountsController.accountsOfType].
///
/// Comportamiento documentado:
/// - Al cambiar método de pago, limpia la cuenta seleccionada para evitar
///   valores huérfanos en el dropdown de cuentas.
/// - Si la cuenta reactiva actual deja de pertenecer al tipo elegido,
///   la normaliza a `null` en el siguiente frame.
class PaymentMethodAccountSelector extends StatelessWidget {
  const PaymentMethodAccountSelector({
    super.key,
    required this.paymentMethod,
    required this.selectedAccount,
    required this.onSelectAccount,
    required this.accountDropdownLabel,
    this.showBalanceNextToAccountName = true,
    this.routingOperation,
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

  /// Filtra cuentas según turno de caja (modelo mayor/menor); null = sin filtro extra.
  final CashShiftRoutingOperation? routingOperation;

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
                // Al cambiar el método, la cuenta previa puede quedar fuera del
                // nuevo listado y provocar error de valor inválido en el dropdown.
                onSelectAccount(null);
              }
            },
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          final fin = FinancialAccountsController.to;
          final routing = activeCashShiftRoutingContextOrNull();
          final list = routingOperation == null
              ? fin.accountsOfType(paymentMethod.value)
              : filterAccountsForCashShiftRouting(
                  accounts: fin.accounts,
                  method: paymentMethod.value,
                  operation: routingOperation!,
                  routing: routing,
                );
          final current = selectedAccount.value;
          final safeSelected = list.contains(current) ? current : null;
          if (current != null && safeSelected == null) {
            // Sincroniza estado externo cuando la cuenta ya no pertenece al tipo elegido.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              onSelectAccount(null);
            });
          }
          if (list.isEmpty) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                routingOperation == null
                    ? 'No hay cuentas de ${paymentMethod.value.displayName}. '
                        'Crea una en Inventario (panel Cuentas).'
                    : activeShiftAccountsRoutingHint(
                        method: paymentMethod.value,
                        operation: routingOperation!,
                      ),
                style: AppDesignTextStyles.regularInter13(
                  AppDesignColors.onWarning,
                ),
              ),
            );
          }
          return CustomDropdownHideUnderline(
            label: accountDropdownLabel,
            initialValue: safeSelected,
            items: list
                .map(
                  (a) => DropdownMenuItem(
                    value: a,
                    child: Text(showBalanceNextToAccountName ? a.name : a.name),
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
