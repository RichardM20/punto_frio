import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/data/models/debt/update_debtor_params.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/create_debt_controller.dart';

/// Alta de deudor desde el flujo de nuevo fiado.
Future<void> showCreateDebtNewDebtorDialog() async {
  await Get.dialog(const DebtorFormDialog());
}

/// Edición de deudor; retorna `true` si guardó cambios.
Future<bool?> showEditDebtorDialog({required String debtorId}) async {
  return Get.dialog<bool>(DebtorFormDialog(debtorId: debtorId));
}

/// Modal único para crear o editar deudor (nombre + teléfono).
class DebtorFormDialog extends StatefulWidget {
  /// Crear: sin [debtorId]. Editar: con [debtorId].
  const DebtorFormDialog({super.key, this.debtorId});

  final String? debtorId;

  bool get _isEdit => debtorId != null && debtorId!.isNotEmpty;

  @override
  State<DebtorFormDialog> createState() => _DebtorFormDialogState();
}

class _DebtorFormDialogState extends State<DebtorFormDialog> {
  final _nameC = TextEditingController();
  final _phoneC = TextEditingController();
  var _loadingInitial = false;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget._isEdit) {
      _loadingInitial = true;
      _loadDebtor();
    }
  }

  @override
  void dispose() {
    _nameC.dispose();
    _phoneC.dispose();
    super.dispose();
  }

  Future<void> _loadDebtor() async {
    try {
      final debtor = await Get.find<DebtRepository>().getDebtorById(
        widget.debtorId!,
      );
      if (!mounted) return;
      if (debtor == null) {
        CustomSnackbar.showFailure(
          const ValidationFailure('No se encontró el deudor.'),
        );
        Navigator.pop(context, false);
        return;
      }
      _nameC.text = debtor.name;
      _phoneC.text = debtor.phone;
    } catch (e, stack) {
      if (!mounted) return;
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      Navigator.pop(context, false);
    } finally {
      if (mounted) setState(() => _loadingInitial = false);
    }
  }

  Future<void> _save() async {
    final name = _nameC.text.trim();
    if (name.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure('El nombre es requerido.'),
      );
      return;
    }

    if (widget._isEdit) {
      await _saveEdit(name);
    } else {
      await _saveCreate(name);
    }
  }

  Future<void> _saveCreate(String name) async {
    final createController = CreateDebtController.to;
    final id = await createController.createDebtor(
      name: name,
      phone: _phoneC.text.trim(),
    );
    if (id != null && mounted) {
      createController.selectedDebtorId.value = id;
      Navigator.pop(context, true);
    }
  }

  Future<void> _saveEdit(String name) async {
    setState(() => _saving = true);
    try {
      await Get.find<DebtRepository>().updateDebtor(
        UpdateDebtorParams(
          debtorId: widget.debtorId!,
          name: name,
          phone: _phoneC.text.trim(),
        ),
      );
      if (!mounted) return;
      CustomSnackbar.showSuccess(
        title: 'Deudor actualizado',
        message: 'Los datos del deudor se guardaron correctamente.',
      );
      Navigator.pop(context, true);
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  bool get _isLoading {
    if (_loadingInitial) return true;
    if (widget._isEdit) return _saving;
    return CreateDebtController.to.isCreatingDebtor.value;
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingInitial) {
      return CustomAlertDialog(
        title: widget._isEdit ? 'Editar deudor' : 'Nuevo deudor',
        isLoading: true,
        content: const SizedBox(
          height: 80,
          child: Center(child: CircularProgressIndicator()),
        ),
        onSave: null,
      );
    }

    final form = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomTextField(controller: _nameC, label: 'Nombre'),
        const SizedBox(height: 12),
        CustomTextField(controller: _phoneC, label: 'Teléfono (opcional)'),
      ],
    );

    if (widget._isEdit) {
      return CustomAlertDialog(
        title: 'Editar deudor',
        isLoading: _isLoading,
        content: form,
        onSave: _save,
      );
    }

    return Obx(
      () => CustomAlertDialog(
        title: 'Nuevo deudor',
        isLoading: _isLoading,
        content: form,
        onSave: _save,
      ),
    );
  }
}
