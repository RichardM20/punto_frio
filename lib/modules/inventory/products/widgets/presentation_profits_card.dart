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
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              height: 1.35,
            ),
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
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.grey.shade600, height: 1.35),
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
        side: BorderSide(color: Colors.grey.shade200),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text(
              presentation.name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppDesignTokens.primary,
              ),
            ),
            Text(
              'Costo presentación: ${cost > 0 ? cost.toCOPCost : '—'}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            if (channels.isEmpty)
              Text(
                'Sin precios de venta definidos en esta presentación.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              )
            else ...[
              const _ProfitTableHeader(),
              for (var i = 0; i < channels.length; i++) ...[
                if (i > 0) Divider(color: Colors.grey.shade200, height: 1),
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          const Expanded(
            flex: 2,
            child: Text(
              'Canal',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: AppDesignTokens.primary,
              ),
            ),
          ),
          const Expanded(
            flex: 2,
            child: Text(
              'Precio de venta',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: AppDesignTokens.primary,
              ),
            ),
          ),
          const Expanded(
            flex: 2,
            child: Text(
              'Ganancia bruta',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: AppDesignTokens.primary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  'Margen %',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: AppDesignTokens.primary,
                  ),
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
        ? const Color(0xFF2E7D32)
        : const Color(0xFFC62828);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              channel.channelLabel,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              channel.salePriceCop.toCOP,
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              channel.marginCop.toCOP,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: marginColor,
              ),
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
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: marginColor,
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
