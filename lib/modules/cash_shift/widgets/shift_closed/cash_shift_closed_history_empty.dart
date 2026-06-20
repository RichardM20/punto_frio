import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Estado vacío del historial de turnos cerrados (mobile y web).
class CashShiftClosedHistoryEmpty extends StatelessWidget {
  const CashShiftClosedHistoryEmpty({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final iconSize = compact ? 28.0 : 36.0;
    final circleSize = compact ? 52.0 : 64.0;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 16 : 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              color: AppDesignColors.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.history_rounded,
              size: iconSize,
              color: AppDesignColors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: compact ? 10 : 12),
          Text(
            'Sin historial de cierres',
            style: AppDesignTextStyles.semiboldInter14(
              AppDesignColors.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Aún no hay turnos cerrados para mostrar.',
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
