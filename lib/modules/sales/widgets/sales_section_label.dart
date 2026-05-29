import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Etiqueta de sección en mayúsculas (MÉTODOS DE PAGO, DESCUENTO).
class SalesSectionLabel extends StatelessWidget {
  const SalesSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: AppDesignTextStyles.regularInter12(
          AppDesignColors.onSurfaceVariant,
        ).copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
