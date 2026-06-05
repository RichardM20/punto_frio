---
name: Roadmap POS E-commerce
overview: Plan por fases para evolucionar la app actual (inventario + ventas transaccionales) hacia un POS operativo completo, extrayendo en el camino un núcleo de dominio reutilizable que alimente una segunda app de e-commerce con catálogo, pedidos y fulfillment compartidos.
todos:
  - id: fase-0-base
    content: "Fase 0: anulación ventas, status en SaleModel, dashboard del día, reglas Firestore roles, docs ROADMAP_POS.md"
    status: pending
  - id: fase-1-caja
    content: "Fase 1: PosPage/modo caja, grilla+favoritos, quick-add, scan-first web, sale_number, fiado desde checkout"
    status: pending
  - id: fase-2-turno-recibo
    content: "Fase 2: cash_shifts, SaleReceiptPdfBuilder, reporte Z, persistir amount_tendered"
    status: pending
  - id: fase-3-dominio
    content: "Fase 3: business profile, catálogo publicable, orders unificados, stock_reservations, Firebase Functions API"
    status: pending
  - id: fase-4-ecommerce
    content: "Fase 4: app storefront, checkout cliente, bandeja pedidos en POS, customers collection"
    status: pending
  - id: fase-5-escala
    content: "Fase 5: fiscal DIAN, multi-sucursal, promociones, offline, SaaS onboarding, dashboard completo"
    status: pending
isProject: false
---

# Roadmap: de inventario a POS y base para e-commerce

## Punto de partida (hoy)

La app **v2.4.0** ya tiene el **backend transaccional** de un POS parcial:

- Venta atómica: stock + cuentas + documento + `payment_splits` ([`lib/data/services/sales/sales_firestore_service.dart`](lib/data/services/sales/sales_firestore_service.dart))
- UI de caja inline: búsqueda/escáner → carrito → checkout ([`docs/MODULE_SALES_INLINE.md`](docs/MODULE_SALES_INLINE.md))
- Catálogo rico: `ProductModel` + `sale_presentations[]`, barcode, precios por temperatura
- Tenant: `businessUserId` (dueño) + roles ayudante ([`lib/data/models/auth/user_profile_model.dart`](lib/data/models/auth/user_profile_model.dart))
- PDF/share reutilizable ([`lib/core/utils/platform/pdf/pdf_bytes_delivery.dart`](lib/core/utils/platform/pdf/pdf_bytes_delivery.dart))

**No es POS comercial aún** por ausencia de: modo caja dedicado, ticket, turno/arqueo, anulación, dashboard del día, reserva de stock, capa pública/API, multi-canal (POS vs web).

```mermaid
flowchart TB
  subgraph today [Estado actual]
    Inv[Inventario + productos]
    Sale[Venta inline]
    Fin[Cuentas + fiados]
  end
  subgraph phase1 [Fase 1-2 POS operativo]
    Void[Anulacion ventas]
    Shift[Turnos de caja]
    Receipt[Recibo + numero ticket]
    PosUI[Modo caja]
  end
  subgraph phase3 [Fase 3 Nucleo compartido]
    Domain[Domain package]
    CatalogDTO[Catalogo publico DTO]
    Orders[Pedidos unificados]
  end
  subgraph phase4 [Fase 4-5 E-commerce]
    Storefront[Vitrina web/app]
    Checkout[Checkout + pago]
    Fulfill[Despacho / retiro]
  end
  today --> phase1 --> phase3 --> phase4
```

---

## Principio arquitectónico transversal

Antes de la app e-commerce separada, **extraer un núcleo de dominio** (package Dart o carpeta `lib/domain/` + `lib/shared/`) que ambas apps consuman:

| Pieza compartida | Origen actual | Uso POS | Uso e-commerce |
|------------------|---------------|---------|----------------|
| Pricing/qty | [`cart_line_quantity_utils.dart`](lib/core/utils/products/cart_line_quantity_utils.dart), [`configurable_sale_line_utils.dart`](lib/core/utils/products/configurable_sale_line_utils.dart) | Línea de venta | Carrito web |
| Stock check | [`StockMovementService`](lib/core/services/stock_movement_service.dart) | Venta mostrador | Reserva + confirmación |
| Líneas de documento | [`SaleDetailModel`](lib/data/models/sales/sale_detail_model.dart) | Ticket | Order line |
| Catálogo sanitizado | patrón de [`export_product_sale_prices_pdf.dart`](lib/modules/inventory/actions/export_product_sale_prices_pdf.dart) | Grid POS | Storefront |
| Tenant | `businessUserId` | Caja | Tienda por slug |

**Regla:** POS y e-commerce no duplican lógica de precio/stock; solo difieren en **canal** (`channel: pos | ecommerce`) y **estado del pedido**.

---

## Fase 0 — Cierre de base (2–3 semanas)

**Objetivo:** producción segura antes de llamar al producto “POS”.

| Entregable | Archivos / acción |
|------------|-------------------|
| Desplegar reglas Firestore de roles | [`docs/firestore_rules_roles.md`](docs/firestore_rules_roles.md) |
| Anulación de ventas | Nuevo `cancelSale` en [`sales_firestore_service.dart`](lib/data/services/sales/sales_firestore_service.dart): `status: voided`, reverso stock + saldo por tramo (patrón análogo a gastos en [`docs/ROADMAP_OPERATIONAL_EXPENSES.md`](docs/ROADMAP_OPERATIONAL_EXPENSES.md)) |
| UI anular en historial | [`sale_detail_page.dart`](lib/modules/sales/pages/sale_detail_page.dart), permiso solo dueño |
| Campo `status` en `SaleModel` | [`sales_models.dart`](lib/data/models/sales/sales_models.dart); filtrar voided en agregados |
| Dashboard del día (MVP) | Nuevo módulo `reports/` o extensión de [`week_summary/`](lib/modules/week_summary/): ventas brutas, por cuenta, top 5 productos — reutilizar queries de [`HistoryController`](lib/modules/sales/controllers/history_sales_controller.dart) |
| Documentar roadmap POS | Nuevo [`docs/ROADMAP_POS.md`](docs/ROADMAP_POS.md) + actualizar [`PROJECT_CONTEXT.md`](PROJECT_CONTEXT.md) |

**DoD:** `flutter test` verde; tests `fake_cloud_firestore` para `cancelSale`; historial y dashboard excluyen ventas anuladas.

---

## Fase 1 — POS mostrador: experiencia de caja (3–4 semanas)

**Objetivo:** velocidad de cobro en mostrador sin reescribir el motor de ventas.

### 1.1 Modo caja dedicado

- Nueva ruta/tab **`PosPage`** o flag `SalesPageMode.pos` en [`home_nav_destinations.dart`](lib/modules/home/widgets/home_nav_destinations.dart)
- Ayudantes: landing en caja; dueño: acceso completo
- Layout landscape/tablet: columna carrito fija + zona de productos

### 1.2 Catálogo táctil (reactivar y mejorar)

- Montar grilla basada en [`list_products.dart`](lib/modules/sales/widgets/list_products.dart) + **favoritos** y **filtro por categoría** (`categoryId`)
- **Quick-add:** 1 tap si una sola presentación vendible; saltar `AddSaleLineSheet` cuando aplique
- **Scan-first:** campo siempre enfocado; soporte lector USB en web (input como teclado)

### 1.3 Checkout POS

- Modo estricto opcional: suma de tramos = total (`PaymentSplit.validateForSale` + flag en ajustes)
- Atajo **Fiado en caja:** desde checkout → `CreateDebtPage` con carrito pre-cargado (backlog en [`PROJECT_CONTEXT.md`](PROJECT_CONTEXT.md))
- Post-venta: modal resumen + acciones (ver Fase 2)

### 1.4 Ajustes de operador

- `sale_number` consecutivo por negocio (transacción Firestore con contador `business_counters/sales`)
- Persistir opcionalmente `amount_tendered_cop` (hoy solo UI en [`sales_cash_change.dart`](lib/modules/sales/utils/sales_cash_change.dart))

**DoD:** flujo “escanear 10 ítems → cobrar → confirmar” sin modales innecesarios; prueba manual en 360px y 1280px.

---

## Fase 2 — Caja profesional: turnos, recibo y cierre (3–4 semanas)

**Objetivo:** controles que distinguen POS de “app de ventas”.

### 2.1 Turnos de caja (`cash_shifts`)

Nueva colección Firestore:

```
cash_shifts: user_id, opened_by, opened_at, closed_at?, opening_balances{account_id: cop},
expected_closing?, counted_closing?, status: open|closed, notes
```

- Apertura: saldos iniciales por cuenta efectivo (opcional banco)
- Durante turno: ventas filtrables por `shift_id` (campo nuevo en `sales`)
- Cierre: totales esperados (ventas del turno por cuenta) vs contado; diferencia registrada

Servicio: `CashShiftFirestoreService` → `FinancialRepository` (misma capa Controller → Repository → Service).

UI: `CashShiftPage` accesible desde panel de cuentas ([`financial_accounts_section.dart`](lib/modules/financial/widgets/financial_accounts_section.dart)).

### 2.2 Recibo / ticket

- DTO `SaleReceiptData` (cabecera + líneas + pagos + vuelto)
- Builder: `SaleReceiptPdfBuilder` siguiendo [`debtor_statement_pdf_builder.dart`](lib/core/utils/pdf/debtor_statement_pdf_builder.dart)
- Tras `confirmSale`: sheet “Venta registrada” con **Compartir PDF** / imprimir (fase 2b: plugin térmico Bluetooth si se requiere hardware)
- Mostrar `sale_number` en ticket e historial

### 2.3 Reporte Z (cierre de turno)

- PDF o pantalla resumen: ventas, anulaciones, por método de pago, diferencia de caja
- Complementa dashboard del día (Fase 0)

**DoD:** un turno completo abrir → vender → cerrar con arqueo documentado.

---

## Fase 3 — Núcleo multi-canal (prep e-commerce) (4–6 semanas)

**Objetivo:** separar **dominio comercial** del shell POS para poder clonar en app e-commerce.

### 3.1 Perfil de negocio (`businesses/{businessUserId}`)

Campos nuevos: `display_name`, `logo_url`, `address`, `phone`, `store_slug` (único), `hours`, `delivery_enabled`, `pickup_enabled`.

Usado en recibo POS y futura vitrina.

### 3.2 Catálogo publicable

Extender `ProductModel` (o subdoc `catalog_meta`):

- `is_published`, `sort_order`, `slug`
- Proyección **`PublicCatalogItem`** (sin costos/márgenes) — reutilizar lógica de [`product_sale_price_rows.dart`](lib/core/utils/products/product_sale_price_rows.dart)

### 3.3 Pedidos unificados (`orders`)

Abstraer venta POS y pedido web en un modelo común:

```
orders: user_id, channel: pos|ecommerce, status: draft|pending_payment|paid|fulfilled|cancelled|voided,
source_sale_id?, customer_ref?, lines[], payment_splits[], shift_id?, created_at
```

- **POS:** `saveSale` crea `sales` + referencia opcional `orders` (migración gradual) o alias `sales` como order con `channel: pos`
- **E-commerce (futuro):** mismo writer de líneas/stock, distinto flujo de pago

### 3.4 Reserva de stock (crítico para e-commerce)

Nueva colección `stock_reservations` o campo `reserved_units` con TTL:

1. Checkout web: reserva N minutos
2. Pago confirmado: convierte en venta (mismo `ensureEnoughStock`)
3. Expiración: libera reserva

Implementar en [`StockMovementService`](lib/core/services/stock_movement_service.dart) sin romper venta POS síncrona.

### 3.5 Capa servidor (Firebase Functions o Cloud Run)

**Obligatorio antes de tienda pública:** endpoints o triggers que:

- Exponen catálogo sanitizado por `store_slug`
- Crean pedidos autenticados (cliente) o anónimos con rate limit
- No exponen `costPerBoxCOP` ni reglas de escritura directa en `products`

**DoD:** package/carpeta `domain` exportable; contrato de `PublicCatalogItem` y `CreateOrderParams` documentado en [`docs/ROADMAP_ECOMMERCE.md`](docs/ROADMAP_ECOMMERCE.md).

---

## Fase 4 — App e-commerce MVP (6–8 semanas)

**Objetivo:** segunda app Flutter (o Flutter Web dedicada) consumiendo el núcleo de Fase 3.

### 4.1 Storefront

- Home por tienda (`/{store_slug}`)
- Listado categorías + detalle producto (presentaciones, precios, stock disponible = `stockUnits - reserved`)
- Carrito persistente (local + sync al login)

### 4.2 Checkout cliente

- Datos: nombre, teléfono, dirección (entrega) o retiro en tienda
- Pago Fase 4a: **contra entrega / transferencia manual** (registro en cuenta banco como hoy)
- Pago Fase 4b: pasarela (Wompi, PayU, Mercado Pago) vía Functions

### 4.3 Fulfillment en app POS (misma codebase o módulo admin)

- Bandeja **Pedidos web** pendientes
- Acciones: confirmar pago, marcar listo, marcar entregado → descuenta stock si no se descontó al pagar
- Notificaciones push/email al cliente (opcional)

### 4.4 Clientes

- Colección `customers` (distinta de `debtors` si el fiado sigue siendo B2B interno)
- Historial de pedidos por teléfono/email

**DoD:** pedido web visible en POS; stock coherente entre mostrador y web en escenario concurrente (tests de reserva).

---

## Fase 5 — POS + e-commerce maduros (continuo)

| Bloque | Contenido |
|--------|-----------|
| **Fiscal Colombia** | Integración factura electrónica / POS fiscal vía proveedor DIAN; numeración fiscal, NIT cliente, reportes X/Z legales |
| **Multi-sucursal** | `store_id` en productos/stock/turnos; inventario por bodega |
| **Promociones** | Reglas por producto/categoría/horario; compartidas POS + web |
| **Offline POS** | Cola local + sync (Firestore persistence + conflict resolution) |
| **SaaS** | Onboarding self-service, planes, billing; `businessUserId` como tenant formal |
| **Inteligencia** | Dashboard completo según [`docs/ROADMAP_REPORTS_DASHBOARD.md`](docs/ROADMAP_REPORTS_DASHBOARD.md) |

---

## Orden recomendado y dependencias

```mermaid
gantt
  title Fases POS y e-commerce
  dateFormat YYYY-MM
  section Base
  Fase0_Anulacion_Dashboard     :f0, 2026-06, 3w
  section POS
  Fase1_ModoCaja                :f1, after f0, 4w
  Fase2_Turnos_Recibo           :f2, after f1, 4w
  section Multi_canal
  Fase3_Dominio_Reservas_API    :f3, after f2, 6w
  section Ecommerce
  Fase4_Storefront_Checkout     :f4, after f3, 8w
  section Escala
  Fase5_Fiscal_Multi_SaaS       :f5, after f4, 12w
```

**No saltar Fase 3 antes de e-commerce:** sin reservas + API + catálogo sanitizado, la tienda web competirá con el mostrador por el mismo `stockUnits` y expondrá datos internos.

---

## Estructura de repos sugerida (post Fase 3)

```
inventario_cerveza/          # App POS + admin e-commerce
  lib/domain/                # pricing, stock, order lines (extraído)
  lib/modules/pos/
  lib/modules/order_inbox/   # pedidos web

packages/
  commerce_domain/           # Dart puro: models + utils compartidos

ecommerce_app/               # Flutter separado (Fase 4)
  depende de commerce_domain + Firebase del mismo proyecto
```

Alternativa más simple al inicio: **monorepo con flavors** `pos` | `storefront` compartiendo `lib/domain/`, sin segundo repo hasta validar tracción.

---

## Riesgos y mitigaciones

| Riesgo | Mitigación |
|--------|------------|
| Carrera de stock POS vs web | Reservas con TTL (Fase 3) antes de lanzar tienda |
| Deuda técnica GetX + Firestore directo | Mantener capas actuales; Functions solo para superficie pública |
| Scope fiscal | Recibo simple en Fase 2; DIAN en Fase 5 salvo requisito legal inmediato |
| Dos apps duplicadas | Extraer `commerce_domain` en Fase 3, no en Fase 4 |

---

## Métricas de éxito por fase

- **Fase 0:** anulación sin desbalance stock/cuentas; dashboard cuadra con historial del día
- **Fase 1:** tiempo medio de venta 5 ítems &lt; 60 s en tablet
- **Fase 2:** cierre de turno con diferencia explicada en &lt; 5 min
- **Fase 3:** catálogo público sin campos de costo en respuesta API
- **Fase 4:** primer pedido web completado sin stock negativo
