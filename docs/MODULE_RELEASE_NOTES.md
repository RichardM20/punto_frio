# Módulo «Novedades de la app» (`release_notes/`)

**Última actualización:** julio 2026.

Modal al entrar al home (una vez por `X.Y.Z+build` vía prefs) y historial desde el **catálogo embebido** [`app_release_notes.dart`](../lib/core/release_notes/app_release_notes.dart). Sin historial JSON local.

## Objetivo

1. Resumen de cambios al abrir el home (modal «Entendido»), **una sola vez por versión+build** (móvil y web).
2. Consultar **todas las versiones documentadas** en el proyecto desde la pantalla historial.

## Flujo

```mermaid
sequenceDiagram
  participant Home as HomeController
  participant Svc as ReleaseNotesService
  participant Cat as AppReleaseNotes
  participant Hist as ReleaseNotesHistoryPage

  Home->>Svc: shouldShowReleaseNotes
  Svc->>Cat: forVersionKey
  participant Prefs as SharedPreferences
  alt hay catálogo y no vista
    Home->>Home: ReleaseNotesDialog
    Home->>Svc: markReleaseNotesSeen
    Svc->>Prefs: last_seen_release_notes_version
  end
  Note over Hist: Toca versión en LoggedUserIndicator
  Hist->>Cat: catalogSortedDesc
```

## Capas

| Capa | Archivo |
|------|---------|
| Catálogo | `lib/core/release_notes/app_release_notes.dart` |
| Orden | `lib/core/release_notes/release_notes_version_sort.dart` |
| Servicio modal | `lib/core/services/release_notes_service.dart` |
| Prefs modal | `lib/core/services/preferences_storage.dart` → `last_seen_release_notes_version` |
| Historial UI | `lib/modules/release_notes/` |

## Pantalla historial (`ReleaseNotesHistoryPage`)

- **Datos:** `ReleaseNotesHistoryController.loadHistory()` asigna `AppReleaseNotes.catalogSortedDesc` (todas las entradas del catálogo, **más reciente primero**; el orden en `_catalog` no importa).
- **Cabecera:** `ReleaseNotesHistoryHeader` — cuenta de versiones documentadas y texto «Ordenadas de la más reciente a la anterior».
- **Tarjetas:** `ReleaseNotesHistoryItem` + `ExpandableSectionCard` — título = `note.title`; en el cuerpo, «Versión X.Y.Z+build»; la instalada lleva **`ReleaseNotesCurrentVersionBadge`** («Versión actual») en `trailing` y se expande al abrir la pantalla.
- **Acceso:** tocar la versión en `LoggedUserIndicator` → `Routes.RELEASE_NOTES_HISTORY`.

## Catálogo actual (julio 2026)

Entradas en `app_release_notes.dart`: `2.8.1+37`, `2.8.0+36`, `2.7.2+35`, `2.7.1+34`, `2.7.0+33`, `2.6.1+32`, `2.6.0+31`, `2.5.1+30`, `2.5.0+29`, `2.4.1+28`, `2.4.0+27`, `2.3.0+26`, `2.2.1+25`, `2.1.1+23`, `2.0.0+20`. Solo la clave que coincide con `pubspec.yaml` dispara el modal.

## Eliminado (junio 2026)

- `release_notes_local_storage.dart`, `stored_release_note.dart` y prefs `release_notes_local_history` — el historial **no** se acumula en el dispositivo; solo el ack del modal en `last_seen_release_notes_version`.

## Tests

- `test/release_notes_service_test.dart`
- `test/release_notes_history_controller_test.dart`

## Referencias

- [`RELEASE_NOTES.md`](RELEASE_NOTES.md)
- [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md)
