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
/// - Al cambiar método de pago, selecciona la primera cuenta disponible de ese
///   tipo (según [routingOperation] si aplica).
/// - Si la cuenta reactiva actual deja de pertenecer al tipo elegido,
///   se normaliza a la primera cuenta válida del nuevo tipo.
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

  List<FinancialAccountModel> _accountsForMethod(AccountType method) {
    final fin = FinancialAccountsController.to;
    final routing = activeCashShiftRoutingContextOrNull();
    if (routingOperation == null) {
      return fin.accountsOfType(method);
    }
    return filterAccountsForCashShiftRouting(
      accounts: fin.accounts,
      method: method,
      operation: routingOperation!,
      routing: routing,
    );
  }

  void _selectDefaultAccount(List<FinancialAccountModel> list) {
    onSelectAccount(list.isNotEmpty ? list.first : null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Obx(
          () => CustomDropdownHideUnderline(
            labelText: 'Método de pago',
            initialValue: paymentMethod.value,
            items: AccountType.values
                .map(
                  (t) => DropdownMenuItem(value: t, child: Text(t.displayName)),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) {
                paymentMethod.value = v;
                _selectDefaultAccount(_accountsForMethod(v));
              }
            },
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          final fin = FinancialAccountsController.to;
          final list = routingOperation == null
              ? fin.accountsOfType(paymentMethod.value)
              : _accountsForMethod(paymentMethod.value);
          final current = selectedAccount.value;
          final safeSelected = list.contains(current) ? current : null;
          if (current != safeSelected) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _selectDefaultAccount(list);
            });
          } else if (safeSelected == null && list.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (selectedAccount.value == null) {
                _selectDefaultAccount(list);
              }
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
            labelText: accountDropdownLabel,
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
