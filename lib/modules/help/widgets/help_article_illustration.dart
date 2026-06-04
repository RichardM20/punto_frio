import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/help/widgets/help_image_preview_dialog.dart';

/// Miniatura de ilustración; al tocar abre el diálogo ampliado.
class HelpArticleIllustration extends StatelessWidget {
  const HelpArticleIllustration({
    super.key,
    required this.assetPath,
    this.caption,
  });

  final String assetPath;
  final String? caption;

  static const double _thumbnailMaxHeight = 180;

  @override
  Widget build(BuildContext context) {
    final label = caption?.trim().isNotEmpty == true
        ? caption!
        : 'Ver ilustración ampliada';

    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => showHelpIllustrationDialog(
            context,
            assetPath: assetPath,
            caption: caption,
          ),
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppDesignColors.borderSubtle),
              color: AppDesignColors.background,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(11),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxHeight: _thumbnailMaxHeight,
                        ),
                        child: Image.asset(
                          assetPath,
                          fit: BoxFit.contain,
                          width: double.infinity,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppDesignColors.surface.withValues(
                            alpha: 0.92,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppDesignColors.borderChip,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 4,
                            children: [
                              Icon(
                                Icons.zoom_in,
                                size: 18,
                                color: AppDesignColors.primary,
                              ),
                              Text(
                                'Ampliar',
                                style: AppDesignTextStyles.semiboldInter11(
                                  AppDesignColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (caption != null && caption!.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    child: Text(
                      caption!,
                      style: AppDesignTextStyles.regularInter11(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
