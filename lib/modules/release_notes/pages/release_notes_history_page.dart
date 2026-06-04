import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/release_notes/release_notes.dart';

/// Historial de novedades por versión desde [AppReleaseNotes] (expandibles).
class ReleaseNotesHistoryPage extends GetView<ReleaseNotesHistoryController> {
  const ReleaseNotesHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novedades de la app')),
      body: ResponsivePageWidth(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = controller.notes;
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Aún no hay novedades registradas en la app.\n\n'
                  'Cuando publiques una versión, añade su entrada en el '
                  'catálogo de novedades del proyecto.',
                  textAlign: TextAlign.center,
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }

          final currentKey = controller.currentVersionKey.value;
          return ListView(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 60),
            children: [
              ReleaseNotesHistoryHeader(versionCount: items.length),
              const SizedBox(height: 12),
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                ReleaseNotesHistoryItem(
                  note: items[i],
                  isCurrentVersion: items[i].versionKey == currentKey,
                  initiallyExpanded: items[i].versionKey == currentKey,
                ),
              ],
            ],
          );
        }),
      ),
    );
  }
}
