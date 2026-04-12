import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import 'package:punto_frio_donde_angel/modules/modules.dart';

class DeleteAccountDialog extends GetView<FinancialAccountsController> {
  const DeleteAccountDialog({super.key, required this.account});
  final FinancialAccountModel account;
  void deleteAccount() async {
    final others = controller.accounts
        .where((a) => a.id != account.id)
        .toList();

    var selectedTo = others.isNotEmpty ? others.first : null;

    if (account.currentBalance > 0 && others.isNotEmpty) {
      if (selectedTo == null) {
        CustomSnackbar.showFailure(
          const ValidationFailure('Elige la cuenta destino.'),
        );
        return;
      }
    }

    await controller.deactivateAccount(
      fromAccountId: account.id,
      transferToAccountId: selectedTo?.id,
      account: account,
    );
  }

  @override
  Widget build(BuildContext context) {
    final others = controller.accounts
        .where((a) => a.id != account.id)
        .toList();
    var selectedTo = others.isNotEmpty ? others.first : null;

    return AlertDialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: LayoutService.dialogMaxWidth(context),
        vertical: 24,
      ),
      title: const Text('Eliminar cuenta'),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: LayoutService.dialogMaxW(context)),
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
        TextButton(onPressed: Get.back, child: const Text('CANCELAR')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
          onPressed: deleteAccount,
          child: const Text('ELIMINAR'),
        ),
      ],
    );
  }
}
