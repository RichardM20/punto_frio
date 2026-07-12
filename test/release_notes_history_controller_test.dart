import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/modules/release_notes/controllers/release_notes_history_controller.dart';

void main() {
  test('loadHistory fills notes from AppReleaseNotes catalog', () async {
    final controller = ReleaseNotesHistoryController(
      versionKeyProvider: () async => '2.8.2+38',
    );

    await controller.loadHistory();

    expect(controller.notes.length, greaterThanOrEqualTo(3));
    expect(controller.notes.first.versionKey, '2.8.2+38');
    expect(controller.isLoading.value, isFalse);
    expect(controller.currentVersionKey.value, '2.8.2+38');
  });
}
