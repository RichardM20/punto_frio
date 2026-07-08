import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/quarter_extracts/controllers/quarter_extracts_controller.dart';
import 'package:punto_frio_donde_angel/modules/quarter_extracts/widgets/picker/quarter_picker_content.dart';

/// Bottom sheet para elegir trimestre (movil / web estrecho).
class QuarterPickerSheet extends StatelessWidget {
  const QuarterPickerSheet({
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
    final maxH = MediaQuery.sizeOf(context).height * 0.72;

    return Obx(
      () => RoundedDraggableSheetShell(
        maxHeight: maxH,
        title: title,
        body: QuarterPickerContent(
          kind: kind,
          quarters: quarters,
          isExporting: controller.isExporting.value,
          onQuarterSelected: (_) => Get.back<void>(),
        ),
      ),
    );
  }
}

void openQuarterPickerSheet({
  required QuarterExtractKind kind,
  required String title,
  required List<QuarterPeriod> quarters,
}) {
  Get.bottomSheet<void>(
    QuarterPickerSheet(
      kind: kind,
      title: title,
      quarters: quarters,
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}
