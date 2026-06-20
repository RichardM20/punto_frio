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
  final Rxn<CashShiftLedgerSummary> openShiftLedger =
      Rxn<CashShiftLedgerSummary>();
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

  /// Turno cerrado con [closedAt] más reciente.
  CashShiftModel? get mostRecentlyClosedShift {
    CashShiftModel? latest;
    for (final shift in closedShifts) {
      final closed = shift.closedAt;
      if (closed == null) continue;
      if (latest == null || closed.isAfter(latest.closedAt!)) {
        latest = shift;
      }
    }
    return latest;
  }

  /// Fecha del cierre más reciente (por [CashShiftModel.closedAt]).
  DateTime? get lastClosedAt => mostRecentCashShiftClosedAt(
    closedShifts.map((shift) => shift.closedAt),
  );

  bool get canOpenNewShift => canOpenCashShiftAfterLastClose(
    lastClosedAt: lastClosedAt,
    lastClosedShiftOpenedAt: mostRecentlyClosedShift?.openedAt,
  );

  String? get openShiftBlockedMessage => cashShiftOpenBlockedMessage(
    lastClosedAt: lastClosedAt,
    lastClosedShiftOpenedAt: mostRecentlyClosedShift?.openedAt,
  );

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

  /// Arma el Reporte Z justo después de cerrar (snapshot del wizard).
  Future<CashShiftReportData?> buildReportFromCloseSnapshot({
    required CashShiftModel shiftBeforeClose,
    required CashShiftLedgerSummary ledger,
    required Map<String, int> expectedClosing,
    required Map<String, int> countedClosing,
    required Map<String, int> variances,
    String? notes,
    DateTime? closedAt,
    int? bankClosingBalanceCop,
    int? bankVarianceCop,
  }) async {
    try {
      final businessName = _userSessionStorage.userName.trim();
      return await _repository.buildReportFromCloseSnapshot(
        shiftBeforeClose: shiftBeforeClose,
        ledger: ledger,
        expectedClosing: expectedClosing,
        countedClosing: countedClosing,
        variances: variances,
        accountNames: accountNamesById(),
        businessDisplayName: businessName,
        closedByName: _operatorName,
        notes: notes,
        closedAt: closedAt,
        bankClosingBalanceCop: bankClosingBalanceCop,
        bankVarianceCop: bankVarianceCop,
      );
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
      return null;
    }
  }

  /// Reporte Z de un turno ya cerrado (historial).
  Future<CashShiftReportData?> buildClosedShiftReport(
    CashShiftModel shift,
  ) async {
    try {
      final businessName = _userSessionStorage.userName.trim();
      return await _repository.buildClosedShiftReport(
        shift: shift,
        accountNames: accountNamesById(),
        businessDisplayName: businessName,
      );
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
      return null;
    }
  }

  /// Abre turno de caja (dueño o ayudante).
  Future<String?> openShift({
    required String mainAccountId,
    Map<String, int> operatingOpenings = const {},
    Map<String, int> openingBalances = const {},
    String? bankOperatingAccountId,
    int? bankOpeningBalanceCop,
  }) async {
    if (!_canManageCashShift()) return null;
    final blocked = openShiftBlockedMessage;
    if (blocked != null) {
      CustomSnackbar.showFailure(ValidationFailure(blocked));
      return null;
    }
    try {
      final shiftId = await _repository.openShift(
        mainAccountId: mainAccountId,
        operatingOpenings: operatingOpenings,
        openingBalances: openingBalances,
        bankOperatingAccountId: bankOperatingAccountId,
        bankOpeningBalanceCop: bankOpeningBalanceCop,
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

  /// Cierra el turno abierto con arqueo (dueño o ayudante).
  Future<bool> closeShift({
    required Map<String, int> countedClosing,
    String? notes,
    int? bankExpectedClosingCop,
    int? bankClosingBalanceCop,
    int? bankVarianceCop,
  }) async {
    if (!_canManageCashShift()) return false;
    final shift = currentOpenShift.value;
    if (shift == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure('No hay un turno de caja abierto.'),
      );
      return false;
    }
    final closeBlocked = cashShiftCloseBlockedMessage(openedAt: shift.openedAt);
    if (closeBlocked != null) {
      CustomSnackbar.showFailure(ValidationFailure(closeBlocked));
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
        bankExpectedClosingCop: bankExpectedClosingCop,
        bankClosingBalanceCop: bankClosingBalanceCop,
        bankVarianceCop: bankVarianceCop,
      );
      LoggerService.success(
        'CashShiftController',
        'Turno cerrado: ${shift.id}',
      );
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
    if (AuthorizationService.instance.capabilities.canManageCashShift) {
      return true;
    }
    CustomSnackbar.showFailure(
      const PermissionFailure(
        'No tienes permiso para gestionar el turno de caja.',
      ),
    );
    return false;
  }
}
