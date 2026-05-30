import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Sección de métodos de pago del detalle de compra.
class PurchaseDetailPaymentSplitsSection extends StatelessWidget {
  const PurchaseDetailPaymentSplitsSection({
    super.key,
    required this.splits,
  });

  final List<PaymentSplit> splits;

  static TextStyle _sectionLabelStyle() {
    return AppDesignTextStyles.semiboldInter12(
      AppDesignColors.onSurfaceMuted,
    ).copyWith(letterSpacing: 0.8);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('MÉTODO(S) DE PAGO', style: _sectionLabelStyle()),
        const SizedBox(height: 12),
        if (splits.isEmpty)
          Text(
            'Sin datos de pago en el documento.',
            style: AppDesignTextStyles.regularInter13(
              AppDesignColors.onSurfaceVariant,
            ),
          )
        else
          ...splits.map((s) => _PaymentSplitRow(split: s)),
      ],
    );
  }
}

class _PaymentSplitRow extends StatelessWidget {
  const _PaymentSplitRow({required this.split});

  final PaymentSplit split;

  @override
  Widget build(BuildContext context) {
    final accent = AppDesignColors.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppDesignColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppDesignColors.borderSubtle),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 1),
              blurRadius: 4,
              color: AppDesignColors.onSurface.withValues(alpha: 0.04),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppDesignColors.primaryExtraLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(
                    Icons.payments_outlined,
                    size: 24,
                    color: accent,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      split.paymentMethodLabel,
                      style: AppDesignTextStyles.semiboldInter12(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      split.financialAccountName,
                      style: AppDesignTextStyles.semiboldInter14(),
                    ),
                  ],
                ),
              ),
              Text(
                split.amountCop.toCOP,
                style: AppDesignTextStyles.extraBoldInter14(accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
