import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/controllers/week_summary_controller.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_body.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_section_title.dart';

/// Resumen operativo «Semana a semana».
class WeekSummaryPage extends GetView<WeekSummaryController> {
  const WeekSummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Semana a semana'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: Get.back,
        ),
      ),
      body: ResponsivePageWidth(
        child: Obx(() {
          if (controller.loading.value && controller.snapshot.value == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: controller.loadSnapshot,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    PeriodSelector(
                      onPeriodChanged: controller.onPeriodChanged,
                      onPeriodGranularityChanged:
                          controller.onPeriodGranularityChanged,
                    ),
                    MergeSemantics(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          ExcludeSemantics(
                            child: Icon(
                              Icons.info_outline,
                              size: 18,
                              color: theme.colorScheme.outline,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Los porcentajes del encabezado de cada tarjeta son sobre las ventas del periodo, salvo las tarjetas marcadas como snapshot actual.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const WeekSummarySectionTitle(title: 'Resumen'),
                    if (controller.loading.value &&
                        controller.snapshot.value != null)
                      Semantics(
                        label: 'Actualizando datos del resumen',
                        child: const LinearProgressIndicator(minHeight: 2),
                      ),
                    WeekSummaryBody(
                      snapshot: controller.snapshot.value,
                      monthActionsEnabled:
                          controller.periodGranularity.value ==
                              PeriodFilter.month &&
                          (controller.snapshot.value?.gananciaDuenoSugeridaCop ??
                                  0) >
                              0,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
