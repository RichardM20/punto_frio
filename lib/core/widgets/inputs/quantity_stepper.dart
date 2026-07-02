import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Ajusta [controller] sumando [delta] (mín. [min]).
void bumpQuantityController(
  TextEditingController controller,
  int delta, {
  int min = 1,
}) {
  final current = int.tryParse(controller.text.trim()) ?? min;
  final next = (current + delta).clamp(min, 999999);
  controller.text = '$next';
}

/// Normaliza el texto de cantidad en [controller] (mín. [min]).
void normalizeQuantityController(TextEditingController controller, {int min = 1}) {
  final parsed = int.tryParse(controller.text.trim());
  if (parsed == null || parsed < min) {
    controller.text = '$min';
  } else {
    controller.text = '$parsed';
  }
}

/// Selector [−] cantidad [+] compacto (carrito, fiados, compras).
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.controller,
    this.unitSuffix = '',
    required this.onDecrease,
    required this.onIncrease,
    required this.onQuantityChanged,
    required this.onEditingComplete,
  });

  final TextEditingController controller;
  final String unitSuffix;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final void Function(String value) onQuantityChanged;
  final VoidCallback onEditingComplete;

  static const double _buttonSize = 28;

  double get _numericFieldWidth {
    if (unitSuffix.isEmpty) return 36;
    if (unitSuffix.length <= 2) return 48;
    return 64;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        _SolidCircleIconButton(
          size: _buttonSize,
          backgroundColor: AppDesignColors.error,
          icon: Icons.remove,
          onPressed: onDecrease,
        ),
        CompactNumericField(
          controller: controller,
          width: _numericFieldWidth,
          height: 32,
          textAlign: TextAlign.center,
          suffixText: unitSuffix.isEmpty ? null : unitSuffix,
          borderless: true,
          onChanged: onQuantityChanged,
          onEditingComplete: onEditingComplete,
        ),
        _SolidCircleIconButton(
          size: _buttonSize,
          backgroundColor: AppDesignColors.success,
          icon: Icons.add,
          onPressed: onIncrease,
        ),
      ],
    );
  }
}

/// Stepper con etiqueta superior al estilo [CustomTextField].
class LabeledQuantityStepper extends StatelessWidget {
  const LabeledQuantityStepper({
    super.key,
    required this.controller,
    this.labelText = 'CANTIDAD',
    this.unitSuffix = '',
    required this.onDecrease,
    required this.onIncrease,
    required this.onQuantityChanged,
    required this.onEditingComplete,
  });

  final TextEditingController controller;
  final String labelText;
  final String unitSuffix;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final void Function(String value) onQuantityChanged;
  final VoidCallback onEditingComplete;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(labelText, style: AppDesignTextStyles.semiboldInter12()),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppDesignColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppDesignColors.outlineVariant),
          ),
          alignment: Alignment.center,
          child: QuantityStepper(
            controller: controller,
            unitSuffix: unitSuffix,
            onDecrease: onDecrease,
            onIncrease: onIncrease,
            onQuantityChanged: onQuantityChanged,
            onEditingComplete: onEditingComplete,
          ),
        ),
      ],
    );
  }
}

class _SolidCircleIconButton extends StatelessWidget {
  const _SolidCircleIconButton({
    required this.size,
    required this.backgroundColor,
    required this.icon,
    required this.onPressed,
  });

  final double size;
  final Color backgroundColor;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            color: AppDesignColors.onPrimary,
            size: size * 0.5,
          ),
        ),
      ),
    );
  }
}
