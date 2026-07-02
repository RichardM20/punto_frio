import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Fila del listado principal: **un deudor** (agrupa sus fiados según filtro).
class DebtorDebtGroupCard extends StatelessWidget {
  const DebtorDebtGroupCard({
    super.key,
    required this.group,
    required this.onTap,
    this.onEdit,
  });

  final DebtorDebtGroup group;
  final VoidCallback onTap;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final open = group.openDebt != null;
    final initials = group.debtorName.trim().isEmpty
        ? '?'
        : (group.debtorName.length >= 2
              ? group.debtorName.substring(0, 2).toUpperCase()
              : group.debtorName.toUpperCase());
    return Card(
      color: AppDesignColors.surface,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppDesignColors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: onTap,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppDesignColors.borderSubtle,
                      child: Text(initials),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.debtorName,
                            style: AppDesignTextStyles.regularInter16(
                              AppDesignColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: open
                                  ? AppDesignColors.primaryLight
                                  : AppDesignColors.successSurface,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              child: Text(
                                (open ? 'Con saldo' : 'Sin saldo activo')
                                    .toUpperCase(),
                                style: AppDesignTextStyles.semiboldInter11(
                                  open
                                      ? AppDesignColors.primary
                                      : AppDesignColors.success,
                                ),
                              ),
                            ),
                          ),
                          if (group.closedDebtCount > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              '${group.closedDebtCount} cuenta${group.closedDebtCount == 1 ? '' : 's'} por cobrar cerrada${group.closedDebtCount == 1 ? '' : 's'}',
                              style: AppDesignTextStyles.regularInter11(
                                AppDesignColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onEdit != null)
                  PopupMenuButton<String>(
                    color: AppDesignColors.surface,
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.more_vert),
                    tooltip: 'Opciones',
                    onSelected: (value) {
                      if (value == 'edit') onEdit!();
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Text('Editar deudor'),
                      ),
                    ],
                  ),
                Text(
                  group.trailingAmountCop.toCOP,
                  style: AppDesignTextStyles.semiboldInter16(
                    AppDesignColors.primary,
                  ),
                ),
                if (group.openDebtCount > 1 && group.totalOpenRemainingCop > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '${group.openDebtCount} cuentas por cobrar con saldo',
                      style: AppDesignTextStyles.regularInter11(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                Text(
                  formatShortDateWithDayNameEs(group.trailingDate),
                  style: AppDesignTextStyles.regularInter12(
                    AppDesignColors.onSurfaceMuted,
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
