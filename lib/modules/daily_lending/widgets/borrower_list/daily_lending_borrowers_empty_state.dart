import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_surface_card.dart';

/// Estado vacío del listado de deudores (Stitch 01).
class DailyLendingBorrowersEmptyState extends StatelessWidget {
  const DailyLendingBorrowersEmptyState({
    super.key,
    required this.isSearchEmpty,
    this.onAddBorrower,
    this.compact = false,
  });

  /// `true` si hay deudores pero la búsqueda no coincide.
  final bool isSearchEmpty;
  final VoidCallback? onAddBorrower;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final icon = isSearchEmpty
        ? Icons.search_off_outlined
        : Icons.groups_outlined;
    final title = isSearchEmpty
        ? 'Sin resultados'
        : 'Aún no tienes deudores';
    final message = isSearchEmpty
        ? 'Prueba con otro nombre, teléfono o dirección.'
        : 'Registra a quien te debe para hacer préstamos, '
            'llevar abonos y ver el total por cobrar.';

    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 16 : 32,
        vertical: compact ? 24 : 40,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppDesignColors.primaryExtraLight,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 36, color: AppDesignColors.primary),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: AppDesignTextStyles.semiboldInter18(
              AppDesignColors.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (!isSearchEmpty && onAddBorrower != null) ...[
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Nuevo deudor',
              icon: Icons.person_add_alt_1,
              height: 48,
              width: compact ? double.infinity : 220,
              onPressed: onAddBorrower,
            ),
          ],
        ],
      ),
    );

    if (compact) {
      return Center(child: content);
    }

    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: DailyLendingSurfaceCard(
        padding: EdgeInsets.zero,
        child: Center(child: content),
      ),
    );
  }
}
