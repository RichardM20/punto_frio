import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/utils/input_formatters.dart';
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
    final bal = extractNumbersOnly(balanceCtrl.text) ?? 0;
    await controller.createAccount(
      name: name,
      accountType: type,
      initialBalance: bal,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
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
              spacing: 12,
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: nameCtrl,
                  label: 'Nombre',
                  hintText: 'Ej: Caja principal',
                ),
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
                PriceInputField(
                  padding: EdgeInsets.zero,
                  controller: balanceCtrl,
                  labelText: 'Saldo inicial (COP)',
                  validator: (_) => null,
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        SizedBox(
          width: 140,
          child: PrimaryButton(
            label: 'GUARDAR',
            icon: Icons.save,
            onPressed: _createAccount,
          ),
        ),

        SizedBox(
          width: 140,
          child: OutlinedPrimaryButton(
            label: 'CANCELAR',
            icon: Icons.close,
            onPressed: () => Get.back(),
          ),
        ),
      ],
    );
  }
}
