import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/quarter_extracts/widgets/mobile/quarter_picker_sheet.dart';
import 'package:punto_frio_donde_angel/modules/quarter_extracts/widgets/picker/quarter_picker_content.dart';
import 'package:punto_frio_donde_angel/modules/quarter_extracts/widgets/web/quarter_picker_dialog.dart';

/// Abre selector de trimestre (sheet en movil / dialog en tablet y escritorio).
void openQuarterPicker({
  required BuildContext context,
  required QuarterExtractKind kind,
}) {
  final quarters = availableCalendarQuarters();
  final title = kind == QuarterExtractKind.sales
      ? 'Extracto de ventas'
      : 'Extracto de compras';

  if (PlatformLayout.usesWideLayoutForContext(context)) {
    openQuarterPickerDialog(kind: kind, title: title, quarters: quarters);
  } else {
    openQuarterPickerSheet(kind: kind, title: title, quarters: quarters);
  }
}
