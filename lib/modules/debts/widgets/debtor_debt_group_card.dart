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
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xffF1F5F9)),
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
                      backgroundColor: Colors.grey.shade200,
                      child: Text(initials),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.debtorName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: open
                                  ? AppDesignColors.primaryLight
                                  : Colors.green.shade100,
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
                                style: TextStyle(
                                  color: open
                                      ? AppDesignColors.primary
                                      : AppDesignColors.success,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                          if (group.closedDebtCount > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              '${group.closedDebtCount} fiado${group.closedDebtCount == 1 ? '' : 's'} cerrado${group.closedDebtCount == 1 ? '' : 's'}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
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
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: AppDesignColors.primary,
                  ),
                ),
                if (group.openDebtCount > 1 && group.totalOpenRemainingCop > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '${group.openDebtCount} fiados con saldo',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                Text(
                  formatShortDateWithDayNameEs(group.trailingDate),
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    color: Colors.grey.shade700,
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
