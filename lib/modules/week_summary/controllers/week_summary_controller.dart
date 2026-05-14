import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Estado de periodo y snapshot del resumen «Semana a semana».
///
/// Convención de rango: **[startInclusive, endExclusive)**, alineada con
/// [PeriodSelector] y [HistoryController].
class WeekSummaryController extends GetxController {
  static WeekSummaryController get to => Get.find<WeekSummaryController>();

  WeekSummaryController({required WeekSummaryRepository repository})
    : _repository = repository,
      selectedRange = Rx<DateTimeRange>(initialDayRange());

  final WeekSummaryRepository _repository;

  /// Rango activo del selector Día / Semana / Mes.
  final Rx<DateTimeRange> selectedRange;

  /// Granularidad actual (Día / Semana / Mes) para reglas de UI (p. ej. Recaudar).
  final Rx<PeriodFilter> periodGranularity = PeriodFilter.day.obs;

  final Rxn<WeekSummarySnapshot> snapshot = Rxn<WeekSummarySnapshot>();
  final RxBool loading = false.obs;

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
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      loading.value = false;
    }
  }
}
