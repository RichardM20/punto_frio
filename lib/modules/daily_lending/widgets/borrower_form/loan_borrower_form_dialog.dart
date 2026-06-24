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

  bool get _hasGeoLocation => _latitude != null && _longitude != null;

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
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      if (mounted) setState(() => _capturingGeo = false);
    }
  }

  void _clearLocation() {
    setState(() {
      _latitude = null;
      _longitude = null;
    });
  }

  Future<void> _save() async {
    final phone = _phoneC.text.trim();
    if (phone.isNotEmpty && phone.length != 10) {
      CustomSnackbar.showFailure(
        const ValidationFailure('El teléfono debe tener 10 dígitos.'),
      );
      return;
    }
    final params = CreateLoanBorrowerParams(
      fullName: _nameC.text.trim(),
      address: _addressC.text.trim(),
      phone: phone,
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
          CustomTextField(controller: _nameC, labelText: 'Nombre completo'),
          const SizedBox(height: 12),
          CustomTextField(controller: _addressC, labelText: 'Dirección'),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _phoneC,
            labelText: 'Teléfono de contacto',
            icon: Icons.phone_outlined,
            isNumber: true,
            maxLength: 10,
            validator: (_) => null,
          ),
          const SizedBox(height: 12),
          _BorrowerGeoLocationField(
            hasGeoLocation: _hasGeoLocation,
            isCapturing: _capturingGeo,
            latitude: _latitude,
            longitude: _longitude,
            onCapture: _captureLocation,
            onClear: _clearLocation,
          ),
        ],
      ),
      onSave: _save,
    );
  }
}

/// Captura / estado guardado de geolocalización (mobile y web).
class _BorrowerGeoLocationField extends StatelessWidget {
  const _BorrowerGeoLocationField({
    required this.hasGeoLocation,
    required this.isCapturing,
    required this.latitude,
    required this.longitude,
    required this.onCapture,
    required this.onClear,
  });

  final bool hasGeoLocation;
  final bool isCapturing;
  final double? latitude;
  final double? longitude;
  final VoidCallback onCapture;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    if (hasGeoLocation) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppDesignColors.successSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppDesignColors.successBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: AppDesignColors.onSuccess,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ubicación guardada',
                        style: AppDesignTextStyles.semiboldInter14(
                          AppDesignColors.onSuccess,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Se usará para abrir en Maps al ver el deudor.',
                        style: AppDesignTextStyles.regularInter12(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                      if (latitude != null && longitude != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          _coordsLabel(latitude!, longitude!),
                          style: AppDesignTextStyles.regularInter11(
                            AppDesignColors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Quitar ubicación',
                  onPressed: isCapturing ? null : onClear,
                  icon: Icon(
                    Icons.close,
                    color: AppDesignColors.onSurfaceVariant,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          OutlinedPrimaryButton(
            label: 'Actualizar ubicación',
            icon: Icons.my_location_outlined,
            height: 44,
            onPressed: isCapturing ? null : onCapture,
          ),
        ],
      );
    }

    return OutlinedPrimaryButton(
      label: isCapturing ? 'Capturando…' : 'Capturar ubicación',
      icon: Icons.location_on_outlined,
      onPressed: isCapturing ? null : onCapture,
    );
  }

  static String _coordsLabel(double lat, double lng) {
    return '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
  }
}
