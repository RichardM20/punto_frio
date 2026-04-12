import 'package:flutter/material.dart';

/// Título de sección dentro del cuerpo scrolleable (p. ej. «Pago», «Productos»).
class HistoryDetailSectionTitle extends StatelessWidget {
  const HistoryDetailSectionTitle(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 10),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: Colors.grey.shade800,
          letterSpacing: 0.15,
        ),
      ),
    );
  }
}

/// Tarjeta de una línea de detalle (venta o compra en historial).
///
/// [metaLine] puede ser un solo bloque o varios segmentos unidos con ` · `; cada
/// segmento se muestra en un chip (p. ej. [SaleDetailModel.historyDetailMetaLine]).
class DocumentLineDetailCard extends StatelessWidget {
  const DocumentLineDetailCard({
    super.key,
    required this.productName,
    required this.metaLine,
    required this.amountCopFormatted,
    this.amountColor,
  });

  final String productName;
  final String metaLine;
  final String amountCopFormatted;
  final Color? amountColor;

  static List<String> _segmentsFromMetaLine(String metaLine) {
    if (metaLine.trim().isEmpty) return const [];
    return metaLine
        .split(' · ')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = amountColor ?? theme.colorScheme.primary;
    final segments = _segmentsFromMetaLine(metaLine);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                  if (segments.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final s in segments) _DetailMetaChip(label: s),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              amountCopFormatted,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chip compacto solo lectura para un fragmento de [DocumentLineDetailCard.metaLine].
class _DetailMetaChip extends StatelessWidget {
  const _DetailMetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.25,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
