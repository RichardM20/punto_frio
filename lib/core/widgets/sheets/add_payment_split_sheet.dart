import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

/// Formulario para añadir un tramo de pago (método, cuenta, monto en COP).
///
/// Devuelve un [PaymentSplit] vía `Get.back(result: …)` al confirmar. Suele mostrarse con
/// [showAddPaymentSplitDialog]. Si [lockedAccountType] no es null, el tipo de cuenta queda
/// fijado (segundo tramo de pago mixto). [excludedAccountIds] evita reutilizar la misma cuenta.
/// Con [totalDueCop] se muestra el total de referencia ([totalDueLabel]). [alreadyAllocatedCop]
/// es la suma de montos de tramos **ya** añadidos al borrador: el campo monto se prellena con el restante.
Future<PaymentSplit?> showAddPaymentSplitDialog({
  AccountType? lockedAccountType,
  required Set<String> excludedAccountIds,
  int? totalDueCop,
  String totalDueLabel = 'Total a pagar',
  int alreadyAllocatedCop = 0,
  CashShiftRoutingOperation? routingOperation,
}) {
  return Get.dialog<PaymentSplit?>(
    Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: LayoutService.dialogMaxW(Get.context!),
          maxHeight: Get.height * 0.9,
        ),
        child: SingleChildScrollView(
          child: AddPaymentSplitSheet(
            lockedAccountType: lockedAccountType,
            excludedAccountIds: excludedAccountIds,
            totalDueCop: totalDueCop,
            totalDueLabel: totalDueLabel,
            alreadyAllocatedCop: alreadyAllocatedCop,
            routingOperation: routingOperation,
          ),
        ),
      ),
    ),
  );
}

class AddPaymentSplitSheet extends StatefulWidget {
  const AddPaymentSplitSheet({
    super.key,
    this.lockedAccountType,
    required this.excludedAccountIds,
    this.totalDueCop,
    this.totalDueLabel = 'Total a pagar',
    this.alreadyAllocatedCop = 0,
    this.routingOperation,
  });

  /// Fuerza efectivo o banco; usado al agregar el **segundo** tramo (mixto).
  final AccountType? lockedAccountType;

  /// Cuentas ya usadas en otros tramos del mismo borrador.
  final Set<String> excludedAccountIds;

  /// Total de la operación en COP (venta con descuento, costo de compra, etc.); `null` = no mostrar.
  final int? totalDueCop;

  /// Etiqueta junto al monto de referencia (p. ej. «Total a cobrar» / «Total a pagar»).
  final String totalDueLabel;

  /// Suma de `amountCop` de tramos ya agregados en este borrador (antes de abrir este modal).
  final int alreadyAllocatedCop;

  /// Filtra cuentas según turno de caja; null = comportamiento anterior.
  final CashShiftRoutingOperation? routingOperation;

  @override
  State<AddPaymentSplitSheet> createState() => _AddPaymentSplitSheetState();
}

class _AddPaymentSplitSheetState extends State<AddPaymentSplitSheet> {
  late AccountType _method;
  FinancialAccountModel? _account;
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _method = widget.lockedAccountType ?? AccountType.cash;
    final remaining = _remainingCop;
    if (remaining != null && remaining > 0) {
      _amountController.text = remaining.toString();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final list = _eligibleAccounts();
      final preferred = resolvePreferredInboundCashAccount(
        eligible: list,
        role: UserSessionStorageService.instance.role,
        defaultOperatingCashAccountId:
            UserSessionStorageService.instance.defaultOperatingCashAccountId,
        routing: activeCashShiftRoutingContextOrNull(),
      );
      if (preferred != null) {
        setState(() => _account = preferred);
      }
    });
  }

  /// Restante = [totalDueCop] − [alreadyAllocatedCop]; `null` si no hay total de referencia.
  int? get _remainingCop {
    final t = widget.totalDueCop;
    if (t == null) return null;
    final r = t - widget.alreadyAllocatedCop;
    return r < 0 ? 0 : r;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  List<FinancialAccountModel> _eligibleAccounts() {
    final fin = FinancialAccountsController.to;
    final routing = activeCashShiftRoutingContextOrNull();
    final base = widget.routingOperation == null
        ? fin.accountsOfType(_method)
        : filterAccountsForCashShiftRouting(
            accounts: fin.accounts,
            method: _method,
            operation: widget.routingOperation!,
            routing: routing,
          );
    return base
        .where((a) => !widget.excludedAccountIds.contains(a.id))
        .toList();
  }

  /// Cuenta efectiva para el dropdown y para confirmar (primera de la lista si no hay selección válida).
  FinancialAccountModel? _resolvedAccount(List<FinancialAccountModel> list) {
    if (list.isEmpty) return null;
    if (_account != null && list.any((a) => a.id == _account!.id)) {
      return _account;
    }
    final storage = UserSessionStorageService.instance;
    final preferred = resolvePreferredInboundCashAccount(
      eligible: list,
      role: storage.role,
      defaultOperatingCashAccountId: storage.defaultOperatingCashAccountId,
      routing: activeCashShiftRoutingContextOrNull(),
    );
    if (preferred != null) return preferred;
    return list.first;
  }

  void _submit() {
    final list = _eligibleAccounts();
    final acc = _resolvedAccount(list);
    final amount = extractNumbersOnly(_amountController.text) ?? 0;
    if (acc == null) {
      CustomSnackbar.showError(
        title: 'Cuenta requerida',
        message:
            'No hay cuenta disponible de ${_method.displayName} o ya está usada en otro tramo.',
      );
      return;
    }
    if (widget.excludedAccountIds.contains(acc.id)) {
      CustomSnackbar.showError(
        title: 'Cuenta duplicada',
        message: 'Elige otra cuenta para este tramo.',
      );
      return;
    }
    if (amount <= 0) {
      CustomSnackbar.showError(
        title: 'Monto inválido',
        message: 'Ingresa un monto mayor a cero.',
      );
      return;
    }
    if (widget.routingOperation ==
        CashShiftRoutingOperation.outboundPayment) {
      if (acc.currentBalance < amount) {
        CustomSnackbar.showError(
          title: 'Saldo insuficiente',
          message: insufficientAccountBalanceMessage(
            account: acc,
            amountCop: amount,
          ),
        );
        return;
      }
    }
    Get.back(
      result: PaymentSplit.fromAccount(account: acc, amountCop: amount),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      FinancialAccountsController.to.accounts.length;
      final list = _eligibleAccounts();
      final resolved = _resolvedAccount(list);

      return SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            decoration: const BoxDecoration(
              color: AppDesignColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              spacing: 12,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppDesignColors.divider,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                Text(
                  'Agregar método de pago',
                  textAlign: TextAlign.center,
                  style: AppDesignTextStyles.semiboldInter20(),
                ),
                if (widget.totalDueCop != null) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppDesignColors.successSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppDesignColors.successBorder),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.totalDueLabel,
                                  style: AppDesignTextStyles.semiboldInter13(
                                    AppDesignColors.onSurfaceStrong,
                                  ),
                                ),
                              ),
                              Text(
                                widget.totalDueCop!.toCOP,
                                style: AppDesignTextStyles.boldInter16(
                                  AppDesignColors.onSuccess,
                                ),
                              ),
                            ],
                          ),
                          if (widget.alreadyAllocatedCop > 0) ...[
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Divider(
                                height: 1,
                                color: AppDesignColors.successBorderStrong,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Ya en otros métodos',
                                      style: AppDesignTextStyles.regularInter12(
                                        AppDesignColors.onSurfaceMuted,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    widget.alreadyAllocatedCop.toCOP,
                                    style: AppDesignTextStyles.semiboldInter13(
                                      AppDesignColors.onSurfaceStrong,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Restante sugerido',
                                      style: AppDesignTextStyles.regularInter12(
                                        AppDesignColors.onSurfaceMuted,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    (_remainingCop ?? 0).toCOP,
                                    style: AppDesignTextStyles.boldInter14(
                                      AppDesignColors.onSuccessStrong,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                if (widget.lockedAccountType == null)
                  CustomDropdownHideUnderline<AccountType>(
                    label: 'Método de pago',
                    initialValue: _method,
                    items: AccountType.values
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.displayName),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _method = v;
                        _account = null;
                      });
                    },
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Método: ${_method.displayName}',
                      style: AppDesignTextStyles.semiboldInter14(
                        AppDesignColors.onSurfaceStrong,
                      ),
                    ),
                  ),
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      widget.routingOperation == null
                          ? 'No hay cuentas de ${_method.displayName} disponibles. '
                              'Crea una en Inventario (panel Cuentas).'
                          : activeShiftAccountsRoutingHint(
                              method: _method,
                              operation: widget.routingOperation!,
                            ),
                      style: AppDesignTextStyles.regularInter13(
                        AppDesignColors.onWarning,
                      ),
                    ),
                  )
                else
                  CustomDropdownHideUnderline<FinancialAccountModel>(
                    label: 'Cuenta',
                    initialValue: resolved,
                    items: list
                        .map(
                          (a) => DropdownMenuItem(
                            value: a,
                            child: Text(
                              widget.routingOperation ==
                                      CashShiftRoutingOperation.outboundPayment
                                  ? '${a.name} · ${a.currentBalance.toCOP}'
                                  : a.name,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _account = v),
                  ),
                PriceInputField(
                  controller: _amountController,
                  labelText: 'Monto (COP)',
                  validator: (_) => null,
                ),
                const SizedBox(height: 20),
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: 'Agregar',
                        icon: Icons.add,
                        onPressed: list.isEmpty ? null : _submit,
                      ),
                    ),
                    Expanded(
                      child: OutlinedPrimaryButton(
                        label: 'Cancelar',
                        icon: Icons.close,
                        onPressed: () => Get.back<void>(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
