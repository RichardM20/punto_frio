import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_profile/borrower_profile_header_sections.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_surface_card.dart';

/// Cabecera de perfil del deudor (Stitch WEB/MOBILE 03): avatar, nombre,
/// dirección y acciones de contacto + saldo activo.
class BorrowerProfileHeaderCard extends StatelessWidget {
  const BorrowerProfileHeaderCard({
    super.key,
    required this.borrower,
    required this.activeBalanceCop,
    required this.activeLoanCount,
    this.onEdit,
  });

  static const double avatarRadius = BorrowerProfileSection.avatarRadius;
  static const double cardPadding = 12;
  static const double dividerHeight = 88;
  static const double stackBreakpoint = 520;
  static const double balanceSectionMinWidth = 168;

  final LoanBorrowerModel borrower;
  final int activeBalanceCop;
  final int activeLoanCount;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return DailyLendingSurfaceCard(
      padding: const EdgeInsets.all(cardPadding),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stackVertically = constraints.maxWidth < stackBreakpoint;
          final profileSection = BorrowerProfileSection(
            borrower: borrower,
            onEdit: onEdit,
          );
          final balanceSection = BorrowerProfileBalanceSection(
            activeBalanceCop: activeBalanceCop,
            activeLoanCount: activeLoanCount,
            alignEnd: !stackVertically,
          );

          if (stackVertically) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                profileSection,
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1, color: AppDesignColors.divider),
                ),
                balanceSection,
              ],
            );
          }

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: profileSection),
                Container(
                  width: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  color: AppDesignColors.divider,
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: balanceSectionMinWidth,
                  ),
                  child: balanceSection,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
