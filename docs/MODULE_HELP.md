# Módulo Ayuda (FAQ in-app)

**Última actualización:** julio 2026 (v2.8.1+37).

Pantalla de ayuda integrada: explica funciones de la app (inventario, ventas, fiados, cuentas, etc.) con búsqueda, filtros por módulo e ilustraciones ampliables.

## Acceso

| Dónde | Cómo |
|-------|------|
| Inventario | Icono **?** (`Icons.help_outline`) en el `leading` del `AppBar` → `Routes.HELP` |

## Comportamiento

| Función | Detalle |
|---------|---------|
| Catálogo | `kHelpArticles` en `lib/modules/help/data/help_catalog.dart` (~37 artículos, texto alineado a `docs/GUIA_USO_APP.txt`) |
| Búsqueda | `filterHelpArticles` — título (+3), keywords (+2), cuerpo (+1); `foldSpanishSearch` |
| Chips | `HelpCategoryFilterChips` — filtro por `HelpCategory`; combinable con búsqueda |
| Rol | `HelpAudience` + `isHelpArticleVisible` — el ayudante no ve artículos de dueño (proveedores, compras, cuentas, etc.) |
| Ilustraciones | `illustrationAsset` / `illustrationCaption`; miniatura + diálogo con `InteractiveViewer` |

## Archivos clave

| Archivo | Rol |
|---------|-----|
| `lib/modules/help/pages/help_page.dart` | Pantalla principal |
| `lib/modules/help/controllers/help_controller.dart` | Búsqueda y categoría seleccionada |
| `lib/core/utils/help/help_article_search.dart` | Filtrado y orden |
| `lib/modules/help/widgets/help_category_filter_chips.dart` | Chips por módulo |
| `lib/modules/help/widgets/help_article_illustration.dart` | Miniatura tocable |
| `lib/modules/help/widgets/help_image_preview_dialog.dart` | Diálogo ampliado |
| `assets/help/*.png` | Capturas (ver `assets/help/README.md`) |
| `lib/core/utils/app/assets_utils.dart` | `HelpAssets` — rutas constantes |
| `lib/core/bindings.dart` | `HelpBinding` |
| `lib/core/routes/app_pages.dart` | `Routes.HELP` |

## Tests

- `test/help_article_search_test.dart` — búsqueda, rol, categoría
- `test/help_article_assets_test.dart` — assets de ilustración en bundle

## Mantenimiento

1. Nuevo flujo visible → artículo en `help_catalog.dart` + bullet en guía `docs/GUIA_USO_APP.txt` §2.7.
2. Captura → PNG en `assets/help/` + entrada en `HelpAssets` + `illustrationAsset` en el artículo.
3. Feature notable para usuarios → bullet en `lib/core/release_notes/app_release_notes.dart` para la versión en `pubspec.yaml`.

## Evolutivos (fuera de MVP)

- Deep link desde artículo a pantalla (`Get.toNamed`)
- FAQ remoto / CMS
- Más idiomas
