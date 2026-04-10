import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import 'package:punto_frio_donde_angel/modules/modules.dart';

class CreateAccountDialogContent extends StatefulWidget {
  const CreateAccountDialogContent({super.key});

  @override
  State<CreateAccountDialogContent> createState() =>
      _CreateAccountDialogContentState();
}

class _CreateAccountDialogContentState
    extends State<CreateAccountDialogContent> {
  final controller = FinancialAccountsController.to;

  late final TextEditingController nameCtrl;
  var type = AccountType.cash;
  late final TextEditingController balanceCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController();
    balanceCtrl = TextEditingController();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    balanceCtrl.dispose();
    super.dispose();
  }

  void _createAccount() async {
    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      CustomSnackbar.showFailure(const ValidationFailure('Indica un nombre'));
      return;
    }
    final bal =
        int.tryParse(balanceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    await controller.createAccount(
      name: name,
      accountType: type,
      initialBalance: bal,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: LayoutService.dialogMaxWidth(context),
        vertical: 24,
      ),
      title: const Text('Nueva cuenta'),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: LayoutService.dialogMaxW(context),
        ),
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
        TextButton(onPressed: () => Get.back(), child: const Text('CANCELAR')),
        FilledButton(onPressed: _createAccount, child: const Text('GUARDAR')),
      ],
    );
  }
}
