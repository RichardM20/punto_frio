import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Fila de deuda en el listado principal (Deudores).
class DebtListItemCard extends StatelessWidget {
  const DebtListItemCard({super.key, required this.debt, required this.onTap});

  final DebtModel debt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final open = debt.status == DebtStatus.open;
    return GestureDetector(
      onTap: onTap,
      child: Card(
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
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppDesignColors.borderSubtle,
                    child: Text(debt.debtorName.substring(0, 2).toUpperCase()),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        debt.debtorName,
                        style: AppDesignTextStyles.regularInter16(
                          AppDesignColors.onSurface,
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: open
                              ? AppDesignColors.primaryLight
                              : AppDesignColors.successSurface,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          child: Text(
                            (open ? 'Abierta' : 'Pagada').toUpperCase(),
                            style: AppDesignTextStyles.semiboldInter11(
                              open
                                  ? AppDesignColors.primary
                                  : AppDesignColors.success,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    debt.remainingAmountCop.toCOP,
                    style: AppDesignTextStyles.regularInter16(
                      AppDesignColors.primary,
                    ),
                  ),
                  Text(
                    formatShortDateWithDayNameEs(debt.createdAt),
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
