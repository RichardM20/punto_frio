import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Tile de tipo de extracto trimestral (ventas / compras).
class QuarterExtractTypeTile extends StatelessWidget {
  const QuarterExtractTypeTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppDesignColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppDesignColors.divider),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppDesignColors.primaryExtraLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppDesignColors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppDesignTextStyles.semiboldInter16(
                        AppDesignColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppDesignTextStyles.regularInter13(
                        AppDesignColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppDesignColors.onSurfaceMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
