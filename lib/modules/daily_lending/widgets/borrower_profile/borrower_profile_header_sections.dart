import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/borrower_contact_actions.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/borrower_initials_avatar.dart';
/// Bloque izquierdo del card de perfil: avatar, nombre, dirección y contacto.
class BorrowerProfileSection extends StatelessWidget {
  const BorrowerProfileSection({
    super.key,
    required this.borrower,
    this.onEdit,
  });

  static const double avatarRadius = 24;

  final LoanBorrowerModel borrower;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final hasAddress = borrower.address.trim().isNotEmpty;
    final hasContactActions =
        borrower.phone.isNotEmpty || borrower.hasGeoLocation || hasAddress;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BorrowerInitialsAvatar(
          fullName: borrower.fullName,
          radius: BorrowerProfileSection.avatarRadius,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      borrower.fullName,
                      style: AppDesignTextStyles.boldInter16(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onEdit != null)
                    IconButton(
                      tooltip: 'Editar deudor',
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: AppDesignColors.onSurfaceVariant,
                      ),
                      onPressed: onEdit,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                    ),
                ],
              ),
              if (hasAddress) ...[
                const SizedBox(height: 10),
                Text(
                  'DIRECCIÓN',
                  style: AppDesignTextStyles.semiboldInter11(
                    AppDesignColors.onSurfaceVariant,
                  ).copyWith(letterSpacing: 0.5),
                ),
                const SizedBox(height: 4),
                Text(
                  borrower.address,
                  style: AppDesignTextStyles.regularInter14(),
                ),
              ],
              if (hasContactActions) ...[
                const SizedBox(height: 12),
                BorrowerContactActions(
                  borrower: borrower,
                  mapsLabel: 'Google Maps',
                  expandOnRow: true,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Bloque de saldo activo del card de perfil del deudor.
class BorrowerProfileBalanceSection extends StatelessWidget {
  const BorrowerProfileBalanceSection({
    super.key,
    required this.activeBalanceCop,
    required this.activeLoanCount,
    required this.alignEnd,
  });

  final int activeBalanceCop;
  final int activeLoanCount;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final pendingLabel = activeLoanCount == 1
        ? '1 préstamo pendiente'
        : '$activeLoanCount préstamos pendientes';

    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'SALDO ACTIVO',
          style: AppDesignTextStyles.semiboldInter11(
            AppDesignColors.onSurfaceVariant,
          ).copyWith(letterSpacing: 0.5),
        ),
        const SizedBox(height: 4),
        Text(
          activeBalanceCop.toCOP,
          style: AppDesignTextStyles.extraBoldManrope28(
            AppDesignColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          pendingLabel,
          style: AppDesignTextStyles.regularInter12(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
