import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/record_owner_profit_withdrawal_sheet.dart';

/// Estado de periodo y snapshot del resumen «Semana a semana».
///
/// Convención de rango: **[startInclusive, endExclusive)**, alineada con
/// [PeriodSelector] y [HistoryController].
class WeekSummaryController extends GetxController {
  static WeekSummaryController get to => Get.find<WeekSummaryController>();

  WeekSummaryController({
    required WeekSummaryRepository repository,
    required FinancialRepository financialRepository,
    required UserSessionStorageService userSessionStorage,
  }) : _repository = repository,
       _financialRepository = financialRepository,
       _userSessionStorage = userSessionStorage,
       selectedRange = Rx<DateTimeRange>(initialDayRange());

  final WeekSummaryRepository _repository;
  final FinancialRepository _financialRepository;
  final UserSessionStorageService _userSessionStorage;

  /// Rango activo del selector Día / Semana / Mes.
  final Rx<DateTimeRange> selectedRange;

  /// Granularidad actual (Día / Semana / Mes) para reglas de UI (p. ej. Recaudar).
  final Rx<PeriodFilter> periodGranularity = PeriodFilter.day.obs;

  final Rxn<WeekSummarySnapshot> snapshot = Rxn<WeekSummarySnapshot>();
  final RxBool loading = false.obs;

  /// Mes civil activo (`YYYY-MM`) cuando el filtro es Mes.
  final RxnString calendarMonthKey = RxnString();

  /// Retiro / reinversión / pendiente para [calendarMonthKey].
  final Rx<OwnerProfitDispositionStatus> ownerProfitDispositionStatus =
      OwnerProfitDispositionStatus.pending.obs;

  final RxBool dispositionLoading = false.obs;
  final RxBool dispositionSubmitting = false.obs;

  /// Filtro Mes + ganancia dueño sugerida > 0 + sin disposición previa.
  bool get canRecordOwnerProfitDisposition =>
      periodGranularity.value == PeriodFilter.month &&
      (snapshot.value?.gananciaDuenoSugeridaCop ?? 0) > 0 &&
      ownerProfitDispositionStatus.value == OwnerProfitDispositionStatus.pending;

  /// Solo habilita acciones mensuales con filtro Mes y ganancia sugerida > 0.
  bool get monthDispositionSectionVisible =>
      periodGranularity.value == PeriodFilter.month &&
      (snapshot.value?.gananciaDuenoSugeridaCop ?? 0) > 0;

  String get performedByName {
    final n = _userSessionStorage.userName.trim();
    return n.isEmpty ? 'Usuario' : n;
  }

  /// Solo Día / Semana / Mes (desde [PeriodSelector]).
  void onPeriodGranularityChanged(PeriodFilter filter) {
    periodGranularity.value = filter;
  }

  /// Actualiza el rango cuando [PeriodSelector] notifica un cambio.
  void onPeriodChanged(DateTimeRange range) {
    selectedRange.value = range;
    loadSnapshot();
  }

  /// Recarga métricas para [selectedRange].
  Future<void> loadSnapshot() async {
    loading.value = true;
    try {
      final s = await _repository.loadSnapshot(
        startInclusive: selectedRange.value.start,
        endExclusive: selectedRange.value.end,
      );
      snapshot.value = s;
      await loadOwnerProfitDispositionStatus();
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      loading.value = false;
    }
  }

  /// Lee retiro / reinversión del mes mostrado (solo si filtro Mes).
  Future<void> loadOwnerProfitDispositionStatus() async {
    if (periodGranularity.value != PeriodFilter.month) {
      calendarMonthKey.value = null;
      ownerProfitDispositionStatus.value = OwnerProfitDispositionStatus.pending;
      return;
    }
    final key = calendarMonthKeyFromMonthRangeStart(selectedRange.value.start);
    calendarMonthKey.value = key;
    dispositionLoading.value = true;
    try {
      ownerProfitDispositionStatus.value = await _financialRepository
          .getOwnerProfitDispositionStatus(calendarMonthKey: key);
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      dispositionLoading.value = false;
    }
  }

  void openRecaudarSheet() {
    final snap = snapshot.value;
    final key = calendarMonthKey.value;
    if (snap == null || key == null || !canRecordOwnerProfitDisposition) return;
    openRecordOwnerProfitWithdrawalSheet(
      calendarMonthKey: key,
      suggestedAmountCop: snap.gananciaDuenoSugeridaCop,
      onSuccess: () async {
        await loadOwnerProfitDispositionStatus();
        await loadSnapshot();
      },
    );
  }

  Future<void> confirmReinvertir() async {
    final snap = snapshot.value;
    final key = calendarMonthKey.value;
    if (snap == null || key == null || !canRecordOwnerProfitDisposition) return;
    if (dispositionSubmitting.value) return;

    final suggested = snap.gananciaDuenoSugeridaCop;
    final confirmed = await Get.dialog<bool>(
      CustomAlertDialog(
        title: 'Reinvertir ganancias',
        saveButtonLabel: 'CONFIRMAR',
        cancelButtonLabel: 'CANCELAR',
        content: Text(
          'Registrarás que no retiras la ganancia sugerida del dueño '
          '(${suggested.toCOP}) por esta vía en el mes $key.\n\n'
          'No se debita ninguna cuenta. Después no podrás usar «Recaudar» '
          'para este mes en la app.',
        ),
        onCancel: () => Get.back(result: false),
        onSave: () => Get.back(result: true),
      ),
    );
    if (confirmed != true) return;

    dispositionSubmitting.value = true;
    try {
      await _financialRepository.recordOwnerProfitReinvestDecision(
        calendarMonthKey: key,
        performedByName: performedByName,
        suggestedAmountCop: suggested,
      );
      CustomSnackbar.showSuccess(
        title: 'Listo',
        message: 'Reinversión registrada para $key',
      );
      await loadOwnerProfitDispositionStatus();
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      dispositionSubmitting.value = false;
    }
  }
}
