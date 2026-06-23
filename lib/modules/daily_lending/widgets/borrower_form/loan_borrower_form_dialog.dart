import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Modal para crear o editar deudor de cobra diarios.
Future<String?> showLoanBorrowerFormDialog({String? borrowerId}) async {
  return Get.dialog<String?>(LoanBorrowerFormDialog(borrowerId: borrowerId));
}

class LoanBorrowerFormDialog extends StatefulWidget {
  const LoanBorrowerFormDialog({super.key, this.borrowerId});

  final String? borrowerId;

  bool get _isEdit => borrowerId != null && borrowerId!.isNotEmpty;

  @override
  State<LoanBorrowerFormDialog> createState() => _LoanBorrowerFormDialogState();
}

class _LoanBorrowerFormDialogState extends State<LoanBorrowerFormDialog> {
  final _nameC = TextEditingController();
  final _addressC = TextEditingController();
  final _phoneC = TextEditingController();
  double? _latitude;
  double? _longitude;
  var _loadingInitial = false;
  var _saving = false;
  var _capturingGeo = false;

  @override
  void initState() {
    super.initState();
    if (widget._isEdit) {
      _loadingInitial = true;
      _loadBorrower();
    }
  }

  @override
  void dispose() {
    _nameC.dispose();
    _addressC.dispose();
    _phoneC.dispose();
    super.dispose();
  }

  Future<void> _loadBorrower() async {
    try {
      final borrower = await Get.find<DailyLendingRepository>().getBorrower(
        widget.borrowerId!,
      );
      if (!mounted) return;
      if (borrower == null) {
        CustomSnackbar.showFailure(
          const ValidationFailure('No se encontró el deudor.'),
        );
        Navigator.pop(context);
        return;
      }
      _nameC.text = borrower.fullName;
      _addressC.text = borrower.address;
      _phoneC.text = borrower.phone;
      _latitude = borrower.latitude;
      _longitude = borrower.longitude;
    } catch (e, stack) {
      if (!mounted) return;
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _loadingInitial = false);
    }
  }

  Future<void> _captureLocation() async {
    setState(() => _capturingGeo = true);
    try {
      final coords = await captureCurrentGeoLocation();
      if (!mounted || coords == null) return;
      setState(() {
        _latitude = coords.latitude;
        _longitude = coords.longitude;
      });
      CustomSnackbar.showSuccess(
        title: 'Ubicación capturada',
        message: 'Coordenadas guardadas para abrir en Maps.',
      );
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      if (mounted) setState(() => _capturingGeo = false);
    }
  }

  Future<void> _save() async {
    final params = CreateLoanBorrowerParams(
      fullName: _nameC.text.trim(),
      address: _addressC.text.trim(),
      phone: _phoneC.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
    );
    if (params.fullName.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure('El nombre completo es obligatorio.'),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = Get.find<DailyLendingRepository>();
      if (widget._isEdit) {
        await repo.updateBorrower(
          borrowerId: widget.borrowerId!,
          params: params,
        );
        if (!mounted) return;
        Navigator.pop(context, widget.borrowerId);
      } else {
        final id = await repo.createBorrower(params);
        if (!mounted) return;
        Navigator.pop(context, id);
      }
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingInitial) {
      return const CustomAlertDialog(
        title: 'Cargando…',
        isLoading: true,
        content: SizedBox(
          height: 80,
          child: Center(child: CircularProgressIndicator()),
        ),
        onSave: null,
      );
    }

    return CustomAlertDialog(
      title: widget._isEdit ? 'Editar deudor' : 'Nuevo deudor',
      isLoading: _saving || _capturingGeo,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextField(controller: _nameC, label: 'Nombre completo'),
          const SizedBox(height: 12),
          CustomTextField(controller: _addressC, label: 'Dirección'),
          const SizedBox(height: 12),
          CustomTextField(controller: _phoneC, label: 'Teléfono de contacto'),
          const SizedBox(height: 12),
          OutlinedPrimaryButton(
            label: _latitude != null
                ? 'Ubicación capturada'
                : 'Capturar ubicación',
            icon: Icons.location_on_outlined,
            onPressed: _capturingGeo ? null : _captureLocation,
          ),
        ],
      ),
      onSave: _save,
    );
  }
}
