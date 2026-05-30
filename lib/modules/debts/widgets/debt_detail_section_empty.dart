import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Estado vacío para secciones del detalle de deuda (líneas o abonos).
class DebtDetailSectionEmpty extends StatelessWidget {
  const DebtDetailSectionEmpty({
    super.key,
    required this.message,
    required this.icon,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: AppDesignColors.divider.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
        child: Row(
          children: [
            Icon(icon, size: 32, color: AppDesignColors.onSurfaceVariant),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                message,
                style: AppDesignTextStyles.regularInter14(
                  AppDesignColors.onSurfaceVariant,
                ).copyWith(height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
