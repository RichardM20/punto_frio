# Módulo «Semana a semana» (`week_summary/`)

Documentación de producto y de implementación del resumen operativo y de la **disposición mensual** de la ganancia sugerida del dueño. Normas técnicas generales: [`ARCHITECTURE.md`](ARCHITECTURE.md). Contexto y backlog global: [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md). Roadmap de diseño original: [`sem_to_sem_docs/ROADMAP_SEMANA_SEMANA.md`](sem_to_sem_docs/ROADMAP_SEMANA_SEMANA.md).

**Guía para el usuario final (no técnica):** [`GUIA_USO_APP.txt`](GUIA_USO_APP.txt), sección **3.4.1**.

---

## Objetivo de producto

Una pantalla que, con el **mismo tipo de filtro de periodo** que historial de ventas/compras (**Día / Semana / Mes**, rango con fin exclusivo vía `PeriodSelector`), concentra KPIs de:

- ingresos por ventas en el periodo;
- obligaciones y cartera (snapshot donde aplica);
- rentabilidad aproximada (CMV con costo **vigente** del catálogo, márgenes, gastos operativos del periodo);
- **reparto sugerido** **75 %** reinversión / **25 %** ganancia neta del dueño sobre el margen neto repartible (constantes en `week_summary_math.dart`: `kWeekSummaryReinversionSharePercent`, `kWeekSummaryOwnerSharePercent`);
- acciones **Recaudar** y **Reinvertir** cuando el filtro es **mes completo**, más **historial** de retiros y decisiones.

No sustituye contabilidad ni asesoría fiscal; los textos de la UI lo recalcan.

---

## Entrada y rutas

| Destino | Ruta (`Routes`) | Origen habitual |
|--------|-----------------|-----------------|
| Resumen principal | `WEEK_SUMMARY` | **Inventario** → accesos rápidos → **Semana a semana** (`InventoryQuickActionsSection`) |
| Historial de disposiciones | `OWNER_PROFIT_DISPOSITION_HISTORY` | Icono de historial en el `AppBar` de «Semana a semana» (y enlaces desde la tarjeta de disposición) |

Bindings: `WeekSummaryBinding`, `OwnerProfitDispositionHistoryBinding` en `lib/core/bindings.dart`.

---

## Comportamiento de UI (implementado)

### Pantalla principal (`WeekSummaryPage`)

- **`CustomScrollView`** con **slivers**:
  - **Cabecera fija (pinned):** selector de periodo (`PeriodSelector`: pastillas Día / Semana / Mes + navegación de rango; en **Día** se puede abrir calendario al tocar el rango). Debajo, si hay datos y se está recargando, **barra de progreso** lineal.
  - **Texto informativo** (porcentajes sobre ventas del periodo vs snapshot): **hace scroll** y puede desaparecer al bajar.
  - **Segunda cabecera fija y colapsable:** título **«Resumen»** — al continuar el scroll se **compacta** tipográficamente (`WeekSummaryResumenCollapsingHeaderDelegate` en `widgets/week_summary_sliver_headers.dart`).
  - **Cuerpo:** `RefreshIndicator` + tarjetas (`WeekSummaryBody`); carga inicial sin snapshot muestra indicador centrado manteniendo la cabecera visible.
- **`ResponsivePageWidth`** envuelve el scroll (mismo patrón que otras pantallas).

### Contenido del resumen (`WeekSummaryBody`)

Orden aproximado de bloques (copys en español en widgets):

1. **Cuánto vendí** — suma de totales finales de ventas en el periodo.
2. **Cuánto debo** — snapshot: deuda a proveedores (no filtrada por periodo); % contextual sobre ventas del periodo si aplica.
3. **Cuándo / cuánto me deben** — snapshot: fiados abiertos con saldo; **total = suma de todos** los saldos; en pantalla hasta **3** filas **más antiguas primero**; si hay más, hoja con lista completa y acceso **Ver deudores** → `Routes.DEBTS`.
4. **Cuánto dinero tengo** — snapshot: suma de saldos en cuentas activas.
5. Bloque **Rentabilidad del periodo** — CMV (costo según **producto actual**), margen bruto, gastos operativos del rango, margen neto.
6. Bloque **Reparto sugerido** — **75 %** inversión sugerida, **25 %** ganancia del dueño sugerida (enteros + residuo; ver `lib/data/services/week_summary/week_summary_math.dart`); disclaimers.
7. Tarjeta **Disposición del dueño** (`WeekSummaryOwnerProfitDispositionCard`) — visible cuando el filtro es **Mes** y aplica la sección mensual: estado del mes (`OwnerProfitDispositionStatus`), **Recaudar**, **Reinvertir**, enlace a historial.

### Recaudar (`record_owner_profit_withdrawal_sheet`)

- Débito en **cuenta financiera** elegida + documento en colección `owner_profit_withdrawals`.
- Formulario: monto (orientado al sugerido), cuenta, nota, nombre quien registra.
- Id de documento determinístico por usuario + **`calendar_month_key`** (`YYYY-MM`).

### Reinvertir

- Confirmación (**no** mueve saldo); escribe en `owner_profit_reinvest_decisions` con la misma clave de id.
- **Exclusión mutua** con Recaudar por mes: transacción y reglas impiden segundo movimiento contradictorio.

### Historial (`OwnerProfitDispositionHistoryPage`)

- **`StatefulWidget`** con **pestañas manuales** (dos segmentos: **Retiros** / **Reinversiones**), sin `TabBar` de Material, para control de estilo edge-to-edge en el `AppBar`.
- Contenido: `IndexedStack` + listas con `RefreshIndicator`; vacíos con mensaje orientativo.
- Listas: `OwnerProfitWithdrawalCard`, `OwnerProfitReinvestCard`.

---

## Capas de datos

```
WeekSummaryController → WeekSummaryRepository → WeekSummaryComposer + servicios de ventas, gastos, deudas, proveedores, inventario según snapshot
                      → FinancialRepository    → FinancialFirestoreService (disposiciones, cuentas)
```

- Composición del snapshot: **`WeekSummaryComposer`** (`lib/data/services/week_summary/week_summary_composer.dart`); matemática pura: **`week_summary_math.dart`** (misma carpeta); repositorio: **`WeekSummaryRepository`** (`lib/data/repositories/week_summary/week_summary_repository.dart`).
- **`WeekSummarySnapshot`**: DTO mostrado en UI (montos COP, filas preview de deudas, etc.).
- Mes civil para disposición: helpers en `lib/core/utils/periods/owner_profit_calendar_month_utils.dart` (alineados a `PeriodFilter.month`).

**Regla:** sin Firebase en controllers; errores vía `FailureMapper` / `CustomSnackbar`.

---

## Firestore

| Colección | Uso |
|-----------|-----|
| `owner_profit_withdrawals` | Retiros (Recaudar); débito de cuenta en la misma transacción |
| `owner_profit_reinvest_decisions` | Decisión de reinversión (sin débito) |

Nombres efectivos: `collectionNameOwnerProfitWithdrawals`, `collectionNameOwnerProfitReinvestDecisions` en `firebase_service.dart` (prefijo `pruebas_` en flavor **developer**).

**Reglas e índices:** [`firestore_rules_owner_profit_disposition.md`](firestore_rules_owner_profit_disposition.md). Las queries de historial usan `user_id` + `orderBy('created_at', descending: true)`; puede exigirse índice compuesto en consola.

---

## Tests automatizados

| Archivo | Enfoque |
|---------|---------|
| `test/week_summary_math_and_composer_test.dart` | Matemática de reparto, porcentajes, composición del snapshot con datos fake |
| `test/owner_profit_disposition_fake_firestore_test.dart` | Transacciones / exclusión mutua / reglas de negocio con `fake_cloud_firestore` |

---

## Archivos principales del módulo (`lib/modules/week_summary/`)

| Pieza | Archivos |
|-------|----------|
| Páginas | `pages/week_summary_page.dart`, `pages/owner_profit_disposition_history_page.dart` |
| Controladores | `controllers/week_summary_controller.dart`, `controllers/record_owner_profit_withdrawal_controller.dart`, `controllers/owner_profit_disposition_history_controller.dart` |
| Cuerpo / KPIs | `widgets/week_summary_body.dart`, `week_summary_kpi_card.dart`, `week_summary_section_title.dart` |
| Fiados en resumen | `widgets/week_summary_me_deben_section.dart`, `week_summary_me_deben_debtors_list.dart`, `week_summary_me_deben_debtors_sheet.dart` |
| Disposición | `widgets/week_summary_owner_profit_disposition_card.dart`, `owner_profit_*_card.dart`, `record_owner_profit_withdrawal_sheet.dart` |
| Slivers cabecera | `widgets/week_summary_sliver_headers.dart` |
| Barrel | `week_summary.dart` |

Repositorio / servicios financieros: `lib/data/repositories/financial/financial_repository.dart`, `lib/data/services/financial/financial_firestore_service.dart`. Modelos: `lib/data/models/financial/owner_profit_*.dart`, `owner_profit_disposition_status.dart`, etc.

---

## Reparto sugerido (porcentajes vigentes)

Definidos en **`lib/data/services/week_summary/week_summary_math.dart`**:

| Constante | Valor | Uso |
|-----------|-------|-----|
| `kWeekSummaryOwnerSharePercent` | **25** | Ganancia neta dueño sugerida: `(base × 25) ~/ 100` |
| `kWeekSummaryReinversionSharePercent` | **75** | Inversión sugerida: `base − ganancia_dueño` (el resto absorbe el residuo entero) |

`base = max(0, margen_neto_cop)` del periodo filtrado. Función: `repartoSugeridoFromMargenNeto`. Al cambiar estos valores, actualizar también textos en `week_summary_body.dart`, tests en `test/week_summary_math_and_composer_test.dart` y esta documentación.

---

## Limitaciones y evolutivos (referencia)

- **CMV** y márgenes usan **costo unitario actual** del producto, no costo histórico al momento de cada venta (documentado en UI).
- **Recaudar / Reinvertir** solo con **Mes** seleccionado en el selector.
- **Anulación** de retiros o de decisiones de reinversión, proporciones editables, topes por liquidez: fuera del MVP; ver roadmap en `ROADMAP_SEMANA_SEMANA.md`.

---

## Cierre de módulo (checklist)

Alineado a [`ARCHITECTURE.md`](ARCHITECTURE.md) — sección *Módulo `week_summary`*: tests en verde, reglas/índices alineados con el doc, sin Firebase en controllers, `.toCOP` en montos de UI.
