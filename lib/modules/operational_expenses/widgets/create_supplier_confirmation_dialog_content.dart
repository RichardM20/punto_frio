import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Resumen en el diálogo de confirmación antes de crear el proveedor.
class CreateSupplierConfirmationDialogContent extends StatelessWidget {
  const CreateSupplierConfirmationDialogContent({
    super.key,
    required this.name,
    required this.phone,
    required this.initialBalanceCop,
    required this.initialNote,
  });

  final String name;
  final String phone;
  final int initialBalanceCop;
  final String initialNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name.isEmpty ? 'Sin nombre' : name,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.primary,
            ),
          ),
          if (phone.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Teléfono: $phone', style: theme.textTheme.bodyMedium),
          ],
          const Divider(height: 24),
          Text(
            'Saldo inicial a deber',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            initialBalanceCop <= 0
                ? 'Sin saldo inicial (solo ficha de proveedor).'
                : initialBalanceCop.toCOP,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (initialBalanceCop > 0) ...[
            const SizedBox(height: 12),
            Text(
              'Nota del saldo inicial',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(initialNote, style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
