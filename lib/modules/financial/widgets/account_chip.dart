import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class AccountChip extends StatelessWidget {
  const AccountChip({
    super.key,
    required this.account,
    this.nameMaxWidth = 160,
    this.onEdit,
    this.onDelete,
  });

  final FinancialAccountModel account;
  final double nameMaxWidth;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: account.isCajaMayor ? 132 : 120,
      constraints: const BoxConstraints(maxWidth: 190),
      child: Card(
        color: AppDesignColors.surface,
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  spacing: 4,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          account.accountType == AccountType.cash
                              ? Icons.payments_outlined
                              : Icons.account_balance,
                          size: 18,
                          color: AppDesignColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            account.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppDesignTextStyles.boldInter14(),
                          ),
                        ),
                      ],
                    ),
                    if (account.isCajaMayor)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppDesignColors.primaryExtraLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Caja mayor',
                          style: AppDesignTextStyles.semiboldInter11(
                            AppDesignColors.primaryDark,
                          ),
                        ),
                      ),
                    Text(
                      account.currentBalance.toCOP,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppDesignTextStyles.boldInter14(
                        AppDesignColors.onSuccess,
                      ).copyWith(height: 1.1),
                    ),
                    Text(
                      account.accountType.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppDesignTextStyles.regularInter11(
                        AppDesignColors.onSurfaceVariant,
                      ).copyWith(height: 1.1),
                    ),
                  ],
                ),
              ),
              if (onEdit != null || onDelete != null)
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 4,
                  children: [
                    if (onEdit != null)
                      IconButton(
                        icon: Icon(
                          Icons.edit_outlined,
                          size: 20,
                          color: AppDesignColors.primary,
                        ),
                        tooltip: 'Editar cuenta',
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        style: IconButton.styleFrom(
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          minimumSize: Size.zero,
                          padding: const EdgeInsets.all(4),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        onPressed: onEdit,
                      ),
                    if (onDelete != null)
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          size: 22,
                          color: AppDesignColors.error,
                        ),
                        tooltip: 'Eliminar cuenta',
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        style: IconButton.styleFrom(
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          minimumSize: Size.zero,
                          padding: const EdgeInsets.all(4),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        onPressed: onDelete,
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
