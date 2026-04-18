import 'dart:async';

import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';
import 'package:punto_frio_donde_angel/core/widgets/custom_snackbars.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/data/repositories/debt_repository.dart';
import 'package:punto_frio_donde_angel/data/services/auth_firebase_service.dart';

/// Alta de deuda: deudor + líneas fiadas.
class CreateDebtController extends GetxController {
  /// [preselectedDebtorId] opcional (p. ej. query de ruta).
  CreateDebtController({
    required DebtRepository debtRepository,
    required AuthFirebaseService authService,
    this.preselectedDebtorId,
  }) : _debtRepository = debtRepository,
       _authService = authService;

  final DebtRepository _debtRepository;
  final AuthFirebaseService _authService;
  final String? preselectedDebtorId;

  final debtors = <DebtorModel>[].obs;
  final selectedDebtorId = ''.obs;
  final lines = <CreateDebtLineInput>[].obs;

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
    super.onClose();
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

  /// Crea un deudor y deja el stream actualizado; retorna el id o null si falla.
  Future<String?> createDebtor({
    required String name,
    String phone = '',
  }) async {
    try {
      return await _debtRepository.createDebtor(name: name, phone: phone);
    } catch (e, stack) {
      CustomSnackbar.showFailure(
        FailureMapper.fromAny(e, stackTrace: stack),
      );
      return null;
    }
  }

  /// Persiste la deuda y descuenta inventario.
  Future<String?> submitDebt() async {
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
    final uid = _authService.currentUser?.uid ?? '';
    final uname = _authService.currentUser?.displayName ?? '';
    try {
      final debtId = await _debtRepository.createDebt(
        CreateDebtParams(
          userId: uid,
          userName: uname,
          debtorId: did,
          debtorName: name,
          lines: lines.toList(),
        ),
      );
      CustomSnackbar.showSuccess(
        title: 'Deuda creada',
        message: 'El inventario se actualizó.',
      );
      return debtId;
    } catch (e, stack) {
      CustomSnackbar.showFailure(
        FailureMapper.fromAny(e, stackTrace: stack),
      );
      return null;
    }
  }
}
