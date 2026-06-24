import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Tarjeta de deudor en listado mobile (Stitch 01).
class BorrowerListItemCard extends StatelessWidget {
  const BorrowerListItemCard({
    super.key,
    required this.borrower,
    required this.pendingCop,
    required this.onTap,
  });

  final LoanBorrowerModel borrower;
  final int pendingCop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppDesignColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppDesignColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      borrower.fullName,
                      style: AppDesignTextStyles.semiboldInter14(),
                    ),
                    if (borrower.phone.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        borrower.phone,
                        style: AppDesignTextStyles.regularInter12(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (borrower.address.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        borrower.address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppDesignTextStyles.regularInter12(
                          AppDesignColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    pendingCop.toCOP,
                    style: AppDesignTextStyles.boldInter14(
                      pendingCop > 0
                          ? AppDesignColors.primary
                          : AppDesignColors.onSurfaceMuted,
                    ),
                  ),
                  if (pendingCop == 0)
                    Text(
                      'Al día',
                      style: AppDesignTextStyles.regularInter11(
                        AppDesignColors.onSurfaceVariant,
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
