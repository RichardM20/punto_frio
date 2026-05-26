import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

import '../../../../data/models/general/temperature.dart' show Temperature;

class TemperatureBody extends StatelessWidget {
  const TemperatureBody({
    super.key,
    required this.temperature,
    required this.onTemperatureSelected,
  });

  final Temperature? temperature;
  final Function(Temperature) onTemperatureSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      physics: const BouncingScrollPhysics(),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _TemperatureOptionCard(
                selected: temperature == Temperature.cold,
                selectedBg: AppDesignColors.primary,
                selectedOnColor: AppDesignColors.onPrimary,
                unselectedBg: const Color(0xFFF4F5F7),
                title: Temperature.cold.label,
                subtitle: 'Ideal para beber',
                icon: Icons.ac_unit_rounded,
                iconCircleSelected: Colors.white24,
                iconCircleUnselected: Colors.grey.shade200,
                iconColorSelected: AppDesignColors.onPrimary,
                iconColorUnselected: AppDesignColors.primary,
                onTap: () => onTemperatureSelected(Temperature.cold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _TemperatureOptionCard(
                selected: temperature == Temperature.ambient,
                selectedBg: AppDesignColors.primary,
                selectedOnColor: AppDesignColors.onPrimary,
                unselectedBg: const Color(0xFFF4F5F7),
                title: 'Al clima',
                subtitle: 'Sin refrigerar',
                icon: Icons.wb_sunny_rounded,
                iconCircleSelected: Colors.white24,
                iconCircleUnselected: Colors.grey.shade200,
                iconColorSelected: AppDesignColors.onPrimary,
                iconColorUnselected: Colors.orange.shade700,
                onTap: () => onTemperatureSelected(Temperature.ambient),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TemperatureOptionCard extends StatelessWidget {
  const _TemperatureOptionCard({
    required this.selected,
    required this.selectedBg,
    required this.selectedOnColor,
    required this.unselectedBg,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconCircleSelected,
    required this.iconCircleUnselected,
    required this.iconColorSelected,
    required this.iconColorUnselected,
    required this.onTap,
  });

  final bool selected;
  final Color selectedBg;
  final Color selectedOnColor;
  final Color unselectedBg;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconCircleSelected;
  final Color iconCircleUnselected;
  final Color iconColorSelected;
  final Color iconColorUnselected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? selectedBg : unselectedBg;
    final onMain = selected ? selectedOnColor : const Color(0xFF2D2D2D);
    final onSub = selected
        ? selectedOnColor.withValues(alpha: 0.92)
        : Colors.grey.shade600;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? iconCircleSelected : iconCircleUnselected,
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: selected ? iconColorSelected : iconColorUnselected,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: onMain,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                  color: onSub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
