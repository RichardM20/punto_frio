import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import 'package:punto_frio_donde_angel/modules/modules.dart';

class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key, required this.account});
  final FinancialAccountModel account;

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final controller = FinancialAccountsController.to;

  void deleteAccount() async {
    final others = controller.accounts
        .where((a) => a.id != widget.account.id)
        .toList();

    var selectedTo = others.isNotEmpty ? others.first : null;

    if (widget.account.currentBalance > 0 && others.isNotEmpty) {
      if (selectedTo == null) {
        CustomSnackbar.showFailure(
          const ValidationFailure('Elige la cuenta destino.'),
        );
        return;
      }
    }

    await controller.deactivateAccount(
      fromAccountId: widget.account.id,
      transferToAccountId: selectedTo?.id,
      account: widget.account,
    );
  }

  @override
  Widget build(BuildContext context) {
    final others = controller.accounts
        .where((a) => a.id != widget.account.id)
        .toList();
    var selectedTo = others.isNotEmpty ? others.first : null;

    return CustomAlertDialog(
      title: 'Eliminar cuenta',
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: LayoutService.dialogMaxW(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.account.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Saldo actual: ${widget.account.currentBalance.toCOP}',
              style: TextStyle(color: Colors.grey.shade800),
            ),
            if (widget.account.currentBalance > 0) ...[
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
                onChanged: (v) => setState(() => selectedTo = v ?? selectedTo),
              ),
            ] else ...[
              const SizedBox(height: 8),
              Text(
                'Última cuenta con saldo en cero: se desactivará sin transferencia.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
          ],
        ),
      ),
      onSave: deleteAccount,
      saveButtonLabel: 'ELIMINAR',
    );
  }
}
