import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/home/controllers/financial_accounts_controller.dart';

/// Panel superior con saldos y acceso rápido para crear cuentas.
///
/// En pantallas anchas (web) centra el contenido y reparte las cuentas en [Wrap];
/// en móvil mantiene scroll horizontal compacto.
class FinancialAccountsSection extends StatelessWidget {
  const FinancialAccountsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final fin = Get.find<FinancialAccountsController>();

    return Material(
      color: Colors.indigo.shade50,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final rawW = constraints.maxWidth;
          final contentW = math.min(rawW, LayoutService.maxContentWidth);
          final useWrap = rawW >= LayoutService.financialAccountsWrapBreakpoint;
          final horizontalPad = rawW >= 800 ? 24.0 : 8.0;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentW),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPad,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.account_balance_wallet,
                          color: Colors.indigo.shade800,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Cuentas',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo.shade900,
                            fontSize: rawW >= 600 ? 17 : 16,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => _openCreateDialog(context, fin),
                          icon: const Icon(Icons.add_circle_outline, size: 20),
                          label: const Text('Nueva cuenta'),
                        ),
                      ],
                    ),
                    Obx(() {
                      final total = fin.totalBalanceAcrossAccounts;
                      return Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 2),
                        child: Row(
                          children: [
                            Icon(
                              Icons.summarize_outlined,
                              size: rawW >= 600 ? 18 : 16,
                              color: Colors.indigo.shade700,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Total en cuentas: ${total.toCOP}',
                                style: TextStyle(
                                  fontSize: rawW >= 600 ? 15 : 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.indigo.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                    Obx(() {
                      if (fin.accounts.isEmpty) {
                        return SizedBox(
                          height: useWrap ? null : 88,
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 520),
                              child: Text(
                                'Agrega al menos una cuenta de efectivo y/o banco '
                                'para registrar compras y ventas.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: rawW >= 600 ? 13 : 12,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      if (useWrap) {
                        return Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.start,
                          children: fin.accounts
                              .map(
                                (a) => _AccountChip(
                                  account: a,
                                  nameMaxWidth: rawW >= 900 ? 220 : 180,
                                  onDelete: () =>
                                      _openDeleteDialog(context, fin, a),
                                ),
                              )
                              .toList(),
                        );
                      }

                      return SizedBox(
                        height: 104,
                        child: ListView.separated(
                          padding: EdgeInsets.only(right: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: fin.accounts.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final a = fin.accounts[index];
                            return _AccountChip(
                              account: a,
                              nameMaxWidth: 140,
                              onDelete: () =>
                                  _openDeleteDialog(context, fin, a),
                            );
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openCreateDialog(
    BuildContext context,
    FinancialAccountsController fin,
  ) {
    final nameCtrl = TextEditingController();
    final balanceCtrl = TextEditingController(text: '0');
    var type = AccountType.cash;
    final screenW = MediaQuery.sizeOf(context).width;
    final dialogMaxW = math.min(440.0, screenW - 48);

    Get.dialog<void>(
      AlertDialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: math.max(16.0, (screenW - dialogMaxW) / 2),
          vertical: 24,
        ),
        title: const Text('Nueva cuenta'),
        content: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: dialogMaxW),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                      hintText: 'Ej: Caja principal',
                    ),
                  ),
                  const SizedBox(height: 12),
                  CustomDropdownHideUnderline(
                    initialValue: type,
                    label: 'Tipo',
                    items: AccountType.values
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.displayName),
                          ),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setState(() => type = v ?? AccountType.cash),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: balanceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Saldo inicial (COP)',
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('CANCELAR'),
          ),
          FilledButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) {
                CustomSnackbar.showFailure(
                  const ValidationFailure('Indica un nombre'),
                );
                return;
              }
              final bal =
                  int.tryParse(
                    balanceCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
                  ) ??
                  0;
              try {
                await fin.createAccount(
                  name: name,
                  accountType: type,
                  initialBalance: bal,
                );
                Get.back();
                CustomSnackbar.showSuccess(
                  title: 'Listo',
                  message: 'Cuenta registrada',
                );
              } catch (e) {
                CustomSnackbar.showFailure(FailureMapper.fromAny(e));
              }
            },
            child: const Text('GUARDAR'),
          ),
        ],
      ),
    );
  }

  void _openDeleteDialog(
    BuildContext context,
    FinancialAccountsController fin,
    FinancialAccountModel account,
  ) {
    final others = fin.accounts.where((a) => a.id != account.id).toList();
    if (others.isEmpty && account.currentBalance > 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'No puedes eliminar la única cuenta con saldo. Crea otra y transfiere antes.',
        ),
      );
      return;
    }

    final screenW = MediaQuery.sizeOf(context).width;
    final dialogMaxW = math.min(440.0, screenW - 48);
    var selectedTo = others.isNotEmpty ? others.first : null;

    Get.dialog<void>(
      AlertDialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: math.max(16.0, (screenW - dialogMaxW) / 2),
          vertical: 24,
        ),
        title: const Text('Eliminar cuenta'),
        content: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: dialogMaxW),
          child: StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      account.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Saldo actual: ${account.currentBalance.toCOP}',
                      style: TextStyle(color: Colors.grey.shade800),
                    ),
                    if (account.currentBalance > 0) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'El saldo se transferirá a la cuenta que elijas.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ],
                    if (others.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      CustomDropdownHideUnderline<FinancialAccountModel>(
                        label: 'Transferir saldo a',
                        initialValue: selectedTo,
                        items: others
                            .map(
                              (a) => DropdownMenuItem(
                                value: a,
                                child: Text(
                                  '${a.name} · ${a.currentBalance.toCOP}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => selectedTo = v ?? selectedTo),
                      ),
                    ] else ...[
                      const SizedBox(height: 8),
                      Text(
                        'Última cuenta con saldo en cero: se desactivará sin transferencia.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('CANCELAR'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () async {
              if (account.currentBalance > 0 && others.isNotEmpty) {
                if (selectedTo == null) {
                  CustomSnackbar.showFailure(
                    const ValidationFailure('Elige la cuenta destino.'),
                  );
                  return;
                }
              }
              try {
                await fin.deactivateAccount(
                  fromAccountId: account.id,
                  transferToAccountId: selectedTo?.id,
                );
                Get.back();
                CustomSnackbar.showSuccess(
                  title: 'Listo',
                  message: 'Cuenta eliminada',
                );
              } catch (e) {
                CustomSnackbar.showFailure(FailureMapper.fromAny(e));
              }
            },
            child: const Text('ELIMINAR'),
          ),
        ],
      ),
    );
  }
}

class _AccountChip extends StatelessWidget {
  const _AccountChip({
    required this.account,
    this.nameMaxWidth = 160,
    required this.onDelete,
  });

  final FinancialAccountModel account;
  final double nameMaxWidth;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            Column(
              spacing: 5,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      account.accountType == AccountType.cash
                          ? Icons.payments_outlined
                          : Icons.account_balance,
                      size: 18,
                      color: Colors.indigo,
                    ),
                    const SizedBox(width: 6),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: nameMaxWidth),
                      child: Text(
                        account.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  account.currentBalance.toCOP,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.1,
                    color: Colors.green.shade800,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  account.accountType.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.1,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                size: 18,
                color: Colors.red.shade700,
              ),
              tooltip: 'Eliminar cuenta',
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: Size.zero,
                padding: const EdgeInsets.all(4),
              ),
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
