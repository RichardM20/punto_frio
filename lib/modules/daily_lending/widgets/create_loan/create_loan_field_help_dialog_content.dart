import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Ítem de ayuda contextual en el formulario de nuevo préstamo.
class CreateLoanFieldHelpItem {
  const CreateLoanFieldHelpItem({
    required this.heading,
    required this.body,
  });

  final String heading;
  final String body;
}

/// Cuerpo del diálogo de ayuda para campos del formulario de préstamo.
class CreateLoanFieldHelpDialogContent extends StatelessWidget {
  const CreateLoanFieldHelpDialogContent({
    super.key,
    required this.items,
  });

  final List<CreateLoanFieldHelpItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          Text(
            items[i].heading,
            style: AppDesignTextStyles.semiboldInter14(),
          ),
          const SizedBox(height: 4),
          Text(
            items[i].body,
            style: AppDesignTextStyles.regularInter13(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
