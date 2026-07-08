import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';

/// Nombre de archivo seguro para extracto trimestral de compras.
String purchaseQuarterExtractPdfFileName({required QuarterPeriod quarter}) {
  return 'extracto_compras_${quarterFileSlug(quarter)}.pdf';
}
