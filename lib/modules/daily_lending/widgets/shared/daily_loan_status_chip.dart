import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Badge de estado de préstamo (Activo / Pagado / Pendiente).
class DailyLoanStatusChip extends StatelessWidget {
  const DailyLoanStatusChip({
    super.key,
    required this.status,
    this.compact = false,
  });

  final DailyLoanStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      DailyLoanStatus.paid => (
          'Pagado',
          AppDesignColors.successSurface,
          AppDesignColors.onSuccess,
        ),
      DailyLoanStatus.active => (
          'Activo',
          AppDesignColors.primaryExtraLight,
          AppDesignColors.primary,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Text(
        label.toUpperCase(),
        style: (compact
                ? AppDesignTextStyles.semiboldInter11(fg)
                : AppDesignTextStyles.semiboldInter12(fg))
            .copyWith(letterSpacing: 0.4),
      ),
    );
  }
}
