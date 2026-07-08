import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Sección colapsable con cabecera (icono, título, chevron) y cuerpo animado.
///
/// Pensado para formularios largos: al tocar la cabecera se expande o contrae
/// el [child]. Reutilizable en cualquier módulo.
class ExpandableSectionCard extends StatefulWidget {
  const ExpandableSectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    this.initiallyExpanded = false,
    this.isExpanded,
    this.onExpansionChanged,
    this.borderRadius = 12,
    this.elevation = 2,
    this.bodyPadding = const EdgeInsets.fromLTRB(16, 8, 16, 16),
    this.showFooterButton = true,
  });

  final IconData icon;
  final String title;

  /// Texto secundario bajo [title] en la cabecera (p. ej. correo).
  final String? subtitle;
  final Widget child;

  /// Acción visible en cabecera (p. ej. botón), incluso colapsado.
  final Widget? trailing;

  final bool initiallyExpanded;

  /// Expansión controlada desde el padre (p. ej. acordeón de ayudantes).
  final bool? isExpanded;
  final ValueChanged<bool>? onExpansionChanged;
  final double borderRadius;
  final double elevation;
  final EdgeInsetsGeometry bodyPadding;

  /// Si es `false`, no muestra el botón «Guardar» al expandir (solo lectura).
  final bool showFooterButton;

  @override
  State<ExpandableSectionCard> createState() => _ExpandableSectionCardState();
}

class _ExpandableSectionCardState extends State<ExpandableSectionCard> {
  late bool _internalExpanded;

  bool get _expanded => widget.isExpanded ?? _internalExpanded;

  @override
  void initState() {
    super.initState();
    _internalExpanded = widget.initiallyExpanded;
  }

  void _toggle() {
    final next = !_expanded;
    if (widget.onExpansionChanged != null) {
      widget.onExpansionChanged!(next);
    } else {
      setState(() => _internalExpanded = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: !_expanded ? 0 : widget.elevation,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        side: !_expanded
            ? BorderSide.none
            : BorderSide(color: AppDesignColors.divider, width: 1.5),
      ),
      color: AppDesignColors.surface,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            child: Row(
              children: [
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _toggle,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        child: Row(
                          spacing: 10,
                          children: [
                            Icon(
                              widget.icon,
                              size: 22,
                              color: AppDesignColors.primary,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.title,
                                    style: AppDesignTextStyles.semiboldInter16(
                                      AppDesignColors.primary,
                                    ),
                                  ),
                                  if (widget.subtitle != null &&
                                      widget.subtitle!.trim().isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      widget.subtitle!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppDesignTextStyles.regularInter12(
                                        AppDesignColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.trailing != null) widget.trailing!,
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _toggle,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeInOut,
                        child: Icon(
                          Icons.expand_more,
                          color: AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            firstChild: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Divider(color: AppDesignColors.divider, height: 1),
                Padding(padding: widget.bodyPadding, child: widget.child),

                if (widget.showFooterButton)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: 12,
                      left: 16,
                      right: 16,
                    ),
                    child: PrimaryButton(
                      label: 'Guardar',
                      icon: Icons.save_outlined,
                      onPressed: _toggle,
                    ),
                  ),
              ],
            ),
            secondChild: const SizedBox(width: double.infinity),
            crossFadeState: _expanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 220),
            sizeCurve: Curves.easeInOut,
          ),
        ],
      ),
    );
  }
}
