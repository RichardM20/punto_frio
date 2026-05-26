import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Resumen de cabecera en [DebtDetailPage]: fechas, montos y estado.
class DebtDetailSummaryCard extends StatelessWidget {
  const DebtDetailSummaryCard({super.key, required this.debt});

  final DebtModel debt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final open = debt.status == DebtStatus.open;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.55)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    debt.debtorName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusChip(open: open),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Creada: ${formatShortDateTime(debt.createdAt)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppDesignColors.onSurfaceVariant,
              ),
            ),
            if (!open && debt.closedAt != null) ...[
              const SizedBox(height: 4),
              Text(
                'Cerrada: ${formatShortDateTime(debt.closedAt!)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppDesignColors.onSurfaceVariant,
                ),
              ),
            ],
            if (debt.saleId != null && debt.saleId!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 18,
                    color: AppDesignColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Venta: ${debt.saleId}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppDesignColors.primary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Divider(
                height: 1,
                color: theme.dividerColor.withValues(alpha: 0.45),
              ),
            ),
            _SummaryAmountRow(
              label: 'Total pactado',
              value: debt.totalAmountCop.toCOP,
              emphasize: false,
            ),
            const SizedBox(height: 8),
            _SummaryAmountRow(
              label: 'Abonado',
              value: debt.paidAmountCop.toCOP,
              emphasize: false,
            ),
            const SizedBox(height: 10),
            _SummaryAmountRow(
              label: 'Pendiente',
              value: debt.remainingAmountCop.toCOP,
              emphasize: true,
              valueColor: open ? AppDesignColors.error : AppDesignColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = open
        ? theme.colorScheme.errorContainer
        : theme.colorScheme.primaryContainer;
    final fg = open
        ? theme.colorScheme.onErrorContainer
        : theme.colorScheme.onPrimaryContainer;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          open ? 'Abierta' : 'Pagada',
          style: theme.textTheme.labelLarge?.copyWith(
            color: fg,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SummaryAmountRow extends StatelessWidget {
  const _SummaryAmountRow({
    required this.label,
    required this.value,
    required this.emphasize,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool emphasize;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultColor = emphasize
        ? (valueColor ?? AppDesignColors.primary)
        : AppDesignColors.onSurface;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppDesignColors.onSurfaceVariant,
            fontWeight: emphasize ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style:
              (emphasize
                      ? theme.textTheme.titleMedium
                      : theme.textTheme.bodyLarge)
                  ?.copyWith(
                    fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
                    color: defaultColor,
                  ),
        ),
      ],
    );
  }
}
