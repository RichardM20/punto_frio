import 'package:flutter/material.dart';

/// Envoltura para [Get.bottomSheet] / modales tipo hoja: márgenes laterales,
/// esquinas redondeadas, barra de arrastre superior y [title] fijo (no scrollea).
///
/// [body] va dentro de un [Expanded]; debe ser un [CustomScrollView], [ListView]
/// u otro scroll con scroll interno.
class RoundedDraggableSheetShell extends StatelessWidget {
  const RoundedDraggableSheetShell({
    super.key,
    required this.maxHeight,
    required this.title,
    required this.body,
    this.footer,
    this.titleTrailing,
    this.backgroundColor,
    this.horizontalMargin = 10,
    this.topRadius = 22,
    this.bottomRadius = 16,
  });

  /// Altura máxima del sheet (p. ej. fracción de la pantalla).
  final double maxHeight;

  /// Texto del encabezado fijo bajo la barrita de arrastre.
  final String title;

  /// Contenido scrolleable (ocupa el espacio restante).
  final Widget body;

  /// Pie opcional (p. ej. botón cerrar), fijo abajo.
  final Widget? footer;

  /// Acción junto al título (p. ej. vaciar carrito).
  final Widget? titleTrailing;
  final Color? backgroundColor;

  final double horizontalMargin;
  final double topRadius;
  final double bottomRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = backgroundColor ?? theme.colorScheme.surface;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(horizontalMargin, 0, horizontalMargin, 10),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Material(
            color: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(topRadius),
                bottom: Radius.circular(bottomRadius),
              ),
              child: ColoredBox(
                color: surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SheetDragHandle(color: theme.colorScheme.outlineVariant),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 12, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (titleTrailing != null) titleTrailing!,
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: theme.dividerColor.withValues(alpha: 0.35),
                    ),
                    Expanded(child: body),
                    if (footer != null) ...[
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: theme.dividerColor.withValues(alpha: 0.35),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                        child: footer!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra horizontal centrada que indica que el sheet se puede arrastrar.
class SheetDragHandle extends StatelessWidget {
  const SheetDragHandle({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Center(
        child: Container(
          width: 40,
          height: 5,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}
