import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Controlador para registrar un proveedor nuevo.
class CreateSupplierController extends GetxController {
  /// Crea el controlador con repositorio de proveedores.
  CreateSupplierController({required OperationalExpenseRepository repository})
    : _repository = repository;

  final OperationalExpenseRepository _repository;
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final initialBalanceController = TextEditingController();
  final initialNoteController = TextEditingController();
  final isSubmitting = false.obs;

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    initialBalanceController.dispose();
    initialNoteController.dispose();
    super.onClose();
  }

  /// Registra proveedor y retorna id cuando la operación se completa.
  Future<String?> submit() async {
    isSubmitting.value = true;
    try {
      final initialBalance =
          extractNumbersOnly(initialBalanceController.text) ?? 0;
      final params = CreateSupplierParams(
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        initialBalanceCop: initialBalance,
        initialNote: initialNoteController.text.trim(),
      );
      final id = await _repository.createSupplier(params);
      return id;
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }
}
