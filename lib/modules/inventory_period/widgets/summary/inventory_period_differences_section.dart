import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_line_model.dart';

/// Tabla de diferencias del arqueo: lo que la app tenía vs el conteo físico.
///
/// `diferencia = físico − enApp`: negativa = faltante, positiva = sobrante.
class InventoryPeriodDifferencesSection extends StatelessWidget {
  const InventoryPeriodDifferencesSection({
    super.key,
    required this.lines,
    this.compact = true,
  });

  final List<InventoryPeriodLineModel> lines;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final withDifference =
        lines.where((l) => l.closingUnits != l.openingUnits).toList()
          ..sort((a, b) {
            final da = (a.closingUnits - a.openingUnits).abs();
            final db = (b.closingUnits - b.openingUnits).abs();
            return db.compareTo(da);
          });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Diferencias por producto',
          style: AppDesignTextStyles.semiboldInter16(AppDesignColors.onSurface),
        ),
        const SizedBox(height: 8),
        if (withDifference.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppDesignColors.successSurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 20,
                  color: AppDesignColors.success,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Sin diferencias: el conteo físico coincide con lo que la '
                    'app tenía registrado.',
                    style: AppDesignTextStyles.regularInter13(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppDesignColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppDesignColors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _DifferencesHeader(),
                Divider(height: 1, color: AppDesignColors.dividerAlpha35),
                ...List.generate(withDifference.length, (index) {
                  final line = withDifference[index];
                  return Column(
                    children: [
                      _DifferenceRow(line: line, zebra: index.isOdd),
                      if (index != withDifference.length - 1)
                        Divider(
                          height: 1,
                          color: AppDesignColors.dividerAlpha35,
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),
      ],
    );
  }
}

class _DifferencesHeader extends StatelessWidget {
  const _DifferencesHeader();

  @override
  Widget build(BuildContext context) {
    final style = AppDesignTextStyles.semiboldInter11(
      AppDesignColors.onSurfaceMuted,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(flex: 5, child: Text('PRODUCTO', style: style)),
          Expanded(
            flex: 3,
            child: Text('EN APP', textAlign: TextAlign.center, style: style),
          ),
          Expanded(
            flex: 3,
            child: Text('FÍSICO', textAlign: TextAlign.center, style: style),
          ),
          Expanded(
            flex: 4,
            child: Text(
              'DIFERENCIA',
              textAlign: TextAlign.right,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

class _DifferenceRow extends StatelessWidget {
  const _DifferenceRow({required this.line, this.zebra = false});

  final InventoryPeriodLineModel line;
  final bool zebra;

  @override
  Widget build(BuildContext context) {
    final diff = line.closingUnits - line.openingUnits;
    final isShort = diff < 0;
    final diffColor = isShort
        ? AppDesignColors.error
        : AppDesignColors.warning;
    final diffLabel = isShort
        ? 'Faltan ${diff.abs()} u.'
        : 'Sobran $diff u.';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: zebra
          ? AppDesignColors.surfaceContainerLow
          : AppDesignColors.surface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              line.productName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurface,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              '${line.openingUnits} u.',
              textAlign: TextAlign.center,
              style: AppDesignTextStyles.regularInter13(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              '${line.closingUnits} u.',
              textAlign: TextAlign.center,
              style: AppDesignTextStyles.semiboldInter13(
                AppDesignColors.onSurface,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              diffLabel,
              textAlign: TextAlign.right,
              style: AppDesignTextStyles.semiboldInter13(diffColor),
            ),
          ),
        ],
      ),
    );
  }
}
