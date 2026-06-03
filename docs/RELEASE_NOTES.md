# Notas de novedades (modal en Home)

**Última actualización:** junio 2026.

Al entrar al **home** (`HomePage`), la app puede mostrar un **modal** con las novedades de la versión instalada. El usuario lo ve **una sola vez por clave `X.Y.Z+build`** (misma convención que `pubspec.yaml` y `AppVersionUtils.getVersionKey()`).

## Comportamiento

| Regla | Detalle |
|-------|---------|
| Cuándo aparece | Post-login, en `HomeController.onReady` (post-frame). |
| Cuándo no | Ya pulsó «Entendido» en esa versión+build, o no hay entrada en el catálogo. |
| Persistencia modal | `SharedPreferences` → clave `last_seen_release_notes_version`. |
| Historial local | `SharedPreferences` → JSON en `release_notes_local_history` (se guarda al pulsar «Entendido»). |
| UI modal | [`ReleaseNotesDialog`](../lib/core/widgets/dialogs/release_notes_dialog.dart) sobre **`CustomAlertDialog`**: scroll, bullets, `showCancelButton: false`, `barrierDismissible: false`. |
| Pantalla historial | [`ReleaseNotesHistoryPage`](../lib/modules/release_notes/pages/release_notes_history_page.dart): expandibles [`ExpandableSectionCard`](../lib/core/widgets/cards/expandable_section_card.dart) (`showFooterButton: false`) por `versionKey`. |

## Acceso al historial (vista)

**Único punto de entrada:** tocar la etiqueta de versión (`vX.Y.Z (build)`) en la barra de usuario del home ([`LoggedUserIndicator`](../lib/core/widgets/indicators/logged_user_indicator.dart)):

- **Móvil:** franja morada encima del bottom navigation (versión a la derecha).
- **Web/ancho:** parte inferior del navigation rail.

Tooltip: «Ver novedades de la app». Login/registro: la versión no es tocable.

Ruta: `Routes.RELEASE_NOTES_HISTORY` → pantalla **«Novedades de la app»**.

## Archivos clave

| Archivo | Rol |
|---------|-----|
| [`lib/core/release_notes/app_release_notes.dart`](../lib/core/release_notes/app_release_notes.dart) | Catálogo estático (`AppReleaseNote`: `versionKey`, `title`, `items`). |
| [`lib/core/release_notes/stored_release_note.dart`](../lib/core/release_notes/stored_release_note.dart) | DTO persistido en el dispositivo. |
| [`lib/core/services/release_notes_local_storage.dart`](../lib/core/services/release_notes_local_storage.dart) | JSON local, deduplicado por `versionKey`. |
| [`lib/core/services/release_notes_service.dart`](../lib/core/services/release_notes_service.dart) | Modal + `localHistory()`. |
| [`lib/modules/release_notes/`](../lib/modules/release_notes/) | Pantalla historial (controller, page, widgets). |
| [`lib/modules/home/controllers/home_controller.dart`](../lib/modules/home/controllers/home_controller.dart) | Orquesta el modal al cargar el shell. |
| [`test/release_notes_service_test.dart`](../test/release_notes_service_test.dart) | Tests del servicio. |
| [`test/release_notes_local_storage_test.dart`](../test/release_notes_local_storage_test.dart) | Tests del almacenamiento local. |

## Checklist — nueva funcionalidad notable

Cuando cierres una feature **visible para el usuario** (actualiza `PROJECT_CONTEXT.md` o guía de usuario):

1. Abre [`app_release_notes.dart`](../lib/core/release_notes/app_release_notes.dart).
2. Añade un **bullet** en la entrada de la versión **en curso** (`versionKey` = línea `version:` de `pubspec.yaml`).
3. Si esa versión+build **ya se publicó** y usuarios pudieron ver el modal, **sube el build** (o el patch al publicar) para que vuelva a mostrarse una vez con el ítem nuevo.

Ejemplo de bullet:

```dart
'Descripción clara en lenguaje del negocio, sin jerga técnica.',
```

## Checklist — publicar nueva versión

Antes o junto con [`scripts/release_apk_and_web.sh`](../scripts/release_apk_and_web.sh):

1. Ejecutar el script (incrementa `pubspec.yaml`, p. ej. `2.2.1+25` → `2.2.2+26`).
2. Crear o completar en `app_release_notes.dart` una entrada con **`versionKey` exacta** post-bump.
3. Listar **todas** las novedades de ese release en `items`.
4. Commitear `pubspec.yaml` + `app_release_notes.dart` (+ docs de producto si aplica).
5. Verificar con `flutter test test/release_notes_service_test.dart test/release_notes_local_storage_test.dart`.

Formato de entrada:

```dart
AppReleaseNote(
  versionKey: '2.3.0+26',
  title: 'Novedades en v2.3.0',
  items: [
    'Primera mejora…',
    'Segunda mejora…',
  ],
),
```

## Solución de problemas

| Síntoma | Causa habitual | Acción |
|---------|----------------|--------|
| No aparece el modal tras instalar/actualizar | No hay entrada en `app_release_notes.dart` con la clave **exacta** de `pubspec.yaml` (`X.Y.Z+build`) | Añadir/actualizar entrada; volver a compilar y publicar. |
| Modal salió una vez y no repite | Comportamiento esperado | Solo se repite al subir `version` o `build` en `pubspec.yaml` y tener catálogo nuevo. |
| Historial vacío | Aún no se confirmó ninguna versión con «Entendido» | Entrar al home, confirmar modal, o revisar tras la próxima release. |

Log de depuración (consola): `ReleaseNotesService — Sin notas en catálogo para versión …`.

Documentación del módulo: [`MODULE_RELEASE_NOTES.md`](MODULE_RELEASE_NOTES.md).

## Qué no hace el modal

- No reemplaza changelog de Git ni documentación técnica en `docs/`.
- No se muestra en login ni en rutas fuera del home.
- **Vaciar venta** u otras acciones no reinician el modal; solo cambia la clave de versión o la prefs tras «Entendido».
- El historial local **no** incluye versiones anteriores a esta feature; crece al confirmar cada release desde su implementación.

## Referencias

- [`MODULE_RELEASE_NOTES.md`](MODULE_RELEASE_NOTES.md) — diseño del módulo, capas y UI.
- [`ARCHITECTURE.md`](ARCHITECTURE.md) — cierre de módulo y publicación APK/web.
- [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) — contexto funcional del shell home.
