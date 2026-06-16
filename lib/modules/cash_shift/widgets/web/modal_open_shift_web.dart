import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';
import 'package:punto_frio_donde_angel/modules/financial/financial.dart';

class ModalOpenShiftWeb extends StatefulWidget {
  const ModalOpenShiftWeb({super.key});

  @override
  State<ModalOpenShiftWeb> createState() => _ModalOpenShiftWebState();
}

class _ModalOpenShiftWebState extends State<ModalOpenShiftWeb> {
  final Map<String, TextEditingController> _controllers = {};
  bool _saving = false;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(String accountId, int balance) {
    return _controllers.putIfAbsent(
      accountId,
      () => TextEditingController(text: balance.toString()),
    );
  }

  Future<void> _submit() async {
    final fin = FinancialAccountsController.to;
    final main = fin.mainCashAccount;
    if (main == null) return;

    final balances = <String, int>{};
    for (final account in fin.accountsOfType(AccountType.cash)) {
      final amount =
          extractNumbersOnly(_controllerFor(account.id, account.currentBalance).text) ??
          0;
      balances[account.id] = amount;
    }

    setState(() => _saving = true);
    final shiftId = await CashShiftController.to.openShift(
      mainAccountId: main.id,
      openingBalances: balances,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (shiftId != null) {
      Get.back<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fin = FinancialAccountsController.to;
    final cashAccounts = fin.accountsOfType(AccountType.cash);
    final hasOpen = CashShiftController.to.hasOpenShift;

    return CustomAlertDialog(
      title: 'Abrir caja',
      cancelButtonLabel: 'Cancelar',
      saveButtonLabel: 'Abrir turno',
      isLoading: _saving,
      onSave: hasOpen || _saving ? null : _submit,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppDesignColors.primaryExtraLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppDesignColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Se registrarán ventas y movimientos en este turno '
                    'hasta que cierres la caja.',
                    style: AppDesignTextStyles.regularInter13(
                      AppDesignColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'CUENTAS DE EFECTIVO',
            style: AppDesignTextStyles.semiboldInter11(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ...cashAccounts.map(
            (account) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildCuentaCardWeb(
                nombre: account.name,
                esCajaMayor: account.isCajaMayor,
                saldoActual: account.currentBalance.toCOP,
                saldoAperturaController: _controllerFor(
                  account.id,
                  account.currentBalance,
                ),
              ),
            ),
          ),
          if (hasOpen) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppDesignColors.errorSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppDesignColors.error.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: AppDesignColors.error,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Ya hay un turno abierto. Ciérralo antes de abrir otro.',
                      style: AppDesignTextStyles.regularInter13(
                        AppDesignColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCuentaCardWeb({
    required String nombre,
    required bool esCajaMayor,
    required String saldoActual,
    required TextEditingController saldoAperturaController,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                nombre,
                style: AppDesignTextStyles.semiboldInter15(
                  AppDesignColors.onSurface,
                ),
              ),
              const Spacer(),
              if (esCajaMayor)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppDesignColors.primaryExtraLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'CAJA MAYOR',
                    style: AppDesignTextStyles.semiboldInter11(
                      AppDesignColors.primaryDark,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Saldo actual',
                style: AppDesignTextStyles.semiboldInter11(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                saldoActual,
                style: AppDesignTextStyles.semiboldInter16(
                  AppDesignColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PriceInputField(
            controller: saldoAperturaController,
            labelText: 'Saldo de apertura (COP)',
            validator: (_) => null,
          ),
        ],
      ),
    );
  }
}
