import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Barras de progreso del wizard de cierre (mobile y web paso 1).
class CloseShiftWizardProgressBars extends StatelessWidget {
  const CloseShiftWizardProgressBars({
    super.key,
    required this.currentStep,
    required this.stepCount,
  });

  final int currentStep;
  final int stepCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 1; i <= stepCount; i++) ...[
          if (i > 1) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: i <= currentStep
                    ? AppDesignColors.primary
                    : AppDesignColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Subtítulo del paso actual del wizard.
class CloseShiftWizardStepCaption extends StatelessWidget {
  const CloseShiftWizardStepCaption({super.key, required this.subtitle});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Text(
      subtitle,
      style: AppDesignTextStyles.semiboldInter12(AppDesignColors.primary),
    );
  }
}
