import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Controlador para registrar un proveedor nuevo.
class CreateSupplierController extends GetxController {
  static CreateSupplierController get to =>
      Get.find<CreateSupplierController>();

  /// Crea el controlador con repositorio de proveedores.
  CreateSupplierController({required OperationalExpenseRepository repository})
    : _repository = repository;

  final OperationalExpenseRepository _repository;
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final isSubmitting = false.obs;
  final canSubmitDraft = false.obs;

  /// Id del último proveedor creado (para selección en flujos embebidos).
  String? lastCreatedSupplierId;

  @override
  void onInit() {
    super.onInit();
    nameController.addListener(onCanSubmitDraft);
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.onClose();
  }

  /// Condiciones mínimas para habilitar guardado.
  void onCanSubmitDraft() {
    final name = nameController.text.trim();
    canSubmitDraft.value = name.isNotEmpty;
  }

  /// Muestra errores de validación previos al diálogo de confirmación.
  bool validateForSubmit() {
    if (nameController.text.trim().isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Indica el nombre del proveedor.'),
      );
      return false;
    }
    final email = emailController.text.trim();
    if (email.isNotEmpty && !GetUtils.isEmail(email)) {
      CustomSnackbar.showFailure(
        const ValidationFailure('El email no tiene un formato válido.'),
      );
      return false;
    }
    return true;
  }

  /// Registra proveedor y retorna id cuando la operación se completa.
  Future<String?> submit() async {
    if (!validateForSubmit()) return null;
    isSubmitting.value = true;
    try {
      final params = CreateSupplierParams(
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        email: emailController.text.trim(),
      );
      final id = await _repository.createSupplier(params);
      lastCreatedSupplierId = id;
      _clearForm();
      return id;
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  void _clearForm() {
    nameController.clear();
    phoneController.clear();
    emailController.clear();
    update();
  }
}
