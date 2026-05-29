import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sale_business_date_row.dart';

/// Tarjeta blanca con subtotal, descuento y fecha de venta.
class SalesSummaryTotalsCard extends StatelessWidget {
  const SalesSummaryTotalsCard({
    super.key,
    required this.subtotalLabel,
    required this.discountLabel,
    required this.saleDate,
    required this.onPickDate,
  });

  final String subtotalLabel;
  final String discountLabel;
  final DateTime saleDate;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppDesignColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _row('Subtotal', subtotalLabel),
          _row('Descuento', discountLabel, valueColor: AppDesignColors.error),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1, color: AppDesignColors.divider),
          ),
          SaleBusinessDateRow(date: saleDate, onTap: onPickDate),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label.toUpperCase(),
            style: AppDesignTextStyles.regularInter12(
              AppDesignColors.onSurfaceVariant,
            ).copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.2),
          ),
          Text(
            value,
            style: AppDesignTextStyles.boldInter14(
              valueColor ?? AppDesignColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
