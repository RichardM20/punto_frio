import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/debts/debts.dart';

/// Diálogo para crear deudor (inputs custom del proyecto).
Future<void> showCreateDebtNewDebtorDialog() async {
  await Get.dialog(CreateDebtorDialog());
}

class CreateDebtorDialog extends StatefulWidget {
  const CreateDebtorDialog({super.key});

  @override
  State<CreateDebtorDialog> createState() => _CreateDebtorDialogState();
}

class _CreateDebtorDialogState extends State<CreateDebtorDialog> {
  final controller = CreateDebtController.to;

  final nameC = TextEditingController();
  final phoneC = TextEditingController();

  @override
  void dispose() {
    nameC.dispose();
    phoneC.dispose();
    super.dispose();
  }

  void _createDebtor() async {
    if (nameC.text.trim().isNotEmpty) {
      final id = await controller.createDebtor(
        name: nameC.text.trim(),
        phone: phoneC.text.trim(),
      );
      if (id != null && mounted) {
        controller.selectedDebtorId.value = id;
        Navigator.pop(context, true);
      }
      return;
    }

    CustomSnackbar.showFailure(
      const ValidationFailure('El nombre es requerido.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => CustomAlertDialog(
        title: 'Nuevo deudor',
        isLoading: controller.isCreatingDebtor.value,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(controller: nameC, label: 'Nombre'),
            const SizedBox(height: 12),
            CustomTextField(controller: phoneC, label: 'Teléfono (opcional)'),
          ],
        ),
        onSave: _createDebtor,
      ),
    );
  }
}
