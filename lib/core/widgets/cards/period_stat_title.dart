import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class PeriodStatTile extends StatelessWidget {
  const PeriodStatTile({
    super.key,
    required this.label,
    required this.amountCop,
  });

  final String label;
  final int amountCop;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppDesignTextStyles.boldManrope18(
                AppDesignColors.onPrimary.withValues(alpha: 0.92),
              ).copyWith(height: 1.1),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                amountCop.toCOP,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: AppDesignTextStyles.extraBoldInter16(
                  AppDesignColors.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
