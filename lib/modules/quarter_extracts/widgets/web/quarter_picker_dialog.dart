import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/quarter_extracts/controllers/quarter_extracts_controller.dart';
import 'package:punto_frio_donde_angel/modules/quarter_extracts/widgets/picker/quarter_picker_content.dart';

/// Dialogo centrado para elegir trimestre (tablet / escritorio ancho).
class QuarterPickerDialog extends StatelessWidget {
  const QuarterPickerDialog({
    super.key,
    required this.kind,
    required this.title,
    required this.quarters,
  });

  final QuarterExtractKind kind;
  final String title;
  final List<QuarterPeriod> quarters;

  @override
  Widget build(BuildContext context) {
    final controller = QuarterExtractsController.to;

    return Obx(
      () => CustomAlertDialog(
        title: title,
        showCancelButton: false,
        saveButtonLabel: 'CERRAR',
        onSave: controller.isExporting.value ? null : () => Get.back<void>(),
        content: SizedBox(
          width: double.maxFinite,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 420),
            child: QuarterPickerContent(
              kind: kind,
              quarters: quarters,
              isExporting: controller.isExporting.value,
              onQuarterSelected: (_) => Get.back<void>(),
            ),
          ),
        ),
      ),
    );
  }
}

void openQuarterPickerDialog({
  required QuarterExtractKind kind,
  required String title,
  required List<QuarterPeriod> quarters,
}) {
  Get.dialog<void>(
    QuarterPickerDialog(
      kind: kind,
      title: title,
      quarters: quarters,
    ),
    barrierDismissible: true,
  );
}
