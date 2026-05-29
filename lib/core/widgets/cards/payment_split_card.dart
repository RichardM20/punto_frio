import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart' show AppDesignColors;
import 'package:punto_frio_donde_angel/core/extensions/currency_extension.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Lista de tramos **solo lectura** (detalle de historial de venta/compra).
///
/// Mismo aspecto en tarjeta que [PaymentSplitCard] pero sin acción de quitar.
class DetailPaymentSplitsList extends StatelessWidget {
  const DetailPaymentSplitsList({
    super.key,
    required this.splits,
    this.amountColor,
  });

  final List<PaymentSplit> splits;
  final Color? amountColor;

  @override
  Widget build(BuildContext context) {
    if (splits.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'Sin datos de pago en el documento.',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
      );
    }
    final accent = amountColor ?? Colors.grey.shade900;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          child: Text(
            'Método(s) de pago',
            textAlign: TextAlign.start,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade800,
            ),
          ),
        ),
        ...splits.map((s) => CardPaymentSplit(split: s, accent: accent)),
      ],
    );
  }
}

/// Fila de un tramo de pago/cobro en tarjeta (método, cuenta, monto, quitar).
///
/// Usado en resúmenes de venta y compra donde se listan [PaymentSplit] editables.
class PaymentSplitCard extends StatelessWidget {
  const PaymentSplitCard({
    super.key,
    required this.salePaymentSplits,
    required this.onRemove,
    this.amountColor,
  });

  final List<PaymentSplit> salePaymentSplits;
  final Function(int index) onRemove;

  /// Color del monto; si es null se usa un gris oscuro neutro.
  final Color? amountColor;

  @override
  Widget build(BuildContext context) {
    final accent = amountColor ?? Colors.grey.shade900;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        SizedBox(
          width: double.infinity,
          child: Text(
            'Método s de pago',
            textAlign: TextAlign.start,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade800,
            ),
          ),
        ),
        ...List.generate(salePaymentSplits.length, (i) {
          return CardPaymentSplit(
            split: salePaymentSplits[i],
            accent: accent,
            onRemove: () => onRemove(i),
          );
        }),
      ],
    );
  }
}

class CardPaymentSplit extends StatelessWidget {
  const CardPaymentSplit({
    super.key,
    required this.split,
    required this.accent,
    this.onRemove,
  });

  final PaymentSplit split;
  final Color accent;

  /// Si es null, la tarjeta es solo lectura (p. ej. historial).
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final hasRemove = onRemove != null;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: AppDesignColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 10, hasRemove ? 4 : 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.payments_outlined,
                  size: 22,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    split.paymentMethodLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    split.financialAccountName,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    split.amountCop.toCOP,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                ],
              ),
            ),
            if (hasRemove)
              IconButton(
                tooltip: 'Quitar',
                onPressed: onRemove,
                icon: Icon(Icons.close_rounded, color: Colors.grey.shade600),
              ),
          ],
        ),
      ),
    );
  }
}
