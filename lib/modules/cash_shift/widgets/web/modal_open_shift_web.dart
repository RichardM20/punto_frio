import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_loading_dialog.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/open_shift/open_shift_form.dart';
import 'package:punto_frio_donde_angel/modules/financial/financial.dart';

class ModalOpenShiftWeb extends StatefulWidget {
  const ModalOpenShiftWeb({super.key});

  @override
  State<ModalOpenShiftWeb> createState() => _ModalOpenShiftWebState();
}

class _ModalOpenShiftWebState extends State<ModalOpenShiftWeb> {
  final GlobalKey<OpenShiftFormState> _formKey = GlobalKey();
  bool _saving = false;

  Future<void> _submit() async {
    final fin = FinancialAccountsController.to;
    final main = fin.mainCashAccount;
    if (main == null) return;

    final data = _formKey.currentState?.collectFormData();
    if (data == null) return;

    setState(() => _saving = true);
    showCashShiftBlockingLoadingDialog(
      title: 'Abriendo caja',
      subtitle: 'Transfiriendo fondo y registrando el turno…',
    );
    var loadingShown = true;
    String? shiftId;
    try {
      shiftId = await CashShiftController.to.openShift(
        mainAccountId: main.id,
        operatingOpenings: data.operatingOpenings,
        bankOperatingAccountId: data.bankOperatingAccountId,
        bankOpeningBalanceCop: data.bankOpeningBalanceCop,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
      if (loadingShown) {
        dismissCashShiftBlockingLoadingDialog();
        loadingShown = false;
      }
    }
    if (!mounted) return;
    if (shiftId != null) {
      Get.back<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final shiftCtrl = CashShiftController.to;
    final hasOpen = shiftCtrl.hasOpenShift;
    final openBlocked = shiftCtrl.openShiftBlockedMessage;

    return CustomAlertDialog(
      title: 'Abrir caja',
      cancelButtonLabel: 'Cancelar',
      saveButtonLabel: 'Abrir turno',
      isLoading: _saving,
      onSave: hasOpen || _saving || openBlocked != null ? null : _submit,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OpenShiftForm(key: _formKey, twoColumnAccounts: true),
            if (openBlocked != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppDesignColors.warningSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppDesignColors.warning.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.schedule,
                      color: AppDesignColors.warning,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        openBlocked,
                        style: AppDesignTextStyles.regularInter13(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (hasOpen) ...[
              const SizedBox(height: 16),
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
      ),
    );
  }
}
