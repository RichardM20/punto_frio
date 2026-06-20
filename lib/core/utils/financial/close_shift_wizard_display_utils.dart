import 'package:punto_frio_donde_angel/core/utils/formatters/date_format_utils.dart';

/// Textos de presentación del wizard de cierre (Stitch 08–10).
abstract final class CloseShiftWizardDisplayUtils {
  static String periodLabel({
    required DateTime? openedAt,
    DateTime? closedAt,
    bool untilNow = false,
  }) {
    if (openedAt == null) return '-';
    final open = formatDayMonthTimeAmPmEs(openedAt);
    if (untilNow) return '$open – ahora';
    if (closedAt != null) {
      return '$open – ${formatDayMonthTimeAmPmEs(closedAt)}';
    }
    return open;
  }

  static String shiftReferenceLabel(String? shiftId) {
    if (shiftId == null || shiftId.isEmpty) return '';
    return 'Turno $shiftId';
  }
}
