import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/borrower_contact_actions.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/borrower_initials_avatar.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_surface_card.dart';

/// Tarjeta lateral del deudor en detalle web.
class LoanDetailBorrowerSidebarCard extends StatelessWidget {
  const LoanDetailBorrowerSidebarCard({super.key, required this.borrower});

  final LoanBorrowerModel borrower;

  @override
  Widget build(BuildContext context) {
    return DailyLendingSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BorrowerInitialsAvatar(fullName: borrower.fullName, radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  borrower.fullName,
                  style: AppDesignTextStyles.boldInter16(),
                ),
              ),
            ],
          ),
          if (borrower.address.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: AppDesignColors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(borrower.address)),
              ],
            ),
          ],
          const SizedBox(height: 10),
          BorrowerContactActions(borrower: borrower, mapsLabel: 'Google Maps'),
        ],
      ),
    );
  }
}
