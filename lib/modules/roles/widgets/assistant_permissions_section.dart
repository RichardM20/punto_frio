import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Switches de permisos granulares para un ayudante.
class AssistantPermissionsSection extends StatefulWidget {
  const AssistantPermissionsSection({
    super.key,
    required this.assistant,
    required this.isSaving,
    required this.onChanged,
  });

  final UserProfileModel assistant;
  final bool isSaving;
  final ValueChanged<Map<String, bool>> onChanged;

  @override
  State<AssistantPermissionsSection> createState() =>
      _AssistantPermissionsSectionState();
}

class _AssistantPermissionsSectionState extends State<AssistantPermissionsSection> {
  late Map<String, bool> _permissions;

  @override
  void initState() {
    super.initState();
    _permissions = _buildInitialMap(widget.assistant);
  }

  @override
  void didUpdateWidget(covariant AssistantPermissionsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assistant.uid != widget.assistant.uid) {
      _permissions = _buildInitialMap(widget.assistant);
    }
  }

  Map<String, bool> _buildInitialMap(UserProfileModel assistant) {
    final effective = assistant.effectivePermissions;
    return {
      for (final p in AppPermission.values)
        p.firestoreKey: effective.contains(p),
    };
  }

  void _toggle(AppPermission permission, bool value) {
    setState(() {
      _permissions[permission.firestoreKey] = value;
    });
    widget.onChanged(Map<String, bool>.from(_permissions));
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<AppPermission>>{};
    for (final p in AppPermission.values) {
      groups.putIfAbsent(p.groupLabel, () => []).add(p);
    }

    return IgnorePointer(
      ignoring: widget.isSaving,
      child: Opacity(
        opacity: widget.isSaving ? 0.6 : 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Permisos',
              style: AppDesignTextStyles.semiboldInter14(),
            ),
            const SizedBox(height: 8),
            ...groups.entries.map((group) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.key,
                      style: AppDesignTextStyles.regularInter12(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                    ...group.value.map(
                      (p) => SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(
                          p.label,
                          style: AppDesignTextStyles.regularInter13(),
                        ),
                        value: _permissions[p.firestoreKey] ?? false,
                        onChanged: (v) => _toggle(p, v),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
