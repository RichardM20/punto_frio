import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Carga y persiste atajos de venta con estrategia local-first y respaldo Firestore.
class SalesShortcutRepository {
  SalesShortcutRepository({
    required SalesRepository salesRepository,
    required SalesShortcutFirestoreService shortcutFirestoreService,
    required UserSessionStorageService userSessionStorage,
    SalesShortcutLocalStorage? localStorage,
  }) : _salesRepository = salesRepository,
       _remote = shortcutFirestoreService,
       _userSessionStorage = userSessionStorage,
       _local = localStorage ?? SalesShortcutLocalStorage();

  final SalesRepository _salesRepository;
  final SalesShortcutFirestoreService _remote;
  final UserSessionStorageService _userSessionStorage;
  final SalesShortcutLocalStorage _local;

  String get _userId => _userSessionStorage.businessUserId;

  /// Carga top semanal y recientes de hoy; prioriza cache local.
  Future<({
    List<SaleShortcutEntry> weeklyTop,
    List<SaleShortcutEntry> todayRecent,
    SalesShortcutSource source,
  })> loadShortcuts({DateTime? anchor}) async {
    final now = anchor ?? DateTime.now();
    final weekKey = salesShortcutWeekKey(now);
    final dayKey = salesShortcutDayKey(now);

    final localWeekly = await _local.readWeekly(_userId, weekKey);
    final localDaily = await _local.readDaily(_userId, dayKey);
    if (_hasShortcutData(localWeekly) || _hasShortcutData(localDaily)) {
      return (
        weeklyTop: localWeekly ?? const <SaleShortcutEntry>[],
        todayRecent: localDaily ?? const <SaleShortcutEntry>[],
        source: SalesShortcutSource.local,
      );
    }

    final remoteWeekly = await _remote.readWeekly(userId: _userId, weekKey: weekKey);
    final remoteDaily = await _remote.readDaily(userId: _userId, dayKey: dayKey);
    if (_hasShortcutData(remoteWeekly) || _hasShortcutData(remoteDaily)) {
      final weekly = remoteWeekly ?? const <SaleShortcutEntry>[];
      final daily = remoteDaily ?? const <SaleShortcutEntry>[];
      await _persistLocal(weekKey: weekKey, dayKey: dayKey, weekly: weekly, daily: daily);
      return (
        weeklyTop: weekly,
        todayRecent: daily,
        source: SalesShortcutSource.remote,
      );
    }

    final computed = await _computeFromSalesHistory(now);
    await _persistAll(
      weekKey: weekKey,
      dayKey: dayKey,
      weekly: computed.weeklyTop,
      daily: computed.todayRecent,
    );
    return (
      weeklyTop: computed.weeklyTop,
      todayRecent: computed.todayRecent,
      source: computed.weeklyTop.isEmpty && computed.todayRecent.isEmpty
          ? SalesShortcutSource.empty
          : SalesShortcutSource.computed,
    );
  }

  /// Actualiza ranking/recientes tras confirmar una venta.
  Future<void> recordSaleSignals({
    required List<SaleShortcutSignal> signals,
    required DateTime soldAt,
  }) async {
    if (signals.isEmpty) return;
    final weekKey = salesShortcutWeekKey(soldAt);
    final dayKey = salesShortcutDayKey(soldAt);

    final weeklyExisting =
        await _local.readWeekly(_userId, weekKey) ??
        await _remote.readWeekly(userId: _userId, weekKey: weekKey) ??
        const <SaleShortcutEntry>[];
    final dailyExisting =
        await _local.readDaily(_userId, dayKey) ??
        await _remote.readDaily(userId: _userId, dayKey: dayKey) ??
        const <SaleShortcutEntry>[];

    final weekly = mergeWeeklyShortcutEntries(
      existing: weeklyExisting,
      signals: signals,
    );
    final daily = mergeTodayRecentShortcutEntries(
      existing: dailyExisting,
      signals: signals.reversed,
    );

    await _persistAll(
      weekKey: weekKey,
      dayKey: dayKey,
      weekly: weekly,
      daily: daily,
    );
  }

  Future<({
    List<SaleShortcutEntry> weeklyTop,
    List<SaleShortcutEntry> todayRecent,
  })> _computeFromSalesHistory(DateTime anchor) async {
    final (weekStart, weekEnd) = salesShortcutWeekRange(anchor);
    final (dayStart, dayEnd) = salesShortcutDayRange(anchor);

    final weekSales = await _salesRepository.getSales(
      startInclusive: weekStart,
      endExclusive: weekEnd,
    );
    final daySales = weekSales.where((sale) {
      final date = sale.date;
      return !date.isBefore(dayStart) && date.isBefore(dayEnd);
    }).toList();

    final weekSignals = await _signalsForSales(weekSales);
    final daySignals = await _signalsForSales(daySales);

    return (
      weeklyTop: aggregateWeeklyTopShortcuts(weekSignals),
      todayRecent: mergeTodayRecentShortcutEntries(
        existing: const [],
        signals: daySignals.reversed,
      ),
    );
  }

  Future<List<SaleShortcutSignal>> _signalsForSales(List<SaleModel> sales) async {
    final out = <SaleShortcutSignal>[];
    for (final sale in sales) {
      final details = await _salesRepository.getSaleDetails(sale.id);
      for (final detail in details) {
        final signal = saleShortcutSignalFromDetail(detail, sale.date);
        if (signal != null) out.add(signal);
      }
    }
    return out;
  }

  bool _hasShortcutData(List<SaleShortcutEntry>? entries) =>
      entries != null && entries.isNotEmpty;

  Future<void> _persistLocal({
    required String weekKey,
    required String dayKey,
    required List<SaleShortcutEntry> weekly,
    required List<SaleShortcutEntry> daily,
  }) async {
    if (weekly.isNotEmpty) {
      await _local.writeWeekly(userId: _userId, weekKey: weekKey, entries: weekly);
    }
    if (daily.isNotEmpty) {
      await _local.writeDaily(userId: _userId, dayKey: dayKey, entries: daily);
    }
  }

  Future<void> _persistAll({
    required String weekKey,
    required String dayKey,
    required List<SaleShortcutEntry> weekly,
    required List<SaleShortcutEntry> daily,
  }) async {
    await _persistLocal(weekKey: weekKey, dayKey: dayKey, weekly: weekly, daily: daily);
    try {
      if (weekly.isNotEmpty) {
        await _remote.writeWeekly(
          userId: _userId,
          weekKey: weekKey,
          entries: weekly,
        );
      }
      if (daily.isNotEmpty) {
        await _remote.writeDaily(
          userId: _userId,
          dayKey: dayKey,
          entries: daily,
        );
      }
    } catch (e) {
      LoggerService.warning(
        'SalesShortcutRepository',
        'No se pudo respaldar atajos en Firestore: $e',
      );
    }
  }
}
