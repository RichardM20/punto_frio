# Notas de novedades (modal en Home)

**Última actualización:** julio 2026 (v2.8.0+36).

Al entrar al **home** (`HomePage`), la app puede mostrar un **modal** con las novedades de la versión instalada. El historial en **«Novedades de la app»** lista **todo el catálogo embebido** en código, no datos guardados en el dispositivo.

## Comportamiento

| Regla | Detalle |
|-------|---------|
| Cuándo aparece el modal | Post-login, en `HomeController.onReady` (post-frame). |
| Cuándo no (modal) | Ya pulsó «Entendido» para esa clave `X.Y.Z+build`, o no hay entrada en el catálogo. |
| Persistencia modal | `SharedPreferences` → `last_seen_release_notes_version` (móvil y web). |
| Catálogo | [`app_release_notes.dart`](../lib/core/release_notes/app_release_notes.dart) — fuente única de verdad. |
| Historial | [`AppReleaseNotes.catalogSortedDesc`](../lib/core/release_notes/app_release_notes.dart) — todas las versiones del catálogo, más reciente primero. |
| UI modal | [`ReleaseNotesDialog`](../lib/core/widgets/dialogs/release_notes_dialog.dart) sobre **`CustomAlertDialog`**. |
| Pantalla historial | [`ReleaseNotesHistoryPage`](../lib/modules/release_notes/pages/release_notes_history_page.dart): listado completo del catálogo (más reciente arriba), cabecera con conteo, etiqueta **Versión actual** en la instalada, expandibles por versión. |

## Acceso al historial (vista)

Tocar la etiqueta de versión (`vX.Y.Z (build)`) en [`LoggedUserIndicator`](../lib/core/widgets/indicators/logged_user_indicator.dart) → `Routes.RELEASE_NOTES_HISTORY`.

## Archivos clave

| Archivo | Rol |
|---------|-----|
| [`lib/core/release_notes/app_release_notes.dart`](../lib/core/release_notes/app_release_notes.dart) | Catálogo estático + `catalogSortedDesc`. |
| [`lib/core/release_notes/release_notes_version_sort.dart`](../lib/core/release_notes/release_notes_version_sort.dart) | Orden semver+build. |
| [`lib/core/services/release_notes_service.dart`](../lib/core/services/release_notes_service.dart) | Modal (ack en memoria de sesión). |
| [`lib/modules/release_notes/`](../lib/modules/release_notes/) | Pantalla historial (`release_notes_history_header.dart`, `release_notes_history_item.dart`). |
| [`test/release_notes_service_test.dart`](../test/release_notes_service_test.dart) | Tests del servicio. |
| [`test/release_notes_history_controller_test.dart`](../test/release_notes_history_controller_test.dart) | Tests del historial desde catálogo. |

## Checklist — publicar nueva versión

1. Bump en `pubspec.yaml` (script o manual).
2. Entrada nueva en `app_release_notes.dart` con **`versionKey` exacta**.
3. `flutter test test/release_notes_service_test.dart test/release_notes_history_controller_test.dart`.

## Solución de problemas

| Síntoma | Causa habitual | Acción |
|---------|----------------|--------|
| No aparece el modal | Sin entrada en catálogo para `X.Y.Z+build` actual | Añadir `AppReleaseNote` con clave exacta. |
| Modal en cada arranque | No se guardó «Entendido» o misma versión+build | Tras «Entendido» no repite hasta subir `version` o `build` en `pubspec.yaml`. |
| Historial vacío | Catálogo `_catalog` vacío | Añadir entradas en `app_release_notes.dart`. |

Documentación del módulo: [`MODULE_RELEASE_NOTES.md`](MODULE_RELEASE_NOTES.md).
