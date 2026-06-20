import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Cabecera azul del Reporte Z en mobile.
class ReportZPreviewMobileHeader extends StatelessWidget {
  const ReportZPreviewMobileHeader({
    super.key,
    required this.subtitle,
    required this.onBack,
  });

  final String subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppDesignColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: onBack,
                icon: Icon(Icons.arrow_back, color: AppDesignColors.onPrimary),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reporte Z — Cierre de caja',
                      style: AppDesignTextStyles.semiboldInter18(
                        AppDesignColors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppDesignTextStyles.regularInter14(
                        AppDesignColors.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
