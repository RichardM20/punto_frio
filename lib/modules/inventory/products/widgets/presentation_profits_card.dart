import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/controllers/product_configure_controller.dart';

const String _kMarginPercentTooltip =
    'Margen bruto % sobre el precio de venta:\n'
    '(precio de venta − costo de la presentación) ÷ precio de venta × 100.';

/// Vista informativa: ganancia bruta (COP y %) por presentación y canal de precio.
class PresentationProfitsCard extends GetView<ProductConfigureController> {
  const PresentationProfitsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.presentations;
      if (items.isEmpty) {
        return _emptyMessage(
          'Agregue presentaciones de venta para ver las ganancias estimadas.',
        );
      }
      if (controller.costPerBaseUnitCop <= 0) {
        return _emptyMessage(
          'Defina el costo del producto en datos básicos para calcular ganancias.',
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          SizedBox(height: 0),
          Text(
            'Margen bruto = precio de venta − costo de la presentación. '
            'Solo referencia; no modifica precios ni stock.',
            style: AppDesignTextStyles.regularInter12().copyWith(height: 1.35),
          ),
          for (final p in items)
            _PresentationProfitCard(
              presentation: p,
              mode: controller.pricingUiMode,
              costPerBaseUnitCop: controller.costPerBaseUnitCop,
            ),
        ],
      );
    });
  }

  /// Mensaje centrado cuando no hay datos para mostrar ganancias.
  Widget _emptyMessage(String text) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: AppDesignColors.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppDesignTextStyles.regularInter12().copyWith(height: 1.35),
      ),
    );
  }
}

/// Card por presentación con tabla canal / precio / ganancia / margen %.
class _PresentationProfitCard extends StatelessWidget {
  const _PresentationProfitCard({
    required this.presentation,
    required this.mode,
    required this.costPerBaseUnitCop,
  });

  final SalePresentationModel presentation;
  final ProductPricingUiMode mode;

  /// Costo por unidad base del producto (datos básicos).
  final num costPerBaseUnitCop;

  @override
  Widget build(BuildContext context) {
    final cost = presentationCostCop(
      costPerBaseUnitCop: costPerBaseUnitCop,
      conversionFactor: presentation.conversionFactor,
    );
    final channels = presentationChannelProfits(
      presentation: presentation,
      mode: mode,
      costPerBaseUnitCop: costPerBaseUnitCop,
    );

    return Card(
      elevation: 0,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppDesignColors.divider),
      ),
      color: AppDesignColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text(
              presentation.name,
              style: AppDesignTextStyles.semiboldInter15(AppDesignColors.primary),
            ),
            Text(
              'Costo presentación: ${cost > 0 ? cost.toCOPCost : '—'}',
              style: AppDesignTextStyles.regularInter12(),
            ),
            if (channels.isEmpty)
              Text(
                'Sin precios de venta definidos en esta presentación.',
                style: AppDesignTextStyles.regularInter12(AppDesignColors.hint),
              )
            else ...[
              const _ProfitTableHeader(),
              for (var i = 0; i < channels.length; i++) ...[
                if (i > 0) Divider(color: AppDesignColors.divider, height: 1),
                _ChannelProfitRow(channel: channels[i]),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Encabezado de columnas de la tabla de ganancias por canal.
class _ProfitTableHeader extends StatelessWidget {
  const _ProfitTableHeader();

  static final TextStyle _columnStyle = AppDesignTextStyles
      .semiboldInter11(AppDesignColors.primary)
      .copyWith(letterSpacing: 0.4);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text('Canal', style: _columnStyle),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Precio de venta',
              textAlign: TextAlign.center,
              style: _columnStyle,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Ganancia bruta',
              textAlign: TextAlign.center,
              style: _columnStyle,
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Margen %',
                  textAlign: TextAlign.center,
                  style: _columnStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Una fila de [PresentationChannelProfit] (canal, precio, ganancia COP, margen %).
class _ChannelProfitRow extends StatelessWidget {
  const _ChannelProfitRow({required this.channel});

  final PresentationChannelProfit channel;

  @override
  Widget build(BuildContext context) {
    final positive = channel.marginCop >= 0;
    final marginColor = positive
        ? AppDesignColors.success
        : AppDesignColors.error;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              channel.channelLabel,
              style: AppDesignTextStyles.semiboldInter13(AppDesignColors.onSurface),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              channel.salePriceCop.toCOP,
              textAlign: TextAlign.end,
              style: AppDesignTextStyles.regularInter13(
                AppDesignColors.onSurfaceStrong,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              channel.marginCop.toCOP,
              textAlign: TextAlign.end,
              style: AppDesignTextStyles.boldInter13(marginColor),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: Tooltip(
                padding: EdgeInsets.all(12),
                margin: EdgeInsets.symmetric(horizontal: 16),
                message: _marginRowTooltip(channel),
                child: Text(
                  channel.marginPercentLabel,
                  style: AppDesignTextStyles.semiboldInter13(marginColor).copyWith(
                    decoration: TextDecoration.underline,
                    decorationStyle: TextDecorationStyle.dotted,
                    decorationColor: marginColor.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Texto del tooltip del icono de ayuda en columna «Margen %».
  String _marginRowTooltip(PresentationChannelProfit channel) {
    final cost = channel.salePriceCop - channel.marginCop;
    return '${channel.channelLabel}\n'
        'Precio: ${channel.salePriceCop.toCOP}\n'
        'Costo present.: ${cost.toCOP}\n'
        'Ganancia: ${channel.marginCop.toCOP}\n'
        '$_kMarginPercentTooltip';
  }
}
