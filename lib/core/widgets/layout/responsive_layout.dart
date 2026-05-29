import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../services/layout_service.dart';

/// Solo acota el ancho a [LayoutService.maxContentWidth] (sin padding extra).
///
/// Útil cuando un hijo (p. ej. [FinancialAccountsSection]) ya aplica márgenes horizontales.
class ResponsiveMaxWidth extends StatelessWidget {
  const ResponsiveMaxWidth({
    super.key,
    required this.child,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final capped = math.min(
          constraints.maxWidth,
          LayoutService.maxContentWidth,
        );
        return Align(
          alignment: alignment,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: capped,
              maxHeight: constraints.maxHeight,
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// Acota el ancho del cuerpo a [LayoutService.maxContentWidth] y aplica padding
/// horizontal según el viewport (16 / 24 px).
///
/// Propaga [BoxConstraints.maxHeight] del padre para que hijos con [Expanded] no
/// reciban altura infinita (p. ej. web con [Align] + [ConstrainedBox] solo `maxWidth`).
///
/// Uso: listados, `Column` con `Expanded`, ventas, inventario sin columna extra estrecha.
class ResponsivePageWidth extends StatelessWidget {
  const ResponsivePageWidth({
    super.key,
    required this.child,
    this.alignment = Alignment.topCenter,
    this.widePadding,
  });

  final Widget child;
  final AlignmentGeometry alignment;
  final double? widePadding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = LayoutService.financialAccountsLayoutForWidth(
          constraints.maxWidth,
          widePadding: widePadding,
        );
        final capped = math.min(
          constraints.maxWidth,
          LayoutService.maxContentWidth,
        );
        return Align(
          alignment: alignment,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: capped,
              maxHeight: constraints.maxHeight,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: layout.horizontalPadding,
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Formulario o columna scrollable: tope global, padding horizontal adaptativo y,
/// en vista ancha, columna centrada acotada (p. ej. [LayoutService.formColumnMaxWidth]).
class ResponsiveScrollableForm extends StatelessWidget {
  const ResponsiveScrollableForm({
    super.key,
    required this.child,
    this.verticalPadding = 16,
    this.alignment = Alignment.topCenter,
    this.narrowColumnMaxWidth,
  });

  /// Contenido dentro del [SingleChildScrollView] (típicamente un [Column]).
  final Widget child;

  final double verticalPadding;

  /// Alineación del bloque completo respecto al viewport (login usa [Alignment.center]).
  final AlignmentGeometry alignment;

  /// Si es null, en vista ancha se usa [LayoutService.formColumnMaxWidth].
  final double? narrowColumnMaxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = LayoutService.financialAccountsLayoutForWidth(
          constraints.maxWidth,
        );
        final wide = constraints.maxWidth >= LayoutService.wideLayoutBreakpoint;
        final narrowMax =
            narrowColumnMaxWidth ?? LayoutService.formColumnMaxWidth;
        final scroll = SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            layout.horizontalPadding,
            verticalPadding,
            layout.horizontalPadding,
            verticalPadding,
          ),
          child: child,
        );
        final capped = math.min(
          constraints.maxWidth,
          LayoutService.maxContentWidth,
        );
        final bounded = BoxConstraints(
          maxWidth: capped,
          maxHeight: constraints.maxHeight,
        );
        return Align(
          alignment: alignment,
          child: ConstrainedBox(
            constraints: bounded,
            child: wide
                ? Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: narrowMax,
                        maxHeight: constraints.maxHeight,
                      ),
                      child: scroll,
                    ),
                  )
                : scroll,
          ),
        );
      },
    );
  }
}
