import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Banner de turno abierto o vencido (mobile y web).
class CashShiftOpenStatusBanner extends StatelessWidget {
  const CashShiftOpenStatusBanner({
    super.key,
    required this.text,
    this.isOverdue = false,
  });

  final String text;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final background = isOverdue
        ? AppDesignColors.warningSurface
        : AppDesignColors.successSurface;
    final foreground = isOverdue
        ? AppDesignColors.onWarning
        : AppDesignColors.onSuccess;
    final icon = isOverdue
        ? Icons.warning_amber_outlined
        : Icons.check_circle_outline;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: foreground, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppDesignTextStyles.semiboldInter14(foreground),
            ),
          ),
        ],
      ),
    );
  }
}
