import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/debt_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail_section_empty.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail_summary_card.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_line_list_tile_card.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_payment_list_tile_card.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/register_debt_payment_sheet.dart';

/// Detalle de una deuda: resumen, líneas, historial de abonos y registro de abono.
class DebtDetailPage extends GetView<DebtDetailController> {
  const DebtDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Obx(() {
      final loading = controller.loading.value;
      final d = controller.debt.value;
      final showAbonoFab = !loading &&
          d != null &&
          d.status == DebtStatus.open &&
          d.remainingAmountCop > 0;

      return Scaffold(
        appBar: AppBar(
          title: const Text('Detalle de deuda'),
          elevation: 0,
        ),
        floatingActionButton: showAbonoFab
            ? FloatingActionButton.extended(
                onPressed: () =>
                    openRegisterDebtPaymentSheet(context, controller),
                icon: const Icon(Icons.payments),
                label: const Text('Registrar abono'),
                backgroundColor: Colors.amber.shade700,
                foregroundColor: Colors.white,
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        body: _buildBody(
          context,
          theme,
          cs,
          showAbonoFab: showAbonoFab,
        ),
      );
    });
  }

  Widget _buildBody(
    BuildContext context,
    ThemeData theme,
    ColorScheme cs, {
    required bool showAbonoFab,
  }) {
    if (controller.loading.value) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: cs.primary),
            const SizedBox(height: 16),
            Text(
              'Cargando…',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }
    final d = controller.debt.value;
    if (d == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 48, color: cs.onSurfaceVariant),
              const SizedBox(height: 16),
              Text(
                'Deuda no encontrada.',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
      );
    }

    final totalAbonos = controller.payments.fold<int>(
      0,
      (a, p) => a + p.amountCop,
    );

    final bottomPad = showAbonoFab ? 88.0 : 28.0;

    return RefreshIndicator(
      onRefresh: () => controller.refreshDetails(showLoadingOverlay: false),
      color: cs.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DebtDetailSummaryCard(debt: d),
            const SizedBox(height: 22),
            const HistoryDetailSectionTitle('Productos fiados'),
            const SizedBox(height: 4),
            if (controller.lines.isEmpty)
              const DebtDetailSectionEmpty(
                message: 'No hay líneas de producto en esta deuda.',
                icon: Icons.inventory_2_outlined,
              )
            else
              ...controller.lines.map(
                (l) => DebtLineListTileCard(line: l),
              ),
            if (controller.lines.isNotEmpty) ...[
              const SizedBox(height: 6),
              _LinesFooter(
                lineCount: controller.lines.length,
                totalCop: d.totalAmountCop,
              ),
            ],
            const SizedBox(height: 22),
            const HistoryDetailSectionTitle('Historial de abonos'),
            const SizedBox(height: 4),
            if (controller.payments.isEmpty)
              const DebtDetailSectionEmpty(
                message: 'Aún no hay abonos registrados.',
                icon: Icons.payments_outlined,
              )
            else ...[
              ...controller.payments.map(
                (p) => DebtPaymentListTileCard(payment: p),
              ),
              const SizedBox(height: 8),
              _PaymentsFooter(
                paymentCount: controller.payments.length,
                totalAbonadoCop: totalAbonos,
                pendienteCop: d.remainingAmountCop,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Resumen numérico bajo la lista de líneas.
class _LinesFooter extends StatelessWidget {
  const _LinesFooter({
    required this.lineCount,
    required this.totalCop,
  });

  final int lineCount;
  final int totalCop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$lineCount ${lineCount == 1 ? 'línea' : 'líneas'}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          'Total líneas: ${totalCop.toCOP}',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

/// Totales del bloque de abonos (alineado al roadmap §2.6).
class _PaymentsFooter extends StatelessWidget {
  const _PaymentsFooter({
    required this.paymentCount,
    required this.totalAbonadoCop,
    required this.pendienteCop,
  });

  final int paymentCount;
  final int totalAbonadoCop;
  final int pendienteCop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Resumen de abonos',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$paymentCount ${paymentCount == 1 ? 'abono' : 'abonos'}',
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  totalAbonadoCop.toCOP,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.green.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Saldo pendiente',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  pendienteCop.toCOP,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: pendienteCop > 0 ? cs.error : cs.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
