import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/purchase/purchase.dart';

/// Bottom sheet de detalle de compra: cabecera fija, cuerpo con scroll y tarjetas por línea.
class PurchaseDetailSheet extends GetView<PurchaseHistoryController> {
  const PurchaseDetailSheet({
    super.key,
    required this.purchase,
    required this.maxHeight,
  });

  final PurchaseModel purchase;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = Colors.indigo.shade700;

    return RoundedDraggableSheetShell(
      maxHeight: maxHeight,
      title: 'Detalle de compra',
      body: Obx(() {
        if (controller.isDetailLoading.value) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          );
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Total de la compra',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          purchase.totalCost.toCOP,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                    if (purchase.hasAnomalousPaymentSplits) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Este documento tiene más de dos tramos; revisa los datos en Firestore.',
                        style: TextStyle(
                          color: Colors.orange.shade800,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    DetailPaymentSplitsList(
                      splits: controller.paymentSplits,
                      amountColor: accent,
                    ),
                    const SizedBox(height: 4),
                    const HistoryDetailSectionTitle('Productos surtidos'),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: controller.details.isEmpty
                  ? SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'Sin líneas de detalle',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final d = controller.details[index];
                        return DocumentLineDetailCard(
                          productName: d.productName,
                          metaLine: d.historyDetailMetaLine,
                          amountCopFormatted: d.totalCost.toCOP,
                          amountColor: accent,
                        );
                      }, childCount: controller.details.length),
                    ),
            ),
          ],
        );
      }),
      footer: OutlinedPrimaryButton(
        label: 'Cerrar',
        icon: Icons.close,
        onPressed: () {
          controller.clearDetails();
          Get.back<void>();
        },
      ),
    );
  }
}
