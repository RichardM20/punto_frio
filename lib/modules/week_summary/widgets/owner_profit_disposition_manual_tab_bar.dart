import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/owner_profit_disposition_manual_tab_button.dart';

/// Barra de pestañas manual del historial de disposiciones del dueño (sin [TabBar]).
class OwnerProfitDispositionManualTabBar extends StatelessWidget {
  const OwnerProfitDispositionManualTabBar({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  static const double height = 52;

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height - 1,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: OwnerProfitDispositionManualTabButton(
              label: 'Retiros',
              semanticHint: 'Mostrar historial de retiros',
              selected: selectedIndex == 0,
              onTap: () => onChanged(0),
            ),
          ),
          Center(
            child: Container(
              width: 1,
              height: 26,
              color: AppDesignColors.onPrimary.withValues(alpha: 0.28),
            ),
          ),
          Expanded(
            child: OwnerProfitDispositionManualTabButton(
              label: 'Reinversiones',
              semanticHint: 'Mostrar historial de reinversiones',
              selected: selectedIndex == 1,
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}
