import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import 'package:punto_frio_donde_angel/modules/modules.dart';

class EditAccountDialogContent extends StatefulWidget {
  const EditAccountDialogContent({super.key, required this.account});

  final FinancialAccountModel account;

  @override
  State<EditAccountDialogContent> createState() =>
      _EditAccountDialogContentState();
}

class _EditAccountDialogContentState extends State<EditAccountDialogContent> {
  final controller = FinancialAccountsController.to;

  late final TextEditingController nameCtrl;
  late bool isCajaMayor;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.account.name);
    isCajaMayor = widget.account.isCajaMayor;
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      CustomSnackbar.showFailure(const ValidationFailure('Indica un nombre'));
      return;
    }
    setState(() => _saving = true);
    try {
      await controller.updateAccount(
        account: widget.account,
        name: name,
        isCajaMayor: isCajaMayor,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = widget.account;
    final isCash = account.accountType == AccountType.cash;
    final otherMain = controller.mainCashAccount;
    final showTransferHint =
        isCash &&
        otherMain != null &&
        otherMain.id != account.id &&
        isCajaMayor &&
        !account.isCajaMayor;

    return CustomAlertDialog(
      title: 'Editar cuenta',
      isLoading: _saving,
      onSave: _saving ? null : _save,
      content: Column(
        spacing: 12,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            controller: nameCtrl,
            labelText: 'Nombre',
            hintText: 'Ej: Caja principal',
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Tipo: ${account.accountType.displayName}',
              style: AppDesignTextStyles.regularInter13(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Saldo actual: ${account.currentBalance.toCOP}',
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurfaceStrong,
              ),
            ),
          ),
          if (isCash) ...[
            IconTitleSwitchRow(
              leadingIcon: Icons.storefront_outlined,
              iconColor: AppDesignColors.primary,
              iconCircleColor: AppDesignColors.primaryExtraLight,
              title: 'Usar como caja mayor',
              subtitle: 'Cuenta principal para el cierre de caja diario',
              value: isCajaMayor,
              onChanged: isCash ? (v) => setState(() => isCajaMayor = v) : null,
            ),
            if (showTransferHint)
              Card(
                color: AppDesignColors.primaryExtraLight,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppDesignColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '«${otherMain.name}» dejará de ser caja mayor.',
                          style: AppDesignTextStyles.regularInter13(
                            AppDesignColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
