import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Línea del borrador de nuevo fiado (antes de persistir).
class CreateDebtDraftLineCard extends StatelessWidget {
  const CreateDebtDraftLineCard({
    super.key,
    required this.line,
    required this.indexLabel,
    required this.onDelete,
  });

  final CreateDebtLineInput line;
  final String indexLabel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final subtitle = createDebtLineSubtitle(line);
    final qtySuffix = presentationQuantitySuffix(line.presentationDisplayName);

    return Card(
      elevation: 2,
      shadowColor: AppDesignColors.onSurface.withValues(alpha: 0.06),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppDesignColors.primaryExtraLight,
                  foregroundColor: AppDesignColors.primary,
                  child: Text(
                    indexLabel,
                    style: AppDesignTextStyles.boldInter13(
                      AppDesignColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.product.name,
                        style: AppDesignTextStyles.semiboldInter14(
                          AppDesignColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: AppDesignTextStyles.regularInter12(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: AppDesignColors.error),
                  tooltip: 'Quitar línea',
                  onPressed: onDelete,
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${line.quantity} $qtySuffix × ${line.unitPriceCop.toCOP}',
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurfaceVariant,
                  ),
                ),
                Text(
                  line.lineTotalCop.toCOP,
                  style: AppDesignTextStyles.extraBoldInter16(
                    AppDesignColors.primary,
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
