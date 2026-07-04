import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Botón de pestaña manual sobre fondo de [AppBar] (historial de disposiciones).
class OwnerProfitDispositionManualTabButton extends StatelessWidget {
  const OwnerProfitDispositionManualTabButton({
    super.key,
    required this.label,
    required this.semanticHint,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticHint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      hint: semanticHint,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: AppDesignColors.onPrimary.withValues(alpha: 0.24),
          highlightColor: AppDesignColors.onPrimary.withValues(alpha: 0.10),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected
                      ? AppDesignColors.onPrimary
                      : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppDesignTextStyles.semiboldInter14(
                    selected
                        ? AppDesignColors.onPrimary
                        : AppDesignColors.onPrimary.withValues(alpha: 0.75),
                  ).copyWith(letterSpacing: 0.2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
