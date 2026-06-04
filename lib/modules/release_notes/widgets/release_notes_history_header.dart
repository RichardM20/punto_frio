import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Cabecera del historial: cantidad de versiones y orden (más reciente arriba).
class ReleaseNotesHistoryHeader extends StatelessWidget {
  const ReleaseNotesHistoryHeader({super.key, required this.versionCount});

  final int versionCount;

  @override
  Widget build(BuildContext context) {
    final label = versionCount == 1
        ? '1 versión documentada'
        : '$versionCount versiones documentadas';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            label,
            style: AppDesignTextStyles.semiboldInter14(
              AppDesignColors.onSurface,
            ),
          ),
          Text(
            'Ordenadas de la más reciente a la anterior.',
            style: AppDesignTextStyles.regularInter12(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
