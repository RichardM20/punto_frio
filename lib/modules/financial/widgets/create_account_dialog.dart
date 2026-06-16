import 'package:flutter/material.dart';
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
  var isCajaMayor = false;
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
      isCajaMayor: isCajaMayor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasMain = controller.hasMainCashAccount;
    final showCajaMayor = type == AccountType.cash;
    final canSetCajaMayor = showCajaMayor && !hasMain;

    return CustomAlertDialog(
      title: 'Nueva cuenta',
      onSave: _createAccount,
      content: Column(
        spacing: 12,
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextField(
            controller: nameCtrl,
            labelText: 'Nombre',
            hintText: 'Ej: Caja principal',
          ),
          CustomDropdownHideUnderline(
            initialValue: type,
            labelText: 'Tipo',
            items: AccountType.values
                .map(
                  (t) => DropdownMenuItem(value: t, child: Text(t.displayName)),
                )
                .toList(),
            onChanged: (v) => setState(() {
              type = v ?? AccountType.cash;
              if (type != AccountType.cash) isCajaMayor = false;
            }),
          ),
          PriceInputField(
            controller: balanceCtrl,
            labelText: 'Saldo inicial (COP)',
            validator: (_) => null,
          ),
          if (showCajaMayor) ...[
            IconTitleSwitchRow(
              leadingIcon: Icons.storefront_outlined,
              iconColor: AppDesignColors.primary,
              iconCircleColor: AppDesignColors.primaryExtraLight,
              title: 'Usar como caja mayor',
              subtitle: 'Cuenta principal para el cierre de caja diario',
              value: isCajaMayor && canSetCajaMayor,
              onChanged: canSetCajaMayor
                  ? (v) => setState(() => isCajaMayor = v)
                  : null,
            ),
            if (hasMain) _cajaMayorInfoCard(),
          ],
        ],
      ),
    );
  }

  Widget _cajaMayorInfoCard() {
    final main = controller.mainCashAccount;
    return Card(
      color: AppDesignColors.primaryExtraLight,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: AppDesignColors.primary, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                main == null
                    ? 'Ya existe una caja mayor activa.'
                    : '«${main.name}» es la caja mayor. Edítala para cambiar la designación.',
                style: AppDesignTextStyles.regularInter13(
                  AppDesignColors.primaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
