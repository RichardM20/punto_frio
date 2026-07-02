import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Alta de deuda: deudor + líneas fiadas.
class CreateDebtController extends GetxController {
  static CreateDebtController get to => Get.find<CreateDebtController>();

  /// [preselectedDebtorId] opcional (p. ej. query de ruta).
  CreateDebtController({
    required DebtRepository debtRepository,
    this.preselectedDebtorId,
  }) : _debtRepository = debtRepository;

  final DebtRepository _debtRepository;
  final String? preselectedDebtorId;

  /// Deudores del usuario (stream).
  final debtors = <DebtorModel>[].obs;

  /// Id del deudor elegido en el formulario.
  final selectedDebtorId = ''.obs;

  /// Campo de búsqueda de deudor (mismo patrón que ventas).
  final debtorSearchController = TextEditingController();

  /// Texto activo del buscador de deudor.
  final debtorSearchQuery = ''.obs;

  /// Fuerza recrear el dropfield al limpiar búsqueda.
  final debtorSearchFieldEpoch = 0.obs;

  /// Líneas del borrador antes de confirmar el fiado.
  final lines = <CreateDebtLineInput>[].obs;

  /// Evita doble envío mientras [submitDebt] está en curso.
  final isSubmitting = false.obs;
  StreamSubscription<List<DebtorModel>>? _debtorsSub;

  /// Suma de subtotales pactados (COP) del borrador.
  int get draftTotalCop =>
      lines.fold(0, (sum, line) => sum + line.lineTotalCop);

  /// Puede enviarse a Firestore (validación mínima en UI).
  bool get canSubmitDraft =>
      selectedDebtorId.value.trim().isNotEmpty && lines.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    _debtorsSub = _debtRepository.watchDebtors().listen((list) {
      debtors.assignAll(list);
      // Preselección única (p. ej. alta desde detalle): solo si aún no eligió deudor.
      if (preselectedDebtorId != null &&
          preselectedDebtorId!.isNotEmpty &&
          selectedDebtorId.value.isEmpty) {
        selectedDebtorId.value = preselectedDebtorId!;
      }
    });
  }

  @override
  void onClose() {
    _debtorsSub?.cancel();
    debtorSearchController.dispose();
    super.onClose();
  }

  /// Actualiza el filtro del buscador de deudor.
  void updateDebtorSearchQuery(String query) {
    debtorSearchQuery.value = query.trim();
  }

  /// Vacía el buscador y reinicia el estado interno del autocomplete.
  void resetDebtorSearch() {
    debtorSearchQuery.value = '';
    debtorSearchController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debtorSearchFieldEpoch.value++;
    });
  }

  /// Selecciona un deudor desde el dropfield y limpia la búsqueda.
  void selectDebtor(DebtorModel debtor) {
    selectedDebtorId.value = debtor.id;
    resetDebtorSearch();
  }

  /// Quita la selección actual para elegir otro deudor.
  void clearSelectedDebtor() {
    selectedDebtorId.value = '';
    resetDebtorSearch();
  }

  DebtorModel? debtorById(String id) {
    for (final debtor in debtors) {
      if (debtor.id == id) return debtor;
    }
    return null;
  }

  /// Añade una línea al borrador.
  void addLine(CreateDebtLineInput line) {
    lines.add(line);
  }

  /// Quita una línea por índice.
  void removeLineAt(int index) {
    if (index >= 0 && index < lines.length) {
      lines.removeAt(index);
    }
  }

  final isCreatingDebtor = false.obs;

  /// Crea un deudor y deja el stream actualizado; retorna el id o null si falla.
  Future<String?> createDebtor({
    required String name,
    String phone = '',
  }) async {
    isCreatingDebtor.value = true;
    try {
      return await _debtRepository.createDebtor(name: name, phone: phone);
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      return null;
    } finally {
      isCreatingDebtor.value = false;
    }
  }

  /// Valida deudor y líneas, llama a [DebtRepository.createDebt] y limpia el borrador si OK.
  ///
  /// Devuelve el id de la deuda creada o `null` si validación o red fallan.
  Future<String?> submitDebt() async {
    isSubmitting.value = true;
    try {
      final did = selectedDebtorId.value.trim();
      if (did.isEmpty) {
        CustomSnackbar.showFailure(
          const ValidationFailure('Selecciona un deudor.'),
        );
        return null;
      }
      if (lines.isEmpty) {
        CustomSnackbar.showFailure(
          const ValidationFailure('Agrega al menos un producto.'),
        );
        return null;
      }
      DebtorModel? debtor;
      for (final d in debtors) {
        if (d.id == did) {
          debtor = d;
          break;
        }
      }
      final name = debtor?.name ?? '';
      final debtId = await _debtRepository.createDebt(
        CreateDebtParams(
          debtorId: did,
          debtorName: name,
          lines: lines.toList(),
        ),
      );

      selectedDebtorId.value = '';
      lines.clear();
      resetDebtorSearch();
      return debtId;
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }
}
