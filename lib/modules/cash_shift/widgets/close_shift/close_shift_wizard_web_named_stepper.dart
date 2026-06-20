import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Stepper con etiquetas para el wizard de cierre en web (pasos 2+).
class CloseShiftWizardWebNamedStepper extends StatelessWidget {
  const CloseShiftWizardWebNamedStepper({
    super.key,
    required this.currentStep,
    required this.hasBankReconciliation,
  });

  final int currentStep;
  final bool hasBankReconciliation;

  List<String> get _labels => hasBankReconciliation
      ? const ['Ventas', 'Arqueo', 'Banco', 'Resumen']
      : const ['Ventas', 'Arqueo', 'Resumen'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 1; i <= _labels.length; i++) ...[
          if (i > 1) Expanded(child: _connector(isActive: i <= currentStep)),
          _stepNode(
            index: i,
            label: _labels[i - 1],
            isActive: i == currentStep,
            isCompleted: i < currentStep,
          ),
        ],
      ],
    );
  }

  Widget _connector({required bool isActive}) {
    return Container(
      height: 2,
      margin: const EdgeInsets.only(bottom: 18),
      color: isActive ? AppDesignColors.primary : AppDesignColors.divider,
    );
  }

  Widget _stepNode({
    required int index,
    required String label,
    required bool isActive,
    required bool isCompleted,
  }) {
    final circleColor = isCompleted
        ? AppDesignColors.success
        : isActive
        ? AppDesignColors.primary
        : AppDesignColors.surfaceContainerLow;
    final borderColor = isCompleted || isActive
        ? circleColor
        : AppDesignColors.divider;
    final contentColor = isCompleted || isActive
        ? AppDesignColors.onPrimary
        : AppDesignColors.onSurfaceVariant;
    final labelColor = isActive
        ? AppDesignColors.primary
        : isCompleted
        ? AppDesignColors.onSurface
        : AppDesignColors.onSurfaceVariant;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor),
          ),
          alignment: Alignment.center,
          child: isCompleted
              ? Icon(Icons.check, size: 16, color: contentColor)
              : Text(
                  '$index',
                  style: AppDesignTextStyles.semiboldInter12(contentColor),
                ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppDesignTextStyles.semiboldInter11(labelColor),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
