import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Tarjeta de una presentación de venta (lectura; edición vía lápiz → bottom sheet).
class SalesPresentationCard extends StatelessWidget {
  const SalesPresentationCard({
    super.key,
    required this.nombre,
    required this.conversion,
    required this.costoPresentacionCop,
    required this.precioFrioCop,
    required this.precioClimaCop,
    this.precioUnicoCop = 0,
    required this.showPrecioFrio,
    required this.showPrecioClima,
    this.showPrecioUnico = false,
    this.conversionSuffix = 'Unds',
    this.barcode,
    required this.onDelete,
    this.onEdit,
  });

  /// Nombre de la presentación (p. ej. Sixpack).
  final String nombre;

  /// Factor de conversión a unidad base de inventario.
  final int conversion;

  /// Costo COP de esta presentación (`costo_base × conversion`).
  final int costoPresentacionCop;

  /// Precio venta fría COP; visible si [showPrecioFrio].
  final int precioFrioCop;

  /// Precio venta clima COP; visible si [showPrecioClima].
  final int precioClimaCop;

  /// Precio venta único COP; visible si [showPrecioUnico].
  final int precioUnicoCop;

  /// Muestra columna precio fría ([ProductConfigureController.showPrecioFrio]).
  final bool showPrecioFrio;

  /// Muestra columna precio clima.
  final bool showPrecioClima;

  /// Muestra precio único (modo sin variación térmica).
  final bool showPrecioUnico;

  /// Sufijo de conversión (und, g, ml).
  final String conversionSuffix;

  /// Código de barras de la presentación (solo lectura en tarjeta).
  final String? barcode;

  /// Elimina la presentación de la lista.
  final VoidCallback onDelete;

  /// Abre [openAddPresentationSheet] en modo edición; `null` oculta el lápiz.
  final VoidCallback? onEdit;

  static const Color _coldPriceBg = AppDesignColors.variationColdSurface;
  static const Color _coldPriceBorder = AppDesignColors.variationColdBorder;
  static const Color _ambientPriceBorder = AppDesignColors.variationAmbientBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ColoredBox(
              color: AppDesignColors.primary,
              child: SizedBox(width: 4),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  spacing: 8,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: ReadOnlyFieldLabel('PRESENTACIÓN'),
                        ),
                        if (onEdit != null)
                          IconButton(
                            onPressed: onEdit,
                            icon: Icon(
                              Icons.edit_outlined,
                              color: AppDesignColors.primary,
                              size: 22,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Editar presentación',
                          ),
                        IconButton(
                          onPressed: onDelete,
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppDesignColors.error,
                            size: 22,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Eliminar',
                        ),
                      ],
                    ),
                    ReadOnlyValueBox(
                      value: nombre,
                      backgroundColor: AppDesignColors.surface,
                      borderColor: AppDesignColors.outlineVariant,
                      textAlign: TextAlign.start,
                    ),
                    if (barcode != null && barcode!.trim().isNotEmpty)
                      Text(
                        'Código: ${barcode!.trim()}',
                        style: AppDesignTextStyles.regularInter12(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    Row(
                      spacing: 12,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LabeledReadOnlyField(
                          label: 'CONVERSIÓN',
                          child: ReadOnlyValueBox(
                            value: '$conversion',
                            suffix: conversionSuffix,
                            backgroundColor:
                                AppDesignColors.surfaceContainerLow,
                            borderColor: AppDesignColors.outlineVariant,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        LabeledReadOnlyField(
                          label: 'COSTO PRESENT.',
                          child: ReadOnlyValueBox(
                            value: costoPresentacionCop > 0
                                ? costoPresentacionCop.toCOPCost
                                : '—',
                            backgroundColor:
                                AppDesignColors.surfaceContainerLow,
                            borderColor: AppDesignColors.outlineVariant,
                            textAlign: TextAlign.start,
                          ),
                        ),
                      ],
                    ),
                    if (showPrecioUnico ||
                        showPrecioFrio ||
                        showPrecioClima) ...[
                      Row(
                        spacing: 12,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (showPrecioUnico) ...[
                            LabeledReadOnlyField(
                              label: 'PRECIO DE VENTA',
                              child: ReadOnlyValueBox(
                                value: precioUnicoCop.toCOP,
                                backgroundColor:
                                    AppDesignColors.surfaceContainerLow,
                                borderColor: AppDesignColors.outlineVariant,
                                textAlign: TextAlign.start,
                              ),
                            ),
                          ],
                          if (showPrecioClima) ...[
                            LabeledReadOnlyField(
                              label: 'PRECIO CLIMA',
                              child: ReadOnlyValueBox(
                                value: precioClimaCop.toCOP,
                                backgroundColor:
                                    AppDesignColors.surfaceContainerLow,
                                borderColor: _ambientPriceBorder,
                                textAlign: TextAlign.start,
                              ),
                            ),
                          ],
                          if (showPrecioFrio) ...[
                            LabeledReadOnlyField(
                              label: 'PRECIO FRÍA',
                              child: ReadOnlyValueBox(
                                value: precioFrioCop.toCOP,
                                backgroundColor: _coldPriceBg,
                                borderColor: _coldPriceBorder,
                                valueColor: AppDesignColors.primary,
                                textAlign: TextAlign.start,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
