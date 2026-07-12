import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_deding_text_styles.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';

/// Botón de texto plano (sin icono ni borde) para acciones de **cancelar**.
///
/// Úsalo en pies de pantalla, diálogos y hojas donde la acción secundaria es
/// descartar/volver sin confirmar. Para la acción principal usa [PrimaryButton].
class CancelTextButton extends StatelessWidget {
  const CancelTextButton({
    super.key,
    this.label = 'Cancelar',
    required this.onPressed,
    this.isLoading = false,
    this.color,
    this.height,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  /// Color del texto; por defecto [AppDesignColors.onSurfaceVariant].
  final Color? color;

  /// Alto fijo para alinearlo con el botón principal contiguo.
  final double? height;

  /// Si es `true`, ocupa todo el ancho disponible.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppDesignColors.onSurfaceVariant;

    final button = TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: accent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        label,
        style: AppDesignTextStyles.semiboldInter14(accent),
      ),
    );

    if (height != null || expand) {
      return SizedBox(
        width: expand ? double.infinity : null,
        height: height,
        child: button,
      );
    }
    return button;
  }
}
