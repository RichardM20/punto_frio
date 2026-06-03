import 'package:punto_frio_donde_angel/core/release_notes/app_release_notes.dart';

/// Nota de versión persistida localmente en el dispositivo.
class StoredReleaseNote {
  const StoredReleaseNote({
    required this.versionKey,
    required this.title,
    required this.items,
    required this.savedAt,
  });

  final String versionKey;
  final String title;
  final List<String> items;
  final DateTime savedAt;

  factory StoredReleaseNote.fromAppReleaseNote(AppReleaseNote note) {
    return StoredReleaseNote(
      versionKey: note.versionKey,
      title: note.title,
      items: List<String>.from(note.items),
      savedAt: DateTime.now(),
    );
  }

  factory StoredReleaseNote.fromJson(Map<String, dynamic> json) {
    return StoredReleaseNote(
      versionKey: (json['version_key'] as String?)?.trim() ?? '',
      title: (json['title'] as String?)?.trim() ?? '',
      items: [
        for (final item in (json['items'] as List<dynamic>? ?? const []))
          item.toString(),
      ],
      savedAt: DateTime.tryParse((json['saved_at'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() => {
        'version_key': versionKey,
        'title': title,
        'items': items,
        'saved_at': savedAt.toIso8601String(),
      };
}
