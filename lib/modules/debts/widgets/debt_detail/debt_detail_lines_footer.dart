import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Resumen numérico bajo la lista de líneas.
class DebtDetailLinesFooter extends StatelessWidget {
  const DebtDetailLinesFooter({
    super.key,
    required this.lineCount,
    required this.totalCop,
  });

  final int lineCount;
  final int totalCop;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$lineCount ${lineCount == 1 ? 'línea' : 'líneas'}',
          style: AppDesignTextStyles.regularInter12(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        Text(
          'Total líneas: ${totalCop.toCOP}',
          style: AppDesignTextStyles.semiboldInter14(AppDesignColors.primary),
        ),
      ],
    );
  }
}
