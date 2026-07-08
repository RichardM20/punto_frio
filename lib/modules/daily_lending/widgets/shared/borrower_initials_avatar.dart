import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Avatar con iniciales del deudor (tabla web Stitch).
class BorrowerInitialsAvatar extends StatelessWidget {
  const BorrowerInitialsAvatar({
    super.key,
    required this.fullName,
    this.radius = 20,
  });

  final String fullName;
  final double radius;

  static String initialsFromName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return '?';
    final words = trimmed.split(RegExp(r'\s+'));
    if (words.length == 1) {
      final base = words.first;
      return base.substring(0, base.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${words.first[0]}${words[1][0]}'.toUpperCase();
  }

  static Color backgroundForName(String fullName) {
    const palette = [
      AppDesignColors.primary,
      AppDesignColors.success,
      AppDesignColors.warning,
      AppDesignColors.primaryDark,
      AppDesignColors.onSuccess,
    ];
    return palette[fullName.hashCode.abs() % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final bg = backgroundForName(fullName);
    return CircleAvatar(
      radius: radius,
      backgroundColor: bg.withValues(alpha: 0.12),
      child: Text(
        initialsFromName(fullName),
        style: AppDesignTextStyles.semiboldInter12(bg),
      ),
    );
  }
}
