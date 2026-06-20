import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Fila etiqueta / valor en el resumen del paso 3 del wizard.
class CloseShiftWizardSummaryRow extends StatelessWidget {
  const CloseShiftWizardSummaryRow(
    this.label,
    this.value, {
    super.key,
    this.valueColor,
    this.emphasize = false,
    this.compact = false,
    this.largeValue = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasize;
  final bool compact;
  final bool largeValue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 6 : 0),
      child: Row(
        children: [
          Text(
            label,
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: emphasize
                ? AppDesignTextStyles.extraBoldManrope22(
                    valueColor ?? AppDesignColors.onSurface,
                  )
                : largeValue
                ? AppDesignTextStyles.semiboldInter16(
                    valueColor ?? AppDesignColors.onSurface,
                  )
                : AppDesignTextStyles.semiboldInter14(
                    valueColor ?? AppDesignColors.onSurface,
                  ),
          ),
        ],
      ),
    );
  }
}
