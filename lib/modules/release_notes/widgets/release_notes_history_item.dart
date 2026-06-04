import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/release_notes/app_release_notes.dart';

/// Bullets de una nota de versión (reutiliza estilo del modal de novedades).
class ReleaseNotesBulletList extends StatelessWidget {
  const ReleaseNotesBulletList({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final item in items)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.check_circle_outline,
                  size: 18,
                  color: AppDesignColors.primary,
                ),
              ),
              Expanded(
                child: Text(
                  item,
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Etiqueta visible en la versión instalada en este dispositivo.
class ReleaseNotesCurrentVersionBadge extends StatelessWidget {
  const ReleaseNotesCurrentVersionBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppDesignColors.primary.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          'Versión actual',
          style: AppDesignTextStyles.semiboldInter12(AppDesignColors.primary),
        ),
      ),
    );
  }
}

/// Ítem del historial: expandible por versión.
class ReleaseNotesHistoryItem extends StatelessWidget {
  const ReleaseNotesHistoryItem({
    super.key,
    required this.note,
    required this.initiallyExpanded,
    this.isCurrentVersion = false,
  });

  final AppReleaseNote note;
  final bool initiallyExpanded;
  final bool isCurrentVersion;

  @override
  Widget build(BuildContext context) {
    return ExpandableSectionCard(
      icon: Icons.new_releases_outlined,
      title: note.title,
      trailing: isCurrentVersion ? const ReleaseNotesCurrentVersionBadge() : null,
      showFooterButton: false,
      initiallyExpanded: initiallyExpanded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'Versión ${note.versionKey}',
            style: AppDesignTextStyles.semiboldInter12(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          ReleaseNotesBulletList(items: note.items),
        ],
      ),
    );
  }
}
