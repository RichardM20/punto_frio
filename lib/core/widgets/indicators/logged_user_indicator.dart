import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Muestra quién tiene la sesión abierta; se actualiza con [AuthFirebaseService.authStateChanges].
class LoggedUserIndicator extends StatelessWidget {
  const LoggedUserIndicator.rail({super.key})
    : _layout = _LoggedUserLayout.rail;

  const LoggedUserIndicator.mobileBar({super.key})
    : _layout = _LoggedUserLayout.mobileBar;

  final _LoggedUserLayout _layout;

  @override
  Widget build(BuildContext context) {
    final session = UserSessionStorageService.instance;
    final roleLabel = switch (session.role) {
      AppRole.owner => 'Dueño',
      AppRole.assistant => 'Ayudante',
      null => '',
    };
    final name = session.userName;
    final label = roleLabel.isEmpty ? name : '$name · $roleLabel';
    return switch (_layout) {
      _LoggedUserLayout.rail => _RailBody(label: label),
      _LoggedUserLayout.mobileBar => _MobileBarBody(label: label),
    };
  }
}

enum _LoggedUserLayout { rail, mobileBar }

class _RailBody extends StatelessWidget {
  const _RailBody({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.person_pin_circle_outlined,
            color: AppDesignColors.onPrimary.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppDesignTextStyles.regularInter11(
              AppDesignColors.onPrimary,
            ),
          ),
          AppVersionLabel(
            style: AppDesignTextStyles.regularInter11(
              AppDesignColors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileBarBody extends StatelessWidget {
  const _MobileBarBody({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppDesignColors.primary,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
        child: Row(
          children: [
            Icon(
              Icons.person_outline,
              color: AppDesignColors.onPrimary.withValues(alpha: 0.7),
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppDesignTextStyles.regularInter14(
                  AppDesignColors.onPrimary,
                ),
              ),
            ),
            AppVersionLabel(
              style: AppDesignTextStyles.regularInter10(
                AppDesignColors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
