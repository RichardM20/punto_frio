import 'dart:async';

import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/financial/financial.dart';

/// Estado del turno de caja abierto/cerrado para toda la app.
class CashShiftController extends GetxController {
  CashShiftController({
    required CashShiftRepository repository,
    required UserSessionStorageService userSessionStorage,
  }) : _repository = repository,
       _userSessionStorage = userSessionStorage;

  static CashShiftController get to => Get.find<CashShiftController>();

  final CashShiftRepository _repository;
  final UserSessionStorageService _userSessionStorage;

  final Rxn<CashShiftModel> currentOpenShift = Rxn<CashShiftModel>();
  final RxList<CashShiftModel> closedShifts = <CashShiftModel>[].obs;
  final Rxn<CashShiftLedgerSummary> openShiftLedger = Rxn<CashShiftLedgerSummary>();
  final RxBool isLoadingLedger = false.obs;

  StreamSubscription<CashShiftModel?>? _openSub;
  StreamSubscription<List<CashShiftModel>>? _closedSub;

  bool get hasOpenShift => currentOpenShift.value != null;
  String? get openShiftId => currentOpenShift.value?.id;

  bool get isShiftOverdue {
    final shift = currentOpenShift.value;
    if (shift == null || !shift.isOpen) return false;
    return isCashShiftOverdue(openedAt: shift.openedAt);
  }

  String? get overdueShiftDateLabel {
    final openedAt = currentOpenShift.value?.openedAt;
    if (openedAt == null || !isShiftOverdue) return null;
    return formatDayMonthAbbrYearEs(openedAt);
  }

  bool get hasValidOpenShift => hasOpenShift && !isShiftOverdue;

  CashShiftModel? get lastClosedShift =>
      closedShifts.isNotEmpty ? closedShifts.first : null;

  int get salesTotalCop => openShiftLedger.value?.salesTotalCop ?? 0;
  int get expensesTotalCop => openShiftLedger.value?.expensesTotalCop ?? 0;
  int get netTotalCop => openShiftLedger.value?.netTotalCop ?? 0;

  @override
  void onInit() {
    super.onInit();
    _openSub = _repository.watchOpenShift().listen((shift) {
      currentOpenShift.value = shift;
      if (shift != null && shift.isOpen) {
        unawaited(refreshOpenShiftLedger());
      } else {
        openShiftLedger.value = null;
      }
    });
    _closedSub = _repository.watchClosedShifts().listen((list) {
      closedShifts.assignAll(list);
    });
  }

  @override
  void onClose() {
    _openSub?.cancel();
    _closedSub?.cancel();
    super.onClose();
  }

  Map<String, String> accountNamesById() {
    if (!Get.isRegistered<FinancialAccountsController>()) return const {};
    return {
      for (final account in FinancialAccountsController.to.accounts)
        account.id: account.name,
    };
  }

  /// Recarga KPIs y líneas del turno abierto.
  Future<CashShiftLedgerSummary?> refreshOpenShiftLedger() async {
    final shift = currentOpenShift.value;
    if (shift == null || !shift.isOpen) {
      openShiftLedger.value = null;
      return null;
    }
    try {
      isLoadingLedger.value = true;
      final summary = await _repository.buildShiftLedger(
        shift: shift,
        accountNames: accountNamesById(),
      );
      openShiftLedger.value = summary;
      return summary;
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
      return null;
    } finally {
      isLoadingLedger.value = false;
    }
  }

  /// Ledger fresco para el wizard de cierre.
  Future<CashShiftLedgerSummary?> loadLedgerForClose() =>
      refreshOpenShiftLedger();

  /// Abre turno de caja (solo dueño).
  Future<String?> openShift({
    required String mainAccountId,
    required Map<String, int> openingBalances,
  }) async {
    if (!_canManageCashShift()) return null;
    try {
      final shiftId = await _repository.openShift(
        mainAccountId: mainAccountId,
        openingBalances: openingBalances,
        openedBy: _userSessionStorage.userId,
        openedByName: _operatorName,
      );
      LoggerService.success('CashShiftController', 'Turno abierto: $shiftId');
      return shiftId;
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
      return null;
    }
  }

  /// Cierra el turno abierto con arqueo (solo dueño).
  Future<bool> closeShift({
    required Map<String, int> countedClosing,
    String? notes,
  }) async {
    if (!_canManageCashShift()) return false;
    final shift = currentOpenShift.value;
    if (shift == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure('No hay un turno de caja abierto.'),
      );
      return false;
    }
    try {
      await _repository.closeShift(
        shift: shift,
        countedClosing: countedClosing,
        accountNames: accountNamesById(),
        closedBy: _userSessionStorage.userId,
        closedByName: _operatorName,
        notes: notes,
      );
      LoggerService.success('CashShiftController', 'Turno cerrado: ${shift.id}');
      openShiftLedger.value = null;
      return true;
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
      return false;
    }
  }

  String get _operatorName {
    final name = _userSessionStorage.userName.trim();
    return name.isEmpty ? 'Operador' : name;
  }

  bool _canManageCashShift() {
    if (AuthorizationService.instance.capabilities.canManageFinancialAccounts) {
      return true;
    }
    CustomSnackbar.showFailure(
      const PermissionFailure('Solo el dueño puede gestionar el turno de caja.'),
    );
    return false;
  }
}
