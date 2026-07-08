import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart'
    show AppDesignColors, AppDesignTextStyles;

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
    this.maxWidth,
  });

  /// Altura máxima del sheet (p. ej. fracción de la pantalla).
  final double maxHeight;

  /// Ancho máximo en vista ancha; el sheet queda centrado horizontalmente.
  final double? maxWidth;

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
    final surface = backgroundColor ?? AppDesignColors.surface;

    final sheet = ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: maxHeight,
        maxWidth: maxWidth ?? double.infinity,
      ),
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
                SheetDragHandle(color: AppDesignColors.outlineVariant),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppDesignTextStyles.semiboldInter20(),
                        ),
                      ),
                      ?titleTrailing,
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: AppDesignColors.dividerAlpha35,
                ),
                Expanded(child: body),
                if (footer != null) ...[
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: AppDesignColors.dividerAlpha35,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    child: Center(child: footer!),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(horizontalMargin, 0, horizontalMargin, 10),
        child: maxWidth != null
            ? Align(alignment: Alignment.bottomCenter, child: sheet)
            : sheet,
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
