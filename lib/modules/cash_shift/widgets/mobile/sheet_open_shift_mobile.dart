import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_loading_dialog.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shared/cash_shift_sheet_helpers.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/open_shift/open_shift_form.dart';
import 'package:punto_frio_donde_angel/modules/financial/financial.dart';

void openSheetOpenShiftMobile() {
  openCashShiftSheet(const SheetOpenShiftMobile());
}

class SheetOpenShiftMobile extends StatefulWidget {
  const SheetOpenShiftMobile({super.key});

  @override
  State<SheetOpenShiftMobile> createState() => _SheetOpenShiftMobileState();
}

class _SheetOpenShiftMobileState extends State<SheetOpenShiftMobile> {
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
    final maxH = MediaQuery.sizeOf(context).height * 0.85;
    final openBlocked = CashShiftController.to.openShiftBlockedMessage;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Abrir caja',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (openBlocked != null) ...[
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
              const SizedBox(height: 12),
            ],
            OpenShiftForm(key: _formKey),
          ],
        ),
      ),
      footer: cashShiftSheetDualFooter(
        secondaryLabel: 'Cancelar',
        primaryLabel: 'Abrir turno',
        primaryIcon: Icons.lock_open,
        onPrimary: _saving || openBlocked != null ? null : _submit,
        isLoading: _saving,
      ),
    );
  }
}
