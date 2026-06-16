import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Casos de uso de turnos de caja (`cash_shifts`).
class CashShiftRepository {
  CashShiftRepository({
    required CashShiftFirestoreService service,
    required CashShiftLedgerService ledgerService,
    required UserSessionStorageService userSessionStorage,
  }) : _service = service,
       _ledgerService = ledgerService,
       _userSessionStorage = userSessionStorage;

  final CashShiftFirestoreService _service;
  final CashShiftLedgerService _ledgerService;
  final UserSessionStorageService _userSessionStorage;

  String get _businessUserId => _userSessionStorage.businessUserId;

  /// Turno abierto del negocio en tiempo real.
  Stream<CashShiftModel?> watchOpenShift() {
    return _service.watchOpenShiftMap(_businessUserId).map((map) {
      if (map == null) return null;
      return CashShiftModel.fromMap(map);
    });
  }

  /// Historial de turnos cerrados.
  Stream<List<CashShiftModel>> watchClosedShifts({int limit = 50}) {
    return _service
        .watchClosedShiftMaps(_businessUserId, limit: limit)
        .map((maps) => maps.map(CashShiftModel.fromMap).toList());
  }

  /// Resumen de movimientos del turno para wizard de cierre y KPIs.
  Future<CashShiftLedgerSummary> buildShiftLedger({
    required CashShiftModel shift,
    required Map<String, String> accountNames,
  }) {
    return _ledgerService.buildShiftLedger(
      userId: _businessUserId,
      shiftId: shift.id,
      openingBalances: shift.openingBalances,
      accountNames: accountNames,
    );
  }

  /// Abre turno; [openedBy] / [openedByName] son del operador actual.
  Future<String> openShift({
    required String mainAccountId,
    required Map<String, int> openingBalances,
    required String openedBy,
    required String openedByName,
  }) {
    return _service.openShift(
      OpenCashShiftParams(
        userId: _businessUserId,
        openedBy: openedBy,
        openedByName: openedByName,
        mainAccountId: mainAccountId,
        openingBalances: openingBalances,
      ),
    );
  }

  /// Cierra el turno [shiftId] con arqueo y saldos esperados del ledger.
  Future<void> closeShift({
    required CashShiftModel shift,
    required Map<String, int> countedClosing,
    required Map<String, String> accountNames,
    required String closedBy,
    required String closedByName,
    String? notes,
  }) async {
    final ledger = await buildShiftLedger(
      shift: shift,
      accountNames: accountNames,
    );
    await _service.closeShift(
      CloseCashShiftParams(
        userId: _businessUserId,
        shiftId: shift.id,
        closedBy: closedBy,
        closedByName: closedByName,
        countedClosing: countedClosing,
        expectedClosing: ledger.expectedClosingByAccountId,
        notes: notes,
      ),
    );
  }
}
