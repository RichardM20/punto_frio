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
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name.isEmpty ? 'Sin nombre' : name,
            style: AppDesignTextStyles.boldInter14(AppDesignColors.primary),
          ),
          if (phone.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Teléfono: $phone',
              style: AppDesignTextStyles.regularInter14(),
            ),
          ],
          const Divider(height: 24),
          Text(
            'Saldo inicial a deber',
            style: AppDesignTextStyles.boldInter14(),
          ),
          const SizedBox(height: 6),
          Text(
            initialBalanceCop <= 0
                ? 'Sin saldo inicial (solo ficha de proveedor).'
                : initialBalanceCop.toCOP,
            style: AppDesignTextStyles.semiboldInter16(),
          ),
          if (initialBalanceCop > 0) ...[
            const SizedBox(height: 12),
            Text(
              'Nota del saldo inicial',
              style: AppDesignTextStyles.boldInter14(),
            ),
            const SizedBox(height: 6),
            Text(
              initialNote,
              style: AppDesignTextStyles.regularInter14(),
            ),
          ],
        ],
      ),
    );
  }
}
