import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Resumen «Costo por Presentación» y «Margen de Ganancia Prom.» (pie del scroll).
class AddPresentationCostSummaryBar extends StatelessWidget {
  const AddPresentationCostSummaryBar({
    super.key,
    required this.costPerPresentationLabel,
    required this.avgMarginCopLabel,
    this.showTrendUp = false,
  });

  /// Costo de la presentación formateado (p. ej. `toCOPCost`).
  final String costPerPresentationLabel;

  /// Promedio de ganancia bruta COP entre canales activos.
  final String avgMarginCopLabel;

  /// Muestra icono de tendencia positiva si el margen promedio > 0.
  final bool showTrendUp;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignTokens.variationColdSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB8C9E8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Costo por Presentación',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 6,
                  children: [
                    Text(
                      costPerPresentationLabel,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppDesignTokens.primary,
                      ),
                    ),
                    Text(
                      '(Calculado)',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Margen de Ganancia Prom.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade700,
                ),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showTrendUp) ...[
                    Icon(
                      Icons.trending_up,
                      size: 20,
                      color: AppDesignTokens.primary,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    avgMarginCopLabel,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppDesignTokens.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
