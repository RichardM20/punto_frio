import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Cabecera azul del Reporte Z en web.
class ReportZPreviewWebHeader extends StatelessWidget {
  const ReportZPreviewWebHeader({
    super.key,
    required this.businessLabel,
    required this.dateLabel,
    required this.onClose,
  });

  final String businessLabel;
  final String dateLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppDesignColors.primary,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                spacing: 4,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Reporte Z — Cierre de caja',
                    style: AppDesignTextStyles.semiboldInter20(
                      AppDesignColors.onPrimary,
                    ),
                  ),
                  Text(
                    '$businessLabel · $dateLabel',
                    style: AppDesignTextStyles.regularInter14(
                      AppDesignColors.onPrimary.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.description_outlined,
              color: AppDesignColors.onPrimary.withValues(alpha: 0.9),
              size: 28,
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: onClose,
              icon: Icon(Icons.close, color: AppDesignColors.onPrimary),
              tooltip: 'Cerrar',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}
