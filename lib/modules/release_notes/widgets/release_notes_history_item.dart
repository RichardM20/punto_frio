import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/release_notes/stored_release_note.dart';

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

/// Ítem del historial: expandible por versión.
class ReleaseNotesHistoryItem extends StatelessWidget {
  const ReleaseNotesHistoryItem({
    super.key,
    required this.note,
    required this.initiallyExpanded,
  });

  final StoredReleaseNote note;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return ExpandableSectionCard(
      icon: Icons.new_releases_outlined,
      title: note.versionKey,
      showFooterButton: false,
      initiallyExpanded: initiallyExpanded,
      child: ReleaseNotesBulletList(items: note.items),
    );
  }
}
