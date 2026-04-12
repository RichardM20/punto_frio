import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/history_sales_controller.dart';

/// Bottom sheet con desglose de **pago** y líneas de detalle (título fijo, cuerpo con scroll).
class DetailSaleModal extends StatelessWidget {
  const DetailSaleModal({
    super.key,
    required this.controller,
    required this.sale,
  });

  final HistoryController controller;
  final SaleModel sale;

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.78;
    final theme = Theme.of(context);
    final accent = Colors.green.shade700;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Detalle de venta',
      body: Obx(() {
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
                          'Total cobrado',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          sale.totalFinal.toCOP,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                    if (sale.discountAmount > 0) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Descuento aplicado: -${sale.discountAmount.toCOP}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (sale.hasAnomalousPaymentSplits) ...[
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
                    const HistoryDetailSectionTitle('Productos'),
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
                          amountCopFormatted: d.subtotal.toCOP,
                          amountColor: accent,
                        );
                      }, childCount: controller.details.length),
                    ),
            ),
          ],
        );
      }),
      footer: OutlinedPrimaryButton(
        onPressed: () {
          controller.clearDetails();
          Get.back<void>();
        },
        label: 'Cerrar',
        icon: Icons.close,
      ),
    );
  }
}
