import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Encabezado de sección en listados mobile (Stitch: «DEUDORES RECIENTES»).
class DailyLendingSectionHeader extends StatelessWidget {
  const DailyLendingSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: AppDesignTextStyles.semiboldInter11(
                AppDesignColors.onSurfaceVariant,
              ).copyWith(letterSpacing: 0.6),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                actionLabel!,
                style: AppDesignTextStyles.semiboldInter13(
                  AppDesignColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
