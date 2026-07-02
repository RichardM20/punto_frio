import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Orden fijo de bloques en la UI (coincide con [AppPermission.groupLabel]).
const List<String> _kPermissionGroupOrder = [
  'Operación',
  'Inventario',
  'Finanzas',
  'Administración',
];

class _PermissionGroupMeta {
  const _PermissionGroupMeta({
    required this.icon,
    required this.subtitle,
  });

  final IconData icon;
  final String subtitle;
}

const Map<String, _PermissionGroupMeta> _kPermissionGroupMeta = {
  'Operación': _PermissionGroupMeta(
    icon: Icons.storefront_outlined,
    subtitle: 'Ventas, caja y cobros del día',
  ),
  'Inventario': _PermissionGroupMeta(
    icon: Icons.inventory_2_outlined,
    subtitle: 'Consultar y administrar productos',
  ),
  'Finanzas': _PermissionGroupMeta(
    icon: Icons.account_balance_wallet_outlined,
    subtitle: 'Compras, cuentas, proveedores y reportes',
  ),
  'Administración': _PermissionGroupMeta(
    icon: Icons.manage_accounts_outlined,
    subtitle: 'Personal y accesos del negocio',
  ),
};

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
      return;
    }
    if (widget.isSaving || oldWidget.isSaving) return;
    if (!_permissionsMapsEqual(
      oldWidget.assistant.permissions,
      widget.assistant.permissions,
    )) {
      _permissions = _buildInitialMap(widget.assistant);
    }
  }

  bool _permissionsMapsEqual(
    Map<String, bool> a,
    Map<String, bool> b,
  ) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  void _toggle(AppPermission permission, bool value) {
    if (widget.isSaving) return;
    setState(() {
      _permissions[permission.firestoreKey] = value;
    });
    widget.onChanged(Map<String, bool>.from(_permissions));
  }

  Map<String, bool> _buildInitialMap(UserProfileModel assistant) {
    final effective = assistant.effectivePermissions;
    return {
      for (final p in AppPermission.values)
        p.firestoreKey: effective.contains(p),
    };
  }

  Map<String, List<AppPermission>> _groupedPermissions() {
    final groups = <String, List<AppPermission>>{};
    for (final p in AppPermission.values) {
      groups.putIfAbsent(p.groupLabel, () => []).add(p);
    }
    return groups;
  }

  int _activeCountInGroup(List<AppPermission> permissions) {
    return permissions
        .where((p) => _permissions[p.firestoreKey] == true)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final groups = _groupedPermissions();

    return IgnorePointer(
      ignoring: widget.isSaving,
      child: Opacity(
        opacity: widget.isSaving ? 0.6 : 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '¿Qué puede hacer en la app?',
              style: AppDesignTextStyles.semiboldInter15(
                AppDesignColors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Activa solo lo que necesite para su trabajo. Los cambios se '
              'guardan al mover cada interruptor.',
              style: AppDesignTextStyles.regularInter13(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ..._kPermissionGroupOrder.map((groupLabel) {
              final permissions = groups[groupLabel];
              if (permissions == null || permissions.isEmpty) {
                return const SizedBox.shrink();
              }
              final meta = _kPermissionGroupMeta[groupLabel]!;
              final active = _activeCountInGroup(permissions);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _PermissionGroupCard(
                  title: groupLabel,
                  subtitle: meta.subtitle,
                  icon: meta.icon,
                  activeCount: active,
                  totalCount: permissions.length,
                  children: [
                    for (var i = 0; i < permissions.length; i++) ...[
                      if (i > 0)
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: AppDesignColors.borderSubtle,
                        ),
                      _PermissionSwitchRow(
                        label: permissions[i].label,
                        value: _permissions[permissions[i].firestoreKey] ?? false,
                        onChanged: (v) => _toggle(permissions[i], v),
                      ),
                    ],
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

class _PermissionGroupCard extends StatelessWidget {
  const _PermissionGroupCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.activeCount,
    required this.totalCount,
    required this.children,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final int activeCount;
  final int totalCount;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppDesignColors.primaryExtraLight,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(
                      icon,
                      size: 20,
                      color: AppDesignColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppDesignTextStyles.semiboldInter14(
                          AppDesignColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppDesignTextStyles.regularInter12(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _ActiveCountChip(active: activeCount, total: totalCount),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppDesignColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppDesignColors.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveCountChip extends StatelessWidget {
  const _ActiveCountChip({required this.active, required this.total});

  final int active;
  final int total;

  @override
  Widget build(BuildContext context) {
    final allOn = active == total;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: allOn
            ? AppDesignColors.primaryExtraLight
            : AppDesignColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: allOn ? AppDesignColors.primary : AppDesignColors.divider,
        ),
      ),
      child: Text(
        '$active/$total',
        style: AppDesignTextStyles.semiboldInter12(
          allOn ? AppDesignColors.primary : AppDesignColors.onSurfaceMuted,
        ),
      ),
    );
  }
}

class _PermissionSwitchRow extends StatelessWidget {
  const _PermissionSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        dense: true,
        title: Text(
          label,
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurface,
          ),
        ),
        value: value,
        activeThumbColor: AppDesignColors.onPrimary,
        activeTrackColor: AppDesignColors.primary,
        onChanged: onChanged,
      ),
    );
  }
}
