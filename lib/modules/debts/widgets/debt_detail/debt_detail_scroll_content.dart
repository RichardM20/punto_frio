import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/debt_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail/debt_detail_all_lines_sheet.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail/debt_detail_all_payments_sheet.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail/debt_detail_hero_and_stats.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail/debt_detail_payment_history_tile.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail/debt_detail_product_line_tile.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail/debt_detail_section_heading.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail_section_empty.dart';

/// Cantidad máxima de elementos visibles por sección en el detalle principal.
///
/// Cuando hay más elementos se habilita navegación a hojas completas:
/// - Productos: "Ver todo".
/// - Abonos: "Ver más".
const _kDebtDetailPreviewLimit = 3;

/// Cuerpo con pull-to-refresh: hero, estadísticas, productos e historial de abonos.
class DebtDetailScrollContent extends StatelessWidget {
  const DebtDetailScrollContent({
    super.key,
    required this.controller,
    required this.debt,
    required this.showAbonoFab,
  });

  final DebtDetailController controller;
  final DebtModel debt;
  final bool showAbonoFab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final lines = controller.lines;
    final payments = controller.payments;
    final bottomPad = showAbonoFab ? 150.0 : 28.0;

    return RefreshIndicator(
      onRefresh: () => controller.refreshDetails(showLoadingOverlay: false),
      color: cs.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPad),
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DebtDetailHeroCard(debt: debt),
              const SizedBox(height: 18),
              DebtDetailQuickStatsRow(
                debt: debt,
                lineCount: lines.length,
                paymentCount: payments.length,
              ),
              const SizedBox(height: 28),
              DebtDetailSectionHeading(
                icon: Icons.inventory_2_outlined,
                title: 'Productos fiados',
                trailing: lines.length <= _kDebtDetailPreviewLimit
                    ? null
                    : TextButton(
                        onPressed: () => openDebtDetailAllLinesSheet(
                          context: context,
                          lines: lines,
                          debtCreatedAt: debt.createdAt,
                        ),
                        child: Text(
                          'Ver todo',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ),
              if (lines.isEmpty)
                const DebtDetailSectionEmpty(
                  message: 'No hay líneas de producto en esta deuda.',
                  icon: Icons.inventory_2_outlined,
                )
              else
                ...lines
                    .take(_kDebtDetailPreviewLimit)
                    .map(
                      (l) => DebtDetailProductLineTile(
                        line: l,
                        subtitle: debtDetailLineSubtitle(l, debt.createdAt),
                      ),
                    ),
              const SizedBox(height: 28),
              DebtDetailSectionHeading(
                icon: Icons.history,
                title: 'Historial de abonos',
                trailing: payments.length <= _kDebtDetailPreviewLimit
                    ? null
                    : TextButton(
                        onPressed: () => openDebtDetailAllPaymentsSheet(
                          context: context,
                          payments: payments,
                        ),
                        child: Text(
                          'Ver más',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ),
              _PaymentsGroupedPanel(
                payments: payments.take(_kDebtDetailPreviewLimit).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentsGroupedPanel extends StatelessWidget {
  const _PaymentsGroupedPanel({required this.payments});

  final List<DebtPaymentModel> payments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (payments.isEmpty) {
      return const DebtDetailSectionEmpty(
        message: 'Aún no hay abonos registrados.',
        icon: Icons.payments_outlined,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            for (var i = 0; i < payments.length; i++)
              DebtDetailPaymentHistoryTile(
                payment: payments[i],
                showBottomDivider: i < payments.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}
