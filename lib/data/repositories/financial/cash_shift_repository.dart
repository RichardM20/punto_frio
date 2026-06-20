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

  CashShiftReportComposer get _reportComposer =>
      CashShiftReportComposer(ledgerService: _ledgerService);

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
      openingBalances: shift.ledgerOpeningBalances(),
      accountNames: accountNames,
    );
  }

  /// Abre turno; [openedBy] / [openedByName] son del operador actual.
  Future<String> openShift({
    required String mainAccountId,
    Map<String, int> operatingOpenings = const {},
    Map<String, int> openingBalances = const {},
    String? bankOperatingAccountId,
    int? bankOpeningBalanceCop,
    required String openedBy,
    required String openedByName,
  }) {
    return _service.openShift(
      OpenCashShiftParams(
        userId: _businessUserId,
        openedBy: openedBy,
        openedByName: openedByName,
        mainAccountId: mainAccountId,
        operatingOpenings: operatingOpenings,
        openingBalances: openingBalances,
        bankOperatingAccountId: bankOperatingAccountId,
        bankOpeningBalanceCop: bankOpeningBalanceCop,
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
    int? bankExpectedClosingCop,
    int? bankClosingBalanceCop,
    int? bankVarianceCop,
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
        bankExpectedClosingCop: bankExpectedClosingCop,
        bankClosingBalanceCop: bankClosingBalanceCop,
        bankVarianceCop: bankVarianceCop,
      ),
    );
  }

  /// Desglose de ventas por cuenta y método de pago del turno [shift].
  Future<CashShiftSalesPaymentBreakdown> buildSalesPaymentBreakdown({
    required CashShiftModel shift,
    required Map<String, String> accountNames,
  }) {
    return _ledgerService.buildSalesPaymentBreakdown(
      userId: _businessUserId,
      shiftId: shift.id,
      accountNames: accountNames,
    );
  }

  /// Reporte Z de un turno ya cerrado en Firestore.
  Future<CashShiftReportData> buildClosedShiftReport({
    required CashShiftModel shift,
    required Map<String, String> accountNames,
    required String businessDisplayName,
  }) {
    return _reportComposer.build(
      shift: shift,
      accountNames: accountNames,
      businessDisplayName: businessDisplayName,
    );
  }

  /// Reporte Z inmediatamente tras cerrar (snapshot del wizard).
  Future<CashShiftReportData> buildReportFromCloseSnapshot({
    required CashShiftModel shiftBeforeClose,
    required CashShiftLedgerSummary ledger,
    required Map<String, int> expectedClosing,
    required Map<String, int> countedClosing,
    required Map<String, int> variances,
    required Map<String, String> accountNames,
    required String businessDisplayName,
    required String closedByName,
    String? notes,
    DateTime? closedAt,
    int? bankClosingBalanceCop,
    int? bankVarianceCop,
  }) async {
    final salesBreakdown = await buildSalesPaymentBreakdown(
      shift: shiftBeforeClose,
      accountNames: accountNames,
    );
    return _reportComposer.buildFromCloseSnapshot(
      shiftBeforeClose: shiftBeforeClose,
      ledger: ledger,
      expectedClosing: expectedClosing,
      countedClosing: countedClosing,
      variances: variances,
      accountNames: accountNames,
      businessDisplayName: businessDisplayName,
      closedByName: closedByName,
      salesBreakdown: salesBreakdown,
      notes: notes,
      closedAt: closedAt,
      bankClosingBalanceCop: bankClosingBalanceCop,
      bankVarianceCop: bankVarianceCop,
    );
  }
}
