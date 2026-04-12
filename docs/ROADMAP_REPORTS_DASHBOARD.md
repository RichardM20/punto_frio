# Roadmap: pantalla de reportes / dashboard (ventas, compras, utilidad)

**Objetivo:** una vista de negocio que permita comparar **ventas** y **compras** por **día, semana y mes**, con totales claros y, cuando sea posible, una **estimación de ganancia bruta**, sin romper la arquitectura **Controller → Repository → Service**.

**Referencia:** [`ARCHITECTURE.md`](ARCHITECTURE.md), [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md).

---

## ¿Se puede hacer con lo que ya hay?

**Sí, en gran parte.**

| Métrica | Viabilidad con el estado actual | Nota |
|--------|----------------------------------|------|
| Total **vendido** (COP) en un rango | Alta | Documentos `sales` con `total` / `total_final` + `date`. |
| Total **comprado** (COP) en un rango | Alta | Documentos `purchases` con `total_cost` + `date`. |
| Conteo de operaciones / ticket medio | Alta | Derivado de cantidad de docs y totales. |
| Desglose **efectivo vs banco** (aprox.) | Media–alta | Padre: `payment_mode`, primer tramo legacy; tramos completos en subcolección `payment_splits` (requiere lectura extra solo si se quiere precisión por tramo en informes). |
| **Ganancia / margen bruto histórico** | Media (con matices) | Cada línea de venta (`details`) tiene `subtotal` y `units_deducted`, pero **no** guarda hoy el **costo unitario al momento de la venta**. Opciones: (A) estimar con **costo actual** del producto × unidades vendidas; (B) evolución: persistir `cost_cop` o `cost_total_cop` por línea al guardar la venta (recomendado a medio plazo para informes auditables). |

El roadmap asume **primero** totales vendido/comprado y comparativas por periodo; **ganancia** como fase explícita con decisión de producto entre estimación vs snapshot de costo.

---

## Fase 0 — Alcance de producto y definiciones

| # | Tarea | Detalle |
|---|--------|---------|
| 0.1 | Periodos | Definir en UI: **día** (calendario), **semana** (inicio lunes o domingo, documentar), **mes** (mes calendario). Zona horaria: **local** del dispositivo, coherente con filtros de historial existentes. |
| 0.2 | KPIs v1 | Mínimo: `totalVentasCOP`, `totalComprasCOP`, `numVentas`, `numCompras`, `balanceSimple = totalVentas - totalCompras` (flujo de caja aproximado, no es utilidad contable). |
| 0.3 | KPIs v2 (ganancia) | Definir: **margen bruto estimado** = suma de `(subtotal_línea - costo_referencia × unidades)` usando `costPerBoxCOP` / 24 × `units_deducted` del detalle, **o** migración a costo en línea. Documentar limitación: cambios de costo en catálogo alteran el pasado si solo se usa costo actual. |
| 0.4 | Límites de datos | Acordar tope de documentos por consulta (p. ej. un mes de operación intensa); si se supera, planificar paginación o agregados server-side (Fase 5). |

**Criterio de hecho:** lista de métricas priorizadas y texto de ayuda en UI que explique qué significa cada cifra.

---

## Fase 1 — Consultas Firestore por rango de fechas

| # | Tarea | Detalle |
|---|--------|---------|
| 1.1 | Ventas por rango | En `SalesFirestoreService`: método p. ej. `getSalesInRange(DateTime start, DateTime end)` con `where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))`, `where('date', isLessThan: Timestamp.fromDate(endExclusive))`, `orderBy('date')`. Mismo patrón mental que el filtro por día actual, pero con **rango**. |
| 1.2 | Compras por rango | Igual en `PurchaseFirestoreService` sobre `purchases` / `total_cost` / `date`. |
| 1.3 | Índices | Si Firestore exige índice compuesto (`date` + `orderBy`), crearlo en consola; documentar en comentario del servicio o en este roadmap. |
| 1.4 | Semana / mes | En repositorio o controller: calcular `start`/`endExclusive` para semana y mes a partir del picker, y delegar en los métodos de rango (sin duplicar query en UI). |

**Criterio de hecho:** lectura real en emulador/producción para una semana conocida; resultados alineados con suma manual de pocos documentos de prueba.

---

## Fase 2 — Modelos de agregación (solo lectura)

| # | Tarea | Detalle |
|---|--------|---------|
| 2.1 | DTO de bucket | P. ej. `PeriodSummary` o `DashboardMetrics`: totales COP, conteos, fechas del rango, opcional `estimatedGrossProfitCOP`. Inmutable, `///` en campos. |
| 2.2 | Composición | Función pura `aggregateSales(List<SaleModel>)` / `aggregatePurchases(List<PurchaseModel>)` en `lib/data/models/` o helper en repositorio — preferir **testeable** sin Firebase. |
| 2.3 | (Opcional v2) Detalle para margen | Si se implementa estimación: método que reciba ventas + mapa `productId → costo unitario actual` y lista de detalles (requiere `getSaleDetails` por venta o query batch — evaluar coste de lecturas; ver Fase 5). |

**Criterio de hecho:** tests unitarios de agregación con listas en memoria.

---

## Fase 3 — Repositorio

| # | Tarea | Detalle |
|---|--------|---------|
| 3.1 | `SalesRepository` | `Future<List<SaleModel>> getSalesInRange(...)` → servicio Fase 1 + `SaleModel.fromFirestore`. |
| 3.2 | `PurchaseRepository` | `Future<List<PurchaseModel>> getPurchasesInRange(...)`. |
| 3.3 | Orquestación dashboard | `ReportsRepository` o métodos en repos existentes que devuelvan `PeriodSummary` para un rango dado (composición de ventas + compras). Sin lógica de presentación. |

**Criterio de hecho:** controller puede obtener métricas de un mes sin llamar a Firestore directamente.

---

## Fase 4 — Módulo UI `reports` o `dashboard`

| # | Tarea | Detalle |
|---|--------|---------|
| 4.1 | Estructura | `lib/modules/reports/` (o `dashboard/`): `pages/`, `controllers/`, `widgets/`, barrel `reports.dart`, binding en `InventoryBinding` o binding dedicado según [`ARCHITECTURE.md`](ARCHITECTURE.md). |
| 4.2 | Controller | `ReportsController`: `Rx<PeriodKind>`, `Rx<DateTime> anchorDate` o rango explícito; `loadMetrics()` async; manejo de error vía `FailureMapper` + snackbar (mismo patrón que historial). |
| 4.3 | Selector de periodo | Segmentado **Día | Semana | Mes** + selector de fecha (reutilizar idea de `pickCalendarDayForFilter` o variante de rango). |
| 4.4 | Presentación | Tarjetas KPI (vendido, comprado, nº operaciones, diferencia); opcional **gráfico de barras** semanal/mensual (paquete tipo `fl_chart` o columnas simples en v1). |
| 4.5 | Navegación | Entrada desde `HomePage` / rail: nuevo destino **Reportes** (sustituir placeholder de Deudas o añadir quinto ítem — decisión de producto). |
| 4.6 | Web | Respetar `LayoutService.maxContentWidth` y scroll; evitar tablas anchas sin constraints. |

**Criterio de hecho:** pantalla usable en móvil y web con los KPIs v1; refresh manual o al cambiar periodo.

---

## Fase 5 — Evolución (escala y precisión)

| # | Tarea | Detalle |
|---|--------|---------|
| 5.1 | Agregados server-side | Cloud Functions programadas o triggers que escriban `daily_stats/{yyyy-mm-dd}` con totales precomputados si el volumen de lecturas en cliente es alto. |
| 5.2 | Costo en línea de venta | Extender escritura de `saveSale` / detalle en Firestore con `unit_cost_cop` o `line_cost_total_cop` al momento de la venta para **margen histórico fiable**. |
| 5.3 | Informes por método de pago | Agregar consulta o agregado que use subcolección `payment_splits` (sumas por `payment_method`) por periodo; cuidado con docs legacy (array en padre). |
| 5.4 | Exportación | CSV/PDF (backlog ya mencionado en `PROJECT_CONTEXT.md`). |

---

## Orden recomendado de implementación en código

1. **Fase 1** (servicios + índices) → 2. **Fase 2** (agregación pura) → 3. **Fase 3** (repos) → 4. **Fase 0** acotada (KPIs v1 en UI copy) + **Fase 4** (UI mínima).  
5. **Fase 0.3 / 2.3 / 5.2** cuando el negocio exija utilidad auditada.  
6. **Fase 5** según volumen y rendimiento.

---

## Dependencias del trabajo previo (ya alineado con este roadmap)

- Filtro por **día** en historial (`getSales` / `getPurchases` con `onDate`) como base mental para queries por rango.
- **`date`** en documentos padre de venta/compra para agrupar sin leer subcolecciones de líneas para totales globales.
- **`payment_splits`** en subcolección + fallback en modelos: útil para informes de **mix** en fases posteriores.
- **`SaleDetailModel`** con `units_deducted` y `subtotal`: base para cálculo de margen cuando exista política de costo.

---

**Última revisión:** 11 de abril de 2026.
