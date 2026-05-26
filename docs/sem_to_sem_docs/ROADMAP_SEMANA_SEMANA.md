# Roadmap: modulo «Semana a semana» (resumen operativo)

> **Estado (MVP):** fases 1–5 **implementadas** en código (mayo 2026). Detalle de producto e ingeniería: [`../MODULE_WEEK_SUMMARY.md`](../MODULE_WEEK_SUMMARY.md). Uso para el negocio: [`../GUIA_USO_APP.txt`](../GUIA_USO_APP.txt) (§ 3.4.1). Este documento conserva el diseño y definiciones de KPIs; las desviaciones menores de UI quedan descritas en el doc del módulo.
>
> **Reparto vigente (código):** **75 %** inversión / **25 %** dueño — `kWeekSummaryReinversionSharePercent` / `kWeekSummaryOwnerSharePercent` en `lib/data/services/week_summary/week_summary_math.dart` (antes 40/60 en el diseño Stitch inicial).

## Objetivo de producto

Una sola pantalla que, con el **mismo filtro de periodo** que historial de ventas/compras (`PeriodSelector` en `lib/core/widgets/filters/period_selector.dart`: Día / Semana / Mes, rango con **fin exclusivo** vía `onPeriodChanged`), responda en lenguaje natural:

1. **Cuanto vendi** — ingresos por ventas registradas en el periodo.
2. **Cuanto debo** — obligaciones reconocidas hacia terceros (principalmente proveedores).
3. **Cuando me deben** — visibilidad de cartera por cobrar (fiados / clientes).
4. **Cuanto dinero tengo** — liquidez en cuentas financieras activas.
5. **Costo total de las ventas (CMV del periodo)** — costo de la mercancia asociada a lo vendido en el rango (ver definicion abajo).
6. **Margen bruto del periodo** — `ventas − CMV` (antes de gastos operativos).
7. **Gastos operativos del periodo** — suma de gastos registrados en el modulo `operational_expenses/` con `expense_date` en el mismo rango que el filtro (misma convencion `[inicio, fin)` que ventas y que `OperationalExpenseRepository.getOperationalExpenses`).
8. **Margen neto del periodo** — `margen_bruto − gastos_operativos`, alineado a **utilidad neta operativa** del negocio en ese intervalo (sin incluir aqui compras de inventario ni otros rubros fuera del modulo de gastos).
9. **Plata sugerida para inversion en el negocio** — **75 %** de la utilidad neta repartible del periodo (ver *Reparto sugerido: inversion vs dueño*).
10. **Plata sugerida como ganancia neta para el dueño** — **25 %** del margen neto repartible del **mes** mostrado (`PeriodFilter.month`); complementa el **75 %** de reinversión (punto 9); por cada **`calendar_month_key`** (`YYYY-MM` del mes en pantalla) el dueño elige **como maximo una** de: **«Recaudar»** (debito en cuenta) **o** **«Reinvertir ganancias»** (decision sin debito que **bloquea** Recaudar ese mes); meses **anteriores** permiten Recaudar si aun no hubo retiro ni decision de reinversion; **historial** de retiros y de decisiones; no es asesoria fiscal.

**Porcentajes en UI:** toda metrica de rentabilidad del periodo (CMV, margen bruto, gastos, margen neto) se muestra en **COP** y en **% sobre las ventas del periodo** con un denominador unico (ver seccion *Regla de porcentajes*). Las tarjetas **9** y **10** usan el mismo `% sobre ventas` cuando aplique y, si `margen_neto > 0`, un texto tipo **«X % del margen neto del periodo»** alineado a la regla de reparto. Opcionalmente, KPIs snapshot (debo / me deben / dinero tengo) pueden mostrar el mismo % contextual cuando `ventas > 0`.

**Nombre sugerido en UI:** «Semana a semana» (el periodo por defecto puede seguir siendo «Semana» como en el selector; el modulo cubre los tres granos).

**Alineacion tecnica:** `Controller → Repository → Service` (ver `docs/ARCHITECTURE.md`); sin Firebase en controllers; montos con `.toCOP`; reutilizar `PeriodSelector` y la convencion `[startInclusive, endExclusive)` ya usada en `HistoryController` / `PurchaseHistoryController`.

**UI (sin graficos):** el MVP es **selector de periodo**, **tarjetas KPI** (COP + porcentajes en texto), **modales / hojas** para flujos puntuales (p. ej. recaudo de ganancia del dueño), **subtitulos / tooltips** y **listas** donde aplique (p. ej. deudores). **No** se incluyen graficos de ningun tipo (barras, lineas, areas, tortas, sparklines) ni librerias de charting; cualquier visualizacion avanzada queda fuera de alcance y puede vivir en el dashboard futuro (`ROADMAP_REPORTS_DASHBOARD.md`).

**Implementacion de UI:** el modulo se construye **solo en Flutter/Dart** (widgets de la app). Nada de HTML o Tailwind en runtime.

### Shell y navegacion (alineacion con la app actual)

- **Es una pantalla mas del flujo Inventario**, al mismo nivel que **Deudores**, **Proveedores** y **Gastos operativos**: `Get.toNamed` desde **`InventoryQuickActionsSection`** (u otro acceso que se acuerde en PR), **sin** barra de navegacion inferior propia, **sin** marco tipo «Quick Sale» ni cabecera web que no exista en Flutter.
- **Patron de pagina:** el mismo que modulos ya hechos — p. ej. **`OperationalExpensesPage`**: `Scaffold` + **`AppBar`** con **volver** (`Get.back`), **titulo** de pantalla, cuerpo con **`ResponsivePageWidth`**, luego **`PeriodSelector`** y el contenido. No copiar de Stitch: menú hamburguesa inventado, borde azul alrededor del AppBar, bottom bar «Register / Orders / Inventory / Settings», ni iconos de historial/busqueda en AppBar salvo que **otras pantallas equivalentes** del proyecto ya lo hagan asi.
- **Tema y tipografia:** prevalece el **tema global** del proyecto (`ThemeData`, componentes en `lib/core/widgets/`). Los tokens Manrope/Inter de los `DESIGN.md` de Stitch son **referencia opcional**, no obligatorios si chocan con lo ya publicado.

### Referencias de diseño (Stitch → Flutter)

Los exports en **`docs/sem_to_sem_docs/`** sirven para **orden de KPIs**, **copys en español**, **estados de botones** (p. ej. deshabilitar Recaudar en vista Semana) e **ideas de tarjetas internas**. **No** definen el chrome de la aplicacion.

| Artefacto | Uso |
|-----------|-----|
| **`DESIGN.md`** (Stitch) | Referencia secundaria de color/radio; si difiere del tema de la app, **gana la app**. |
| **`code.html`** | Contenido y jerarquia **dentro** del scroll (tarjetas, textos, CTAs); ignorar header/footer ficticios del mock. |
| **`screen.png`** | Revision de contenido; no como plantilla de AppBar ni nav inferior. |

**Reglas al portar a Flutter:** no WebView con HTML; reutilizar patrones del repo (`ResponsivePageWidth`, `LayoutService`, `PrimaryButton` / `OutlinedPrimaryButton`, `PriceInputField`, `CustomAlertDialog`, `PeriodSelector`; ver `.cursor/rules/ui-custom-widgets-reuse.mdc`).

**Prioridad si hay conflicto:** 1) **Pantallas existentes** del mismo tipo (Gastos, Proveedores, Deudas). 2) **Este roadmap** (KPIs, reparto **75/25** inversión/dueño, sin graficos). 3) Mockups Stitch solo para detalle de contenido.

**Rutas utiles dentro de `sem_to_sem_docs/`** (solo bloque interior / modales / historial):

- Contenido principal (KPIs, reparto, aviso mes completo, CTAs): `MOBILE/stitch_pos_debtor_dashboard/`.
- Modal / sheet **Recaudar ganancia del dueño**: `MOBILE/stitch_pos_debtor_dashboard (2)/`.
- **Historial de disposiciones** (pestañas Retiros / Reinversiones): `WEB/stitch_pos_debtor_dashboard 2/`.

---

## Regla de porcentajes (denominador unificado)

- **Denominador principal:** `total_ventas_periodo` (misma base que el KPI «Cuanto vendi», punto 1). Solo calcular porcentajes cuando `total_ventas_periodo > 0`; si es cero, mostrar **«—»** / **«N/A»** y no dividir.
- **Sobre ventas (obligatorio en bloque rentabilidad):**
  - `%_cmv = 100 × CMV / total_ventas`
  - `%_margen_bruto = 100 × margen_bruto / total_ventas` (equivale a `100 − %_cmv` si CMV y ventas estan perfectamente alineados; con descuentos en venta puede diferir ligeramente segun si el numerador usa `total_final` neto de descuentos — mantener una sola definicion en codigo y documentarla en `///`).
  - `%_gastos = 100 × gastos_operativos / total_ventas`
  - `%_margen_neto = 100 × margen_neto / total_ventas`
  - `%_inversion_sugerida = 100 × inversion_sugerida_cop / total_ventas` (mismo denominador; si `total_ventas == 0`, N/A).
  - `%_ganancia_dueño_sugerida = 100 × ganancia_dueño_sugerida_cop / total_ventas`
- **Sobre margen neto repartible (tarjetas 9 y 10):** cuando `base_reparto_cop > 0`, mostrar el **porcentaje real** de cada monto respecto al margen neto repartible (debe quedar **~75 %** inversion y **~25 %** dueño, salvo **un peso** de residuo por division entera: calcular primero el dueño al **25 %** y el resto a inversion). Texto fijo en UI opcional: **«75 % / 25 % del margen neto (sugerido)»**. Si `base_reparto_cop == 0`, omitir o «0 % del margen neto (sin base)».
- **Margen neto negativo:** permitir porcentaje negativo o mostrar valor absoluto con prefijo «−» segun convencion del proyecto; no ocultar si los gastos superan al margen bruto.
- **KPIs snapshot (opcional):** «Cuanto debo», «Te deben», «Dinero en cuentas» pueden añadir `100 × monto / total_ventas` como **contexto** («equivale al X % de lo vendido en el periodo») solo cuando `total_ventas > 0`; rotular que no son «margenes», son ratios de cobertura.

---

## Reparto sugerido: inversion en el negocio vs ganancia del dueño (tarjetas 9 y 10)

- **Objetivo de producto:** dar dos cifras **accionables y legibles** que el dueño use como guia («cuanto podria volcar a comprar stock / activos» vs «cuanto podria destinarme»), sin confundirlas con saldo en banco ni con obligaciones con proveedores.
- **Base de calculo (MVP):** `base_reparto_cop = max(0, margen_neto_cop)` del **mismo periodo** que el filtro (punto 8). Si `margen_neto_cop ≤ 0`, ambas tarjetas muestran **0 COP** y copy de ayuda (p. ej. «periodo sin margen neto positivo; no hay reparto sugerido»).
- **Regla fija MVP (75 / 25):** sobre `base_reparto_cop`, constantes en codigo **`kWeekSummaryReinversionSharePercent = 75`** y **`kWeekSummaryOwnerSharePercent = 25`** (`lib/data/services/week_summary/week_summary_math.dart`; deben sumar 100).
  1. `ganancia_dueño_sugerida_cop = (base_reparto_cop * kWeekSummaryOwnerSharePercent) ~/ 100` (division entera).
  2. `inversion_sugerida_cop = base_reparto_cop − ganancia_dueño_sugerida_cop` (el resto va a inversion; absorbe el residuo de pesos para que la suma sea **exacta** con `base_reparto`).
- **UI:** en tarjetas 9 y 10, rotular explicitamente **«75 % reinversion / 25 % dueño»** (sugerido del margen neto repartible).
- **Etiquetas UI recomendadas:** titulos tipo **«Para inversion (negocio) — sugerido (75 %)»** y **«Ganancia neta dueño — sugerido (25 %)»**; pie o tooltip obligatorio: **no es asesoria contable/fiscal**; la cifra **no** valida que exista efectivo disponible ni que no haya que pagar proveedores primero.
- **Evolutivo:** proporciones editables en **Ajustes** (deben sumar 100); **tope de seguridad** opcional al dueño **`kOwnerMaxPercent = 65`** (`ganancia_dueño = min(owner_raw, tope_dueño)`) si en producto se desea limitar subidas del % del dueño; segundo tope **por liquidez** (`min(base_reparto, max(0, liquidez_libre))`); reservas fijas COP antes del reparto.

---

## Definicion de cada KPI (contrato de datos)

### 1) Cuanto vendi

- **Definicion operativa (MVP):** suma de `total_final` (o `total` si aplica el mismo criterio que el banner de historial) de documentos en `sales` con `date` en **[inicio, fin)**.
- **UI:** en cabecera del bloque rentabilidad, subtitulo claro de que los **%** del bloque son **sobre ventas del periodo** (denominador del punto 1).
- **Nota de negocio:** los fiados **no** generan fila en `sales` hasta liquidacion; el valor fiado del periodo puede mostrarse como **metrica secundaria** (suma de `total_amount_cop` de deudas `open` creadas en el rango) si el negocio lo pide; no mezclar sin etiquetar en la misma tarjeta que «ventas de caja».
- **Fuente:** reutilizar `SalesRepository.getSales(startInclusive, endExclusive)` o agregar metodo de solo agregado si conviene evitar traer listas completas.

### 2) Cuanto debo

- **Definicion recomendada (MVP):** **snapshot actual** — suma de `outstanding_debt_cop` de proveedores activos del usuario (`suppliers`), alineado con la pantalla de proveedores. No depende del periodo salvo que se quiera una segunda fila «deuda nueva en el periodo».
- **Evolutivo:** desglose por proveedor o fila «compromisos del periodo» (movimientos `new_debt` en `balance_movements` con `movement_date` en rango).

### 3) Cuando me deben

- **Hoy en modelo:** `DebtModel` no tiene fecha de pago prometida; hay `createdAt`, `remainingAmountCop`, `status`.
- **MVP sin cambio de esquema:** texto tipo **«te deben X COP»** (suma de saldos abiertos, igual que `DebtsPage`) + lista corta **por antiguedad** (fiado abierto mas antiguo primero) usando `createdAt` del fiado / grupo (`DebtorDebtGroup`).
- **Copys honestos:** si no hay fecha pactada, no prometer «vence el»; usar «desde [fecha]» o «hace N dias».
- **Evolutivo:** campo opcional `promised_pay_at` en deuda (Firestore + reglas + formulario) para responder literal «cuando».

### 4) Cuanto dinero tengo

- **MVP:** suma de `current_balance` de cuentas `financial_accounts` con `is_active == true` (mismo criterio que panel de inventario). Es **estado al momento de la lectura**, no «saldo al cierre del dia X» (eso requeriria historial de saldos o ledger unificado — ver backlog en `PROJECT_CONTEXT.md`).
- **Opcional en la misma pantalla:** mini desglose efectivo vs banco usando `account_type`.

### 5) Costo total de las ventas (CMV del periodo)

- **Definicion operativa (MVP):** para cada venta en el rango, sumar sobre las lineas en subcoleccion `details` (`SaleDetailModel`: `units_deducted`, `product_id`) el costo estimado `units_deducted × costo_unitario`, donde el **costo unitario** se obtiene del **producto actual** en inventario: `ProductModel.costPerUnitFromBox` (derivado de `costPerBoxCOP` y `effectiveUnitsPerBox`), alineado con `docs/ROADMAP_REPORTS_DASHBOARD.md` (CMV por costo vigente al calcular).
- **Limitacion:** hoy el detalle de venta **no persiste** el costo unitario al momento de la venta; si el `costPerBoxCOP` del producto cambio despues (p. ej. tras una compra con promedio ponderado), el CMV mostrado **se recalcula con el costo actual**, no con el historico. Rotular en UI algo como «Costo segun costo actual del producto» o tooltips de ayuda.
- **Fuente:** ventas en rango + lectura de `details` por venta (o batch) + mapa `productId → ProductModel` desde el mismo stream/listado que ya usa inventario o una lectura acotada por ids unicos del periodo.
- **Evolutivo alineado al dashboard ideal:** persistir en cada linea de venta el costo unitario (o total de costo de linea) al confirmar la venta, para CMV historico exacto.
- **UI:** COP + `%_cmv` sobre ventas del periodo.

### 6) Margen bruto del periodo

- **Definicion:** `margen_bruto_cop = total_ventas_periodo − cmv_periodo`, usando la misma base de **ingresos por ventas** que en (1) (`total_final` / criterio unificado con el banner) y el CMV definido en (5).
- **UI:** COP con `.toCOP` + `%` sobre ventas segun *Regla de porcentajes*.

### 7) Gastos operativos del periodo

- **Definicion:** suma de `OperationalExpenseModel.amountCop` de documentos `operational_expenses` con `status == active` y `expense_date` en **[inicio, fin)** — misma ventana que ventas. Reutilizar **`OperationalExpenseRepository.getOperationalExpenses`** (`startInclusive`, `endExclusive`).
- **Nota:** exclusion de gastos anulados (`voided`) u otros estados sigue la regla vigente del servicio Firestore del modulo; si en el futuro hay anulaciones con compensacion, alinear con `docs/ROADMAP_OPERATIONAL_EXPENSES.md`.
- **UI:** COP + `%_gastos` sobre ventas del periodo.

### 8) Margen neto del periodo

- **Definicion:** `margen_neto_cop = margen_bruto_cop − gastos_operativos_cop` (mismos periodos y mismas fuentes que (6) y (7)). Equivale a la **utilidad neta operativa** descrita en `docs/ROADMAP_REPORTS_DASHBOARD.md` (utilidad bruta menos gastos operativos), **sin** restar aqui otros conceptos (p. ej. impuestos, compras de mercancia ya reflejadas en CMV).
- **UI:** COP + `%_margen_neto` sobre ventas; si negativo, mostrar claro en UI y en porcentaje.
- **Descuentos en venta:** el `total_ventas_periodo` debe ser el mismo usado en (1) para que margen bruto/neto y porcentajes sean coherentes con lo que el usuario ve como «vendi».

### 9) Para inversion en el negocio (sugerido)

- **Definicion:** `inversion_sugerida_cop = base_reparto_cop − ganancia_dueño_sugerida_cop` con `ganancia_dueño_sugerida_cop` calculada primero al **25 %** de `base_reparto_cop` (ver *Reparto sugerido*); equivale a **~75 %** de `base_reparto` mas residuo entero.
- **UI:** tarjeta en subbloque **«Reparto sugerido»**; COP + `% sobre ventas` + **% real del margen neto repartible** (~75 %); tooltip/pie de disclaimer.

### 10) Ganancia neta para el dueño (sugerido)

- **Definicion:** `ganancia_dueño_sugerida_cop = (base_reparto_cop * 25) ~/ 100` con `base_reparto_cop = max(0, margen_neto_cop)` (constante **25** = `kWeekSummaryOwnerSharePercent`; ver *Reparto sugerido*).
- **UI:** COP + `% sobre ventas` + **% real del margen neto** (~25 %); disclaimers; sin tope adicional en MVP (25 % ya es la regla fija).
- **Accion «Recaudar» (MVP):** boton (si `ganancia_dueño_sugerida_cop > 0`, **Mes** completo, mes sin retiro previo y **sin** decision **«Reinvertir»** para ese `calendar_month_key`); ver *Disposicion mensual de la ganancia del dueño*.
- **Accion «Reinvertir ganancias» (MVP):** segundo boton en la misma tarjeta (mismas condiciones de habilitacion base, pero **sin** retiro ya registrado para ese mes); confirma que la porcion sugerida de reinversion de **ese mes** queda como **reinversion declarada**; **no** debita cuenta; **deshabilita** «Recaudar» para ese mes de forma **definitiva en MVP**. Ver misma seccion.
- **Historial:** enlace a listados de **retiros** y de **decisiones de reinversion** (o pestañas en una sola pantalla).
- **Orden en pantalla:** tras margen neto (8), agrupar (9) + (10) como dupla **«Reparto sugerido del periodo»** (inversion luego dueño, o el orden visual que prefiera UX; el calculo sigue: primero dueño al **25 %**, inversion = resto).

---

## Disposicion mensual de la ganancia del dueño (viabilidad + Recaudar + Reinvertir)

### Viabilidad (respuesta corta)

- **Si, es viable** con el stack del proyecto (Firestore, transacciones, GetX, patrones de debito en `FinancialAccountTransactionHelpers`): son **reglas de negocio y persistencia**, no un bloqueo tecnico.
- **Recaudar en meses anteriores:** coherente si el `calendar_month_key` se deriva del **mes mostrado** en `PeriodSelector` (Mes). El servicio debe impedir doble retiro y respetar la **exclusion mutua** con «Reinvertir».
- **«Reinvertir ganancias» sin movimiento de caja:** en MVP es una **decision registrada** (compromiso de no retirar por esa via); **no mueve COP** entre cuentas. El negocio reinvierte en la practica con compras/inventario ya existentes o fuera de la app. Evolutivo: vincular a flujo concreto, montos, o anular decision.
- **Riesgo de producto:** el usuario puede pulsar «Reinvertir» por error; mitigar con **confirmacion** (`CustomAlertDialog`) y texto claro de que **no podra Recaudar** ese mes despues (MVP sin deshacer).

### Reglas comunes (MVP)

- **`calendar_month_key`:** `YYYY-MM` obtenido del **primer dia** del rango cuando **`PeriodFilter.month`** (mes civil del selector). Con **Dia** o **Semana**, ambos botones **deshabilitados** + «Selecciona un mes completo».
- **Meses pasados y futuro:** **permitido Recaudar** cualquier mes civil **hasta hoy** que permita el selector (el `PeriodSelector` ya limita meses **posteriores** al actual). **No** exigir que el mes sea solo «el mes en curso».
- **Por cada `user_id` + `calendar_month_key`:** a lo sumo **una** de estas situaciones finales: (a) **un retiro** registrado, o (b) **una decision de reinversion**, o (c) **ninguna** (sigue pendiente). Nunca (a) y (b) a la vez.

### Recaudar (debito en cuenta)

- **Habilitar «Recaudar»** si: `ganancia_dueño_sugerida_cop > 0`, filtro **Mes**, y **no** existe doc de retiro para ese `calendar_month_key`, y **no** existe decision **Reinvertir** para ese mes.
- **Modal y transaccion:** igual que antes (monto prellenado con la ganancia dueño sugerida del mes — **25 %** del margen neto repartible del mes mostrado, `PriceInputField`, cuenta, nota, `decrementAccountBalance`, coleccion **`owner_profit_withdrawals`**). Doc id recomendado **`{user_id}_{calendar_month_key}`** para retiro unico por mes (sanitizar ids). Tras retiro exitoso, **«Reinvertir»** queda **deshabilitado** para ese mes.
- **Historial de retiros:** lista por `user_id` + `created_at desc` (patron historial transferencias).

### Reinvertir ganancias (sin debito; bloquea Recaudar)

- **Habilitar «Reinvertir ganancias»** si: mismas bases que Recaudar (Mes, `ganancia_dueño_sugerida_cop > 0`) y **aun no** hay retiro ni decision previa para ese `calendar_month_key`.
- **Flujo UX:** `CustomAlertDialog` o modal corto explicando que **no se debita cuenta**, que la cifra refleja la **sugerencia de reinversion** de ese mes y que **no podra usar «Recaudar»** para ese mes despues (MVP). Confirmar / Cancelar.
- **Persistencia:** nueva coleccion p. ej. **`owner_profit_reinvest_decisions`** (constante en `firebase_service.dart`, prefijo `pruebas_` en developer), doc id **`{user_id}_{calendar_month_key}`**: `user_id`, `calendar_month_key`, `suggested_amount_cop` (opcional, para auditoria), `performed_by_name`, `created_at`, `note` (opcional). **Transaccion:** `create` solo si no existe retiro ni decision previa para esa clave (lecturas + `set` atómico).
- **Post-exito:** deshabilitar **«Recaudar»** para ese `calendar_month_key`; snackbar; refrescar estado en pantalla.
- **Historial de decisiones:** pantalla o pestaña junto a retiros (`getOwnerProfitReinvestDecisions` o nombre acordado), `orderBy created_at desc`.

### Reglas Firestore e indices

- Documentar **`docs/firestore_rules_owner_profit_withdrawals.md`** y **`docs/firestore_rules_owner_profit_reinvest_decisions.md`** (o un solo doc con dos secciones); reglas que impidan crear segundo doc con mismo id y que `user_id` coincida con auth.

### Capas

- `WeekSummaryController` → **`FinancialRepository`** (o dos repos acotados) → **`FinancialFirestoreService`**. Sin Firebase en controllers. `///` en metodos publicos.

### Evolutivo

- Anulacion de retiro o de decision de reinversion con politica y reverso de saldo (solo retiro); permisos por rol; vincular «Reinvertir» a accion concreta de compra.

---

## Fases de implementacion (semanas sugeridas)

### Semana 1 — Fundamentos UI + estado de periodo

- Crear modulo `lib/modules/week_summary/` (nombre de carpeta en ingles; titulo de pantalla «Semana a semana»).
- Pagina con `ResponsivePageWidth` / `LayoutService.maxContentWidth`, `PeriodSelector` arriba, placeholders: **cuatro** preguntas base + bloque **rentabilidad** (CMV, margen bruto, gastos operativos, margen neto) + **dos tarjetas de reparto sugerido** (inversion negocio, ganancia dueño), cada metrica con linea secundaria de **%** (placeholder «— %»), y `.toCOP` en ceros; **sin graficos** (ver *UI (sin graficos)* arriba).
- `WeekSummaryController` (GetX): `Rx<DateTimeRange> selectedRange`, inicializar con el mismo patron que `HistoryController` (`initialDayRange` / callback del selector igual que `HistoryDailySummaryBanner`).
- Ruta nueva en `app_pages.dart`, `Routes`, binding en `bindings.dart`, entrada desde **Inventario** (nuevo item en `InventoryQuickActionsSection`, mismo patron que Deudores / Proveedores / Gastos; documentar en PR).

**DoD semana 1:** navegacion estable; cambiar Día/Semana/Mes recalcula rango; sin datos reales aun.

### Semana 2 — «Cuanto vendi» + rentabilidad (CMV, bruto, gastos, neto, reparto sugerido) + porcentajes + «Cuanto dinero tengo»

- **Vendido:** llamada a repositorio/servicio existente de ventas por rango; agregar en repo un `getSalesTotalCopForRange` si se prefiere agregado en servicio (una query + suma en memoria vs Cloud Function — empezar en cliente como historial).
- **Costo total de ventas + margen bruto:** para las ventas del rango, cargar lineas `details` (reutilizar `getSaleDetails` o equivalente por `saleId`); unir con costo unitario desde `ProductModel` / catalogo; sumar CMV; `margen_bruto = total_ventas − cmv`. Extraer calculo puro a funcion o clase en capa datos/dominio para **tests unitarios** (lineas fake + productos fake).
- **Gastos operativos + margen neto:** `OperationalExpenseRepository.getOperationalExpenses` en el mismo `selectedRange`; sumar montos; `margen_neto = margen_bruto − gastos`. Tests con lista fake de gastos.
- **Reparto sugerido (tarjetas 9 y 10):** tras calcular `margen_neto` y `base_reparto`, aplicar **75 / 25** (`ganancia_dueño` al **25 %** con `~/ 100`, `inversion` como resto); tests: suma `ganancia_dueño + inversion == base_reparto`, `margen_neto < 0`, bases pequeñas (residuo entero), ventas 0 para porcentajes sobre ventas.
- **Porcentajes:** helper unico (p. ej. `ratioPercentOverSales(salesTotal, value)`) que devuelve `null` si ventas `== 0`; aplicar a CMV, margen bruto, gastos, margen neto, **inversion sugerida** y **ganancia dueño sugerida**.
- **Dinero tengo:** reutilizar stream o lectura de `FinancialAccountsController` / repositorio financiero ya usado en inventario; mostrar total + opcional breakdown + opcional `%` contextual sobre ventas.
- Estados de carga / error con `FailureMapper` + `CustomSnackbar`.

**DoD semana 2:** vendido, CMV, margen bruto, gastos del periodo, margen neto, **inversion sugerida (~75 %)** y **ganancia dueño sugerida (~25 %)** del margen neto repartible, y dinero en cuentas, con **COP + % sobre ventas** y **% real del margen neto** en 9 y 10; tests de agregados + reparto **75/25** + porcentajes (ventas 0, margen neto negativo, residuo de enteros); copy o tooltip sobre costo «segun producto actual» y **disclaimers** en reparto sugerido.

### Semana 3 — «Cuanto debo» + «Cuando me deben»

- **Debo:** query o watch de proveedores + suma `outstanding_debt_cop` (misma regla que modulo proveedores).
- **Me deben:** reutilizar agrupacion tipo `DebtorDebtGroup` o `DebtRepository.watchDebts` + filtrar abiertos con saldo pendiente; ordenar por fecha; **listado completo** en el resumen (total = suma de todos) + «Ver deudores» → `Routes` existentes de deudas.
- Documentar en `///` en servicios tocados si se amplian queries.

**DoD semana 3:** todas las tarjetas del resumen pobladas (incl. costo y margen de la semana 2); pull-to-refresh opcional coherente con otras pantallas.

### Semana 4 — Pulido, accesibilidad y cierre de modulo

- Textos claros bajo cada KPI (que es snapshot vs que es del periodo); en **reparto sugerido** (9 y 10), disclaimers visibles (orientativo, no fiscal, no garantiza efectivo).
- Pruebas: `flutter test`; si hay nueva query compuesta, anotar indice en Firebase en comentario o doc corto.
- Actualizar `PROJECT_CONTEXT.md` (seccion implementado + enlace a este roadmap).

**DoD semana 4:** checklist **Cierre de modulo** en `docs/ARCHITECTURE.md` para el **resumen + KPIs + deudas**; si **Recaudar** (Semana 5) va en el **mismo** release, el cierre del modulo exige tambien el DoD de Semana 5.

### Semana 5 — Disposicion mensual: Recaudar + Reinvertir + historiales

- **UI — Recaudar:** boton habilitado si `ganancia_dueño_sugerida_cop > 0`, **`PeriodFilter.month`**, mes civil completo, **`calendar_month_key`** del mes mostrado **no** tiene retiro previo **ni** decision **Reinvertir**; meses **anteriores** al actual permitidos si siguen pendientes (misma regla de ausencia de docs). Filtro Día/Semana: ambos botones deshabilitados + «Selecciona un mes completo». Modal con **`PriceInputField`**, cuenta, nota, confirmar; `FailureMapper` + `CustomSnackbar`.
- **UI — Reinvertir:** segundo boton con las mismas bases de habilitacion; si ya hay retiro o decision, deshabilitado con copy acorde; confirmacion clara (sin debito, bloquea Recaudar ese mes en MVP).
- **UI — historial:** pantalla o pestañas: retiros (`getOwnerProfitWithdrawals`) y decisiones de reinversion (`getOwnerProfitReinvestDecisions` o nombre acordado); patron `BalanceTransferHistoryPage` / `TransferCard` donde aplique; entrada desde tarjeta 10 y/o AppBar; **ruta + binding** en `app_pages.dart` / `bindings.dart`.
- **Datos:** `RecordOwnerProfitWithdrawalParams` + **`recordOwnerProfitWithdrawal`**; `RecordOwnerProfitReinvestParams` + **`recordOwnerProfitReinvestDecision`** (solo `set` en transaccion si no existe retiro ni decision previa para `{user_id}_{calendar_month_key}`). Recaudar: **`assertFinancialAccountForDebitWithSufficientBalance`** + **`decrementAccountBalance`** + doc en **`owner_profit_withdrawals`**. Coleccion **`owner_profit_reinvest_decisions`** con id deterministico igual clave.
- **Reglas e indices:** `docs/firestore_rules_owner_profit_withdrawals.md` y `docs/firestore_rules_owner_profit_reinvest_decisions.md` (o un doc unificado); indices para historiales por `user_id` + `created_at`.
- **Tests:** `fake_cloud_firestore`: debito + doc de retiro; **segundo retiro mismo `YYYY-MM`** rechazado; **Reinvertir** luego de retiro (o al reves en orden de prueba) rechazado; **Reinvertir** en mes pasado sin docs previos OK y luego **Recaudar** mismo mes rechazado; saldo insuficiente; cuenta inactiva.

**DoD semana 5:** Recaudar y Reinvertir con exclusion mutua por `calendar_month_key`, meses anteriores pendientes cubiertos, dos historiales o pestañas navegables, saldos en vivo tras recaudo + `flutter test` en verde; `///` en capas tocadas.

---

## Relacion con otros roadmaps

- **Inteligencia / CMV / utilidad:** `docs/ROADMAP_REPORTS_DASHBOARD.md` — este modulo replica el nucleo **CMV → margen bruto → gastos operativos → utilidad neta** del periodo (con MVP de CMV desde catalogo actual), en texto y tarjetas; añade **reparto sugerido 75 % reinversion / 25 % dueño** (constantes en `week_summary_math.dart`), **disposicion mensual del dueño** por `YYYY-MM`: **Recaudar** (debito, `owner_profit_withdrawals`) **o** **Reinvertir** (decision sin debito, `owner_profit_reinvest_decisions`), exclusion mutua, meses anteriores si aun no hubo disposicion, **historiales** de ambos; no sustituto de contabilidad formal; el dashboard futuro puede añadir top productos, conciliacion, comparativas entre periodos y **cualquier grafico** que no forme parte de «Semana a semana».
- **Fiados avanzados:** `docs/ROADMAP_DEBTS_REOPEN_AND_APPEND.md` — la metrica «cuando me deben» evoluciona mejor cuando haya fecha pactada o politicas de cobro.

---

## Riesgos y decisiones abiertas

| Riesgo | Mitigacion |
|--------|------------|
| «Dinero tengo» no es al cierre del periodo | Rotular «Ahora (cuentas activas)»; roadmap evolutivo: snapshots o ledger. |
| «Cuanto vendi» vs suma de tramos en cuentas | Mantener criterio del documento `sales` alineado al historial; desviaciones por tramos vs total ya son decision de dominio documentada en `PROJECT_CONTEXT.md`. |
| Costo de multiples lecturas al cambiar periodo | Cargar en paralelo con `Future.wait`; mas adelante consolidar servicio de «resumen» si hace falta. |
| Reparto sugerido vs efectivo en caja | Disclaimer en UI; evolutivo: tope por liquidez (`liquidez_libre`) antes de aplicar porcentajes. |
| Recaudo duplicado o conflicto Recaudar / Reinvertir | **Un retiro o una decision** por `user_id` + `calendar_month_key`; ids deterministicos; transaccion lee ambas colecciones antes de crear; reglas Firestore alineadas. |
| `calendar_month_key` distinto entre UI y servidor | Helper unico (primer dia del rango en **`PeriodFilter.month`** → `YYYY-MM`); misma TZ en selector y validacion; tests en **cambio de mes** (23:59 / 00:01). |
| CMV con costo de producto que cambio despues de la venta | Documentar limitacion en UI; evolutivo: persistir costo en linea al guardar venta (alineado al dashboard ideal). |

## Referencias rapidas en codigo

- Filtro periodo: `lib/core/widgets/filters/period_selector.dart`
- Rango historial ventas: `lib/modules/sales/controllers/history_sales_controller.dart` (`loadSalesForRange`)
- Util periodo compras/gastos: `lib/core/utils/periods/supplier_period_range_utils.dart`
- Deudas agrupadas: `lib/data/models/debt/debtor_debt_group.dart`
- Proveedores: `outstanding_debt_cop` en modelos `supplier`
- Costo por unidad desde caja: `ProductModel.costPerUnitFromBox` en `lib/data/models/inventory/product_model.dart`
- Detalle de linea de venta: `lib/data/models/sales/sale_detail_model.dart` (`units_deducted`, `product_id`)
- Gastos por rango: `lib/data/repositories/operational_expenses/operational_expense_repository.dart` (`getOperationalExpenses`)
- Debito cuenta con saldo: `lib/data/services/financial/financial_account_transaction_helpers.dart` (`assertFinancialAccountForDebitWithSufficientBalance`, `decrementAccountBalance`)
- Historial transferencias (patron UI/lista): `lib/modules/balance_transfer/pages/balance_transfer_history_page.dart`, `getBalanceTransfers`
