# Exportar diseños Stitch — Módulo Cobra diarios

Guía para guardar los diseños de **Google Stitch** en el repo y pedir implementación o refinamiento en Cursor.

> Patrón hermano de [`docs/stitch_cash_shift/`](../stitch_cash_shift/). Tokens de color y tipografía: mismos que cierre de caja (`AppDesignColors` / `AppDesignTextStyles`).

## Mobile y web: diseños separados

**No** es un solo mockup responsive. Cada pantalla del módulo se exporta **dos veces**:

| Plataforma | Marco | Carpeta PNG | Prompts |
|------------|-------|-------------|---------|
| **Mobile** | 360 × 800 | [`MOBILE/`](MOBILE/) | `MOBILE-01` … `MOBILE-07` en el brief |
| **Web** | 1280 × 900 | [`WEB/`](WEB/) | `WEB-01` … `WEB-07` en el brief |

Mismo nombre funcional de pantalla en ambas; layout distinto (cards vs tabla, FAB vs botón header, sheet vs modal, 1 vs 2 columnas). Catálogo completo con títulos UI y archivos: [`DEEPSEEK_DESIGN_BRIEF.md` § Catálogo](DEEPSEEK_DESIGN_BRIEF.md).

## Carpetas

| Plataforma | Ruta |
|------------|------|
| Mobile (360×800) | [`MOBILE/`](MOBILE/) |
| Web (1280×900) | [`WEB/`](WEB/) |

Cada carpeta incluye **`DESIGN.md`** con checklist de pantallas y nombres de archivo PNG.

**Generar o refinar diseños:** [`DEEPSEEK_DESIGN_BRIEF.md`](DEEPSEEK_DESIGN_BRIEF.md) — prompts por pantalla + bloque global.

**Navegación en pantallas 01–05:** rutas con [`CustomScaffold`](../../lib/core/widgets/content/custom_scaffold.dart) — **sin** bottom navbar (móvil) **ni** NavigationRail (web). Entrada: Inventario → «Cobra diarios».

## Pasos rápidos

1. Genera en Stitch con los prompts de [`DEEPSEEK_DESIGN_BRIEF.md`](DEEPSEEK_DESIGN_BRIEF.md).
2. Exporta cada pantalla desde Stitch.
3. **Suelta las imágenes** en [`_incoming/MOBILE/`](_incoming/MOBILE/) o [`_incoming/WEB/`](_incoming/WEB/).
4. En Cursor: *«Ordena las imágenes de `docs/stitch_daily_lending/_incoming/`»* — se renombran (`01_…`, `02_…`) y se mueven a `MOBILE/` o `WEB/`.
5. Marca `[x]` en el checklist del `DESIGN.md` correspondiente.
6. Pide ajuste Flutter: *«Alinea `lib/modules/daily_lending/` con los PNG en `docs/stitch_daily_lending/`»*.

## ¿Cursor se conecta a Stitch?

**No.** Canales que funcionan:

- PNG en estas carpetas
- Imágenes pegadas en el chat
- Figma (si importas desde Stitch y usas MCP de Figma)

## Plan de producto

Alcance funcional: [`docs/MODULE_DAILY_LENDING.md`](../MODULE_DAILY_LENDING.md).

Implementación Flutter actual:

- [`lib/modules/daily_lending/`](../../lib/modules/daily_lending/)
- Bodies mobile/web: `pages/*_bodies.dart`

## Orden sugerido de exportación

1. `01` listado deudores (mobile + web)
2. `04` nuevo préstamo (mobile + web)
3. `05` detalle préstamo activo
4. `03` préstamos del deudor
5. `02` diálogo nuevo/editar deudor
6. `06` registrar abono (sheet mobile / modal web)
7. `07` permisos ayudantes (opcional)
