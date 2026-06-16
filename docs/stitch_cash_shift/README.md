# Exportar diseños Stitch — Módulo Cierre de caja

Guía para guardar los diseños de **Google Stitch** en el repo y pedir revisión o implementación en Cursor.

> Carpeta independiente de [`docs/sem_to_sem_docs/`](../sem_to_sem_docs/) (módulo «Semana a semana»).

## Carpetas

| Plataforma | Ruta |
|------------|------|
| Mobile (360×800) | [`MOBILE/`](MOBILE/) |
| Web (1280×900) | [`WEB/`](WEB/) |

Cada carpeta incluye un **`DESIGN.md`** con tokens sincronizados a `lib/core/theme/app_design_colors.dart` y `lib/core/theme/app_deding_text_styles.dart`, checklist de pantallas y nombres de archivo PNG.

**Generar o refinar diseños con DeepSeek:** [`DEEPSEEK_DESIGN_BRIEF.md`](DEEPSEEK_DESIGN_BRIEF.md) — prompts por pantalla + rutas a cada PNG de referencia en `MOBILE/` y `WEB/`.

**Navegación en pantallas 04–07:** `CashShiftPage` es ruta independiente (`Get.toNamed`) — **sin** bottom navbar (móvil) **ni** NavigationRail (web). Los PNG Stitch que muestran esos controles son referencia de marca; no implementarlos en cierre de caja. Ver [`CustomScaffold`](../../lib/core/widgets/content/custom_scaffold.dart).

## Pantallas sin mockup Stitch (implementar en código)

| # | Implementación |
|---|----------------|
| 01 Panel cuentas | Ya existe [`FinancialAccountsSection`](../../lib/modules/financial/pages/financial_accounts_section.dart): añadir badge «Caja mayor», editar en `AccountChip`, chip «Cierre de caja». |
| 13 Bloqueo ventas | Sin diseño: `CustomSnackbar` + `CustomAlertDialog` al vender sin turno o con turno vencido del día anterior. |
| 14 Recordatorio web | Banner en [`InventoryPage`](../../lib/modules/inventory/pages/inventory_page.dart) bajo `FinancialAccountsSection`; si turno vencido, banner crítico con CTA a cierre. |

## Pasos rápidos

1. Genera en Stitch con los prompts de corrección (paleta `#153998`, sin sidebar inventado).
2. Exporta cada pantalla desde Stitch (cualquier nombre de archivo).
3. **Suelta todas las imágenes** en [`_incoming/MOBILE/`](_incoming/MOBILE/) o [`_incoming/WEB/`](_incoming/WEB/) — ver [`_incoming/README.md`](_incoming/README.md).
4. En Cursor: *«Ordena las imágenes de `docs/stitch_cash_shift/_incoming/`»* — se renombran (`01_…`, `02_…`) y se mueven a `MOBILE/` o `WEB/`.
5. (Opcional) Exporta HTML de Stitch como `NN_nombre.code.html` junto al PNG final.
6. Marca `[x]` en el checklist del `DESIGN.md` correspondiente.

## ¿Cursor se conecta a Stitch?

**No.** No hay integración directa. Canales que sí funcionan:

- PNG/HTML en estas carpetas
- Imágenes pegadas en el chat
- Figma (solo si importas desde Stitch y usas el MCP de Figma)

## Plan de producto

Alcance funcional: [`.cursor/plans/cierre_caja_diario_aa455f07.plan.md`](../../.cursor/plans/cierre_caja_diario_aa455f07.plan.md).

## Orden sugerido de exportación

1. `07` turno abierto (mobile + web)
2. `09` arqueo paso 2 (mobile sheet + web modal)
3. `01` panel cuentas
4. `05` + `06` caja cerrada + abrir
5. `08` + `10` wizard pasos 1 y 3 (web obligatorio en 08–10)
6. `02`–`03` diálogos cuenta
7. `11`–`12` éxito + Reporte Z
8. `13`–`14` bloqueos y banner web

## Referencia previa en el repo

Patrón Stitch usado en fiados: [`docs/sem_to_sem_docs/MOBILE/stitch_pos_debtor_dashboard/`](../sem_to_sem_docs/MOBILE/stitch_pos_debtor_dashboard/) (`DESIGN.md` + `screen.png` + `code.html`).
