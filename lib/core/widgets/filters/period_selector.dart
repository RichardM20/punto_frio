import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_deding_text_styles.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/core/utils/formatters/date_format_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/pickers/calendar_day_filter_picker.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Selector de periodo con diseño "pill" + navegación de rango.
///
/// Este widget administra estado local de periodo/rango y notifica cambios
/// hacia afuera mediante [onPeriodChanged].
///
/// [onPeriodGranularityChanged] notifica solo cuando cambia Día / Semana / Mes
/// (p. ej. habilitar acciones mensuales en «Semana a semana»).
///
/// Casos de uso:
/// - Filtrar listados por día/semana/mes.
/// - Mostrar al usuario el rango activo y permitir navegar periodos vecinos.
class PeriodSelector extends StatefulWidget {
  /// Callback que entrega el periodo y rango activo cada vez que cambian.
  final Function(DateTimeRange) onPeriodChanged;

  /// Opcional: solo cuando el usuario cambia entre Día, Semana y Mes.
  final ValueChanged<PeriodFilter>? onPeriodGranularityChanged;

  /// Rango inicial (p. ej. al abrir sheet de filtros con el periodo activo del listado).
  final DateTimeRange? initialRange;

  /// Granularidad inicial alineada con [initialRange].
  final PeriodFilter? initialPeriod;

  const PeriodSelector({
    super.key,
    required this.onPeriodChanged,
    this.onPeriodGranularityChanged,
    this.initialRange,
    this.initialPeriod,
  });

  @override
  State<PeriodSelector> createState() => _PeriodSelectorState();
}

class _PeriodSelectorState extends State<PeriodSelector> {
  /// Periodo actualmente seleccionado por el usuario.
  late PeriodFilter _selectedPeriod;

  /// Rango actual derivado de [_selectedPeriod] y fecha ancla.
  late DateTimeRange _selectedRange;

  @override
  void initState() {
    super.initState();
    _selectedPeriod = widget.initialPeriod ?? PeriodFilter.day;
    if (widget.initialRange != null) {
      final r = widget.initialRange!;
      _selectedRange = _clampToToday(
        DateTimeRange(
          start: DateTime(r.start.year, r.start.month, r.start.day),
          end: DateTime(
            r.end.year,
            r.end.month,
            r.end.day,
          ).subtract(const Duration(days: 1)),
        ),
      );
    } else {
      _selectedRange = _clampToToday(
        _getRangeFromDate(DateTime.now(), _selectedPeriod),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onPeriodGranularityChanged?.call(_selectedPeriod);
      callCallbackRange(_selectedRange);
    });
  }

  void callCallbackRange(DateTimeRange range) {
    final start = DateTime(
      range.start.year,
      range.start.month,
      range.start.day,
    );
    // Fin exclusivo a medianoche del día siguiente para cubrir todo el día final.
    final end = DateTime(
      range.end.year,
      range.end.month,
      range.end.day,
    ).add(const Duration(days: 1));

    widget.onPeriodChanged(DateTimeRange(start: start, end: end));
  }

  /// Construye un [DateTimeRange] en base a [date] y [period].
  ///
  /// Convenciones:
  /// - Día: inicio y fin en el mismo día.
  /// - Semana: lun-dom.
  /// - Mes: primer y último día del mes.
  DateTimeRange _getRangeFromDate(DateTime date, PeriodFilter period) {
    switch (period) {
      case PeriodFilter.day:
        return DateTimeRange(
          start: DateTime(date.year, date.month, date.day),
          end: DateTime(date.year, date.month, date.day),
        );
      case PeriodFilter.week:
        final start = date.subtract(Duration(days: date.weekday - 1));
        final end = start.add(const Duration(days: 6));
        return DateTimeRange(start: start, end: end);
      case PeriodFilter.month:
        final start = DateTime(date.year, date.month, 1);
        final end = DateTime(date.year, date.month + 1, 0);
        return DateTimeRange(start: start, end: end);
    }
  }

  /// Limita el rango para no navegar ni mostrar periodos posteriores al actual.
  DateTimeRange _clampToToday(DateTimeRange candidate) {
    final todayRange = _getRangeFromDate(DateTime.now(), _selectedPeriod);
    if (candidate.start.isAfter(todayRange.start)) {
      return todayRange;
    }
    return candidate;
  }

  /// Cambia el tipo de periodo y recalcula el rango con la fecha ancla actual.
  void _updatePeriod(PeriodFilter newPeriod) {
    setState(() {
      _selectedPeriod = newPeriod;
      _selectedRange = _clampToToday(
        _getRangeFromDate(DateTime.now(), newPeriod),
      );
    });
    widget.onPeriodGranularityChanged?.call(newPeriod);
    callCallbackRange(_selectedRange);
  }

  /// Navega hacia adelante/atrás en días y recalcula el rango del periodo activo.
  ///
  /// [days] puede ser positivo (adelante) o negativo (atrás).
  void _navigateRange(int days) {
    final newStart = switch (_selectedPeriod) {
      PeriodFilter.day => _selectedRange.start.add(Duration(days: days)),
      PeriodFilter.week => _selectedRange.start.add(Duration(days: 7 * days)),
      PeriodFilter.month => DateTime(
        _selectedRange.start.year,
        _selectedRange.start.month + days,
        1,
      ),
    };
    var newRange = _getRangeFromDate(newStart, _selectedPeriod);
    if (days > 0) {
      newRange = _clampToToday(newRange);
    }
    setState(() {
      _selectedRange = newRange;
    });
    callCallbackRange(newRange);
  }

  /// Abre el selector de día y llama a [onDaySelected] con el día seleccionado.
  Future<void> _onDaySelected() async {
    final picked = await pickCalendarDayForFilter(
      context,
      initialDate: _selectedRange.start,
    );
    if (!context.mounted) return;
    if (picked != null) {
      _selectedPeriod = PeriodFilter.day;
      _selectedRange = DateTimeRange(start: picked, end: picked);
      callCallbackRange(_selectedRange);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final canNavigateForward = _selectedRange.end.isBefore(
      _getRangeFromDate(DateTime.now(), _selectedPeriod).start,
    );
    return Container(
      constraints: BoxConstraints(maxWidth: kIsWeb ? 360 : double.infinity),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, 2),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          // Selector tipo "pill"
          Center(
            child: Container(
              decoration: BoxDecoration(
                color: AppDesignColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(40),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildPillOption(PeriodFilter.day, 'Día'),
                  _buildPillOption(PeriodFilter.week, 'Semana'),
                  _buildPillOption(PeriodFilter.month, 'Mes'),
                ],
              ),
            ),
          ),

          // Rango de fechas con navegación
          GestureDetector(
            onTap: () {
              if (_selectedPeriod == PeriodFilter.day) {
                _onDaySelected();
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _navigateRange(-1),
                    icon: const Icon(Icons.chevron_left),
                    style: IconButton.styleFrom(
                      backgroundColor: AppDesignColors.surfaceContainerLow,
                      shape: const CircleBorder(),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          _formatRangeTitle(_selectedRange, _selectedPeriod),
                          style: AppDesignTextStyles.semiboldInter16(
                            AppDesignColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatRangeSubtitle(_selectedRange),
                          style: AppDesignTextStyles.regularInter13(
                            AppDesignColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: canNavigateForward
                        ? () => _navigateRange(1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                    style: IconButton.styleFrom(
                      backgroundColor: AppDesignColors.surfaceContainerLow,
                      shape: const CircleBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Renderiza una opción del selector de periodo.
  Widget _buildPillOption(PeriodFilter type, String label) {
    final isSelected = _selectedPeriod == type;
    return GestureDetector(
      onTap: () => _updatePeriod(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppDesignColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(40),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: (isSelected
                  ? AppDesignTextStyles.semiboldInter14(
                      AppDesignColors.onPrimary,
                    )
                  : AppDesignTextStyles.regularInter14(
                      AppDesignColors.onSurfaceVariant,
                    ))
              .copyWith(fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500),
        ),
      ),
    );
  }

  /// Título principal del rango según [period].
  String _formatRangeTitle(DateTimeRange range, PeriodFilter period) {
    if (period == PeriodFilter.day) {
      return formatDayMonthAbbrYearEs(range.start);
    }
    if (period == PeriodFilter.week) {
      return '${formatDayMonthAbbrEs(range.start)} – ${formatDayMonthAbbrEs(range.end)}';
    }
    return '${monthNameEs(range.start.month)} ${range.start.year}';
  }

  /// Subtítulo informativo del número de días incluidos en [range].
  String _formatRangeSubtitle(DateTimeRange range) {
    final daysDiff = range.end.difference(range.start).inDays + 1;
    return '$daysDiff día${daysDiff != 1 ? 's' : ''} seleccionado${daysDiff != 1 ? 's' : ''}';
  }
}
