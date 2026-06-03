import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/release_notes/controllers/release_notes_history_controller.dart';
import 'package:punto_frio_donde_angel/modules/release_notes/widgets/release_notes_history_item.dart';

/// Historial local de novedades por versión (expandibles).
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
                  'Aún no hay novedades guardadas en este dispositivo.\n\n'
                  'Aparecerán aquí cuando confirmes las novedades de cada '
                  'actualización con «Entendido».',
                  textAlign: TextAlign.center,
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }

          final currentKey = controller.currentVersionKey.value;
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(0, 16, 0, 24),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final note = items[index];
              return ReleaseNotesHistoryItem(
                note: note,
                initiallyExpanded: note.versionKey == currentKey,
              );
            },
          );
        }),
      ),
    );
  }
}
