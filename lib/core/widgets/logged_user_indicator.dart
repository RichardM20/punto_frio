import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/widgets/app_version_label.dart';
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
    final auth = Get.find<AuthFirebaseService>();
    return StreamBuilder<User?>(
      stream: auth.authStateChanges,
      initialData: auth.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data ?? auth.currentUser;
        final label = auth.sessionDisplayLabel(user);
        return switch (_layout) {
          _LoggedUserLayout.rail => _RailBody(label: label),
          _LoggedUserLayout.mobileBar => _MobileBarBody(label: label),
        };
      },
    );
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
          const Icon(Icons.person_pin_circle_outlined, color: Colors.white70),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const AppVersionLabel(
            style: TextStyle(fontSize: 11, color: Colors.white),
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
      color: Colors.indigo,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
        child: Row(
          children: [
            const Icon(Icons.person_outline, color: Colors.white70, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const AppVersionLabel(
              style: TextStyle(fontSize: 10, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
