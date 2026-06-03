# Módulo «Novedades de la app» (`release_notes/`)

**Última actualización:** junio 2026.

Documentación del **modal de novedades** al entrar al home y de la **pantalla de historial local**. Mantenimiento operativo: [`RELEASE_NOTES.md`](RELEASE_NOTES.md).

## Objetivo

1. Mostrar **una vez por versión+build** un resumen de cambios al usuario (modal «Entendido»).
2. Guardar en el dispositivo cada nota confirmada y permitir **consultar el historial** sin depender del servidor.

## Flujo

```mermaid
sequenceDiagram
  participant Home as HomeController
  participant Svc as ReleaseNotesService
  participant Cat as AppReleaseNotes
  participant Prefs as SharedPreferences
  participant Hist as ReleaseNotesHistoryPage

  Home->>Svc: shouldShowReleaseNotes
  Svc->>Cat: forVersionKey
  alt hay catálogo y no vista
    Home->>Home: ReleaseNotesDialog CustomAlertDialog
    Home->>Svc: markReleaseNotesSeen
    Svc->>Prefs: last_seen + JSON historial
  end
  Note over Hist: Usuario toca vX.Y.Z en LoggedUserIndicator
  Hist->>Svc: localHistory
  Svc->>Prefs: release_notes_local_history
```

## UI

| Pieza | Ubicación |
|-------|-----------|
| Modal | Post-login, `HomeController.onReady` (post-frame). `CustomAlertDialog` vía `ReleaseNotesDialog`. |
| Historial | `Routes.RELEASE_NOTES_HISTORY` — AppBar «Novedades de la app». |
| Entrada historial | Tocar **versión** en `LoggedUserIndicator` (barra móvil / rail). Tooltip: «Ver novedades de la app». |
| Ítem historial | `ExpandableSectionCard` (`showFooterButton: false`), título = `versionKey`. |

## Capas

| Capa | Archivo |
|------|---------|
| Catálogo embebido | `lib/core/release_notes/app_release_notes.dart` |
| DTO local | `lib/core/release_notes/stored_release_note.dart` |
| Orden semver | `lib/core/release_notes/release_notes_version_sort.dart` |
| JSON prefs | `lib/core/services/release_notes_local_storage.dart` |
| Orquestación | `lib/core/services/release_notes_service.dart` |
| Modal | `lib/core/widgets/dialogs/release_notes_dialog.dart` |
| Pantalla | `lib/modules/release_notes/` |
| Home | `lib/modules/home/controllers/home_controller.dart` |

## Reglas críticas

- **`versionKey` en catálogo = `pubspec.yaml` exacto** (p. ej. `2.3.0+26`). Si falta la entrada, **no hay modal** (log debug en `ReleaseNotesService`).
- Historial local: solo notas **confirmadas** con «Entendido»; no incluye versiones anteriores a la feature.
- Login/registro: versión visible pero **no tocable**.

## Tests

- `test/release_notes_service_test.dart`
- `test/release_notes_local_storage_test.dart`

## Cambios relacionados en v2.3.0 (misma release)

Documentados en otros módulos:

- **Ventas — reset buscador:** [`MODULE_SALES_INLINE.md`](MODULE_SALES_INLINE.md).
- **Ventas — «Pagó con» / vuelto informativo:** `sales_cash_change.dart`, pie `SalesConfirmBar`.

## Referencias

- [`RELEASE_NOTES.md`](RELEASE_NOTES.md) — checklists release y feature.
- [`ARCHITECTURE.md`](ARCHITECTURE.md) — cierre de módulo y publicación APK/web.
- [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) — shell home.
