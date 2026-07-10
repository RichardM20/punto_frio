import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Encabezado introductorio de configuración en escritorio.
class BusinessSettingsWebHeader extends StatelessWidget {
  const BusinessSettingsWebHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preferencias del negocio',
          style: AppDesignTextStyles.boldInter20(AppDesignColors.onSurface),
        ),
        const SizedBox(height: 6),
        Text(
          'Ajusta el nombre visible en Inventario, el recordatorio de caja y tu sesión.',
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
