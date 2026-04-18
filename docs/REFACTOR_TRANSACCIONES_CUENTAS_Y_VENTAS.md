# Refactor — centralizar lógica transaccional compartida (cuentas, stock, ventas)

**Objetivo:** evitar duplicar validaciones y escrituras repetidas entre `SalesFirestoreService`, `PurchaseFirestoreService`, el futuro `DebtFirestoreService` y cualquier otro flujo que toque `financial_accounts` y/o documentos de `sales` dentro de una **misma transacción** Firestore.

**Normativa del repo:** [`docs/ARCHITECTURE.md`](ARCHITECTURE.md) (servicios como único lugar de paths y transacciones; sin Firebase en controllers).

**Relación con deudas:** [`docs/ROADMAP_DEBTS.md`](ROADMAP_DEBTS.md) — el cierre de deuda debe registrar venta **sin** volver a descontar inventario; ese caso obliga a separar responsabilidades hoy acopladas en `saveSale`.

**Última revisión:** 17 de abril de 2026.

---

## 1. Situación actual (duplicación real)

### 1.1 Validación de cuenta financiera dentro de `Transaction`

En **`SalesFirestoreService.saveSale`** y **`PurchaseFirestoreService.registerPurchase`** se repite el mismo bloque lógico (con variaciones):

1. `transaction.get` de `financial_accounts/{id}`.
2. Comprobar `exists`.
3. Comprobar `is_active == true`.
4. Comprobar pertenencia (`user_id` vs operador) — mismo criterio que **`FinancialFirestoreService._assertAccountOwnedByUser`**.
5. Leer `account_type` y compararlo con el método del tramo (`PaymentSplit.paymentMethod` ↔ `AccountType`).
6. En **compra**: además validar `current_balance >= amountCop` del tramo.

Los mensajes de error son casi idénticos; el riesgo es que un cambio de reglas (p. ej. permisos o campos nuevos) se actualice en un servicio y no en el otro.

### 1.2 Actualización de saldo en cuenta (`current_balance` + `updated_at`)

Patrón repetido:

- `transaction.update(accountRef, { 'current_balance': FieldValue.increment(±monto), 'updated_at': FieldValue.serverTimestamp() })`.

Aparece en ventas (acreditación), compras (débito), transferencias y baja de cuenta (casos distintos pero la escritura de saldo es la misma familia de operaciones).

### 1.3 Movimiento de stock dentro de transacción

La **agregación** y la **comprobación** de stock ya están bien centralizadas en **`StockMovementService`** (`validateItems`, `aggregateUnitsByProduct`, `ensureEnoughStock`).

Lo que **no** está centralizado es el **patrón transaccional**: leer N productos, construir `currentStockByProduct`, llamar `ensureEnoughStock`, luego un `update` por producto con `FieldValue.increment(-units)`. Ese esqueleto está en `saveSale` y la compra tiene un esqueleto análogo (incremento + lógica de costo).

### 1.4 Registro de documento de venta (`sales` + `details` + `payment_splits`)

`saveSale` concentra:

- creación del doc padre con campos legacy;
- subcolección `payment_splits`;
- subcolección `details`;
- **y en el mismo callback** el descuento de `stockUnits`.

Para **deudas liquidadas**, el stock ya se descontó al crear la deuda. Reutilizar `saveSale` tal cual implica **riesgo de doble descuento** o forzar hacks. Por tanto, la “forma del documento de venta” y el “movimiento de inventario” deben poder combinarse de forma explícita, no solo vía un único método monolítico.

---

## 2. Qué centralizar (contratos recomendados)

La idea es extraer **operaciones puras sobre una `Transaction` ya abierta**, sin iniciar ellas mismas `runTransaction` (así siguen siendo los servicios de dominio quienes orquestan el orden de lecturas/escrituras según reglas de Firestore).

### 2.1 Módulo sugerido: helpers de cuenta en transacción

**Ubicación recomendada (una sola):**

- Opción A (preferida): **`lib/data/services/financial_account_transaction_helpers.dart`**  
  Clase estática o namespace con funciones top-level que reciban `Transaction`, `FirebaseFirestore`, ids y DTOs mínimos.
- Opción B: métodos **`static`** o privados extendidos en **`FinancialFirestoreService`**, reutilizando `_assertAccountOwnedByUser` ya existente.

**API mínima sugerida (nombres orientativos):**

| Responsabilidad | Entrada | Salida / efecto |
|-----------------|---------|------------------|
| `getFinancialAccountInTransaction` | `tx`, ref o `accountId` | `DocumentSnapshot` + mapa tipado mínimo o `ValidationFailure` |
| `assertAccountActiveAndOwned` | datos leídos, `userId` | void o lanza (reutilizar lógica de `_assertAccountOwnedByUser` + `is_active`) |
| `assertAccountTypeMatchesPaymentMethod` | `account_type`, método del tramo | void o lanza |
| `assertSufficientBalanceForDebit` | saldo actual, `amountCop` | void o lanza (solo compras / débitos) |
| `applyBalanceIncrementInTransaction` | `tx`, `ref`, `amountCop` | `update` con `increment` + `updated_at` |
| `applyBalanceDecrementInTransaction` | `tx`, `ref`, `amountCop` | idem con signo negativo |

**Consumidores:** `SalesFirestoreService`, `PurchaseFirestoreService`, `DebtFirestoreService` (abonos), y en el futuro cualquier otro débito/acreditación por tramo.

**Reglas de implementación:**

- Mensajes de error **unificados** (constantes o un solo sitio de strings) para no divergir entre servicios.
- No mezclar aquí lógica de **transferencias** (`balance_transfers`) salvo que el helper sea solo “increment/decrement + timestamp”; el documento de auditoría sigue en `FinancialFirestoreService.transferBalance`.

### 2.2 Módulo sugerido: escritura de venta reutilizable (sin acoplar stock)

**Ubicación recomendada:**

- **`lib/data/services/sale_document_writer.dart`** (o métodos privados estáticos en un mixin interno del archivo `sales_firestore_service.dart` si se prefiere un solo archivo hasta que crezca).

**Separar en piezas:**

1. **`writeSaleHeaderInTransaction`** — `set` del documento padre en `sales` con `id`, `user_id`, totales, `payment_mode`, `date`, etc. (mismo shape que hoy).
2. **`writeSalePaymentSplitsInTransaction`** — bucle que hace `set` en `payment_splits` con `sort_order` (reutilizar `PaymentSplit.toFirestoreMap()`).
3. **`writeSaleDetailsInTransaction`** — por cada línea de venta: `set` en `details` + **sin** tocar productos.
4. **`applySaleStockDeductionsInTransaction`** — bucle actual: leer stock ya resuelto o confiar en mapa previo + `update` `stockUnits` increment negativo.

**Composición:**

- **`saveSale` (venta normal)** = validaciones previas + `runTransaction` que ejecuta: cuentas (vía helpers 2.1) + `applySaleStockDeductionsInTransaction` + `writeSaleHeader` + splits + details (orden a acordar con reglas de lectura/escritura de Firestore).
- **`recordSaleFromSettledDebt` (nombre orientativo)** = misma escritura de cabecera + splits + details, **omitiendo** `applySaleStockDeductionsInTransaction`, porque el stock ya salió al crear la deuda.

**Consumidor deudas:** solo el método “venta sin stock” + acreditación de cuentas ya ocurrió por abonos (no duplicar incremento de caja al cerrar — ver sección 3).

### 2.3 Stock: reutilizar servicio existente; opcional helper transaccional

**Ya centralizado (no duplicar):**

- `StockMovementService.validateItems`
- `StockMovementService.aggregateUnitsByProduct`
- `StockMovementService.ensureEnoughStock`

**Opcional — helper solo si reduce ruido en 2+ sitios:**

- **`readProductStocksForTransaction`** — dado `Set<String> productIds`, hace los `get` y devuelve `Map<String, int>` de `stockUnits` actuales.
- **`applyStockDeltaByProductInTransaction`** — aplica `FieldValue.increment(-delta)` por id.

**Consumidores:** `saveSale`, `createDebt` (descuento inmediato), y cualquier anulación futura de venta.

### 2.4 Agregación de abonos de deuda → `List<PaymentSplit>` para venta final

No es duplicación de “código” de Firestore, pero sí de **regla de negocio**: cómo pasar N pagos parciales a los **1–2 tramos** que hoy valida `PaymentSplit.validateForSale`.

**Centralizar en un solo lugar:**

- Función pura **`List<PaymentSplit> consolidateDebtPaymentsToSaleSplits(List<DebtPaymentModel> payments)`**  
  - Estrategia documentada: p. ej. **fusionar por** `(financial_account_id, payment_method)` sumando `amount_cop`, hasta obtener como máximo 2 filas; si el resultado supera 2 combinaciones distintas, definir regla de producto (dividir en dos cuentas virtuales no aplica) — **esta regla debe quedar escrita en el doc y en tests**.

Ubicación sugerida: `lib/data/models/` o `lib/data/mappers/` según si solo transforma DTOs.

---

## 3. Caso deudas: contabilidad para no duplicar efectos

Al liquidar una deuda hay que ser explícitos sobre **qué ya ocurrió** en Firestore:

| Momento | Stock | Cuentas financieras | Doc `sales` |
|---------|--------|---------------------|-------------|
| Crear deuda | Descuento | Sin ingreso por venta | No |
| Cada abono | Sin cambio | **Increment** por abono | No |
| Cierre (`remaining == 0`) | **No** volver a descontar | **No** volver a acreditar el total (ya entró por abonos) | **Sí** — registro contable / historial |

Por tanto, el método “venta desde deuda” probablemente debe:

- escribir `sales` + `details` + `payment_splits` **solo como reflejo** de los pagos ya hechos (splits agregados), **sin** `increment` adicional en cuentas dentro del mismo flujo, **salvo** que negocio decida que el último abono cierra en la misma transacción que crea la venta (entonces solo ese abono toca cuenta + venta en un commit).

Esa decisión debe quedar en **`REQUERIMIENTOS_DEUDAD.md`** y reflejarse en el helper de escritura de venta (flags: `creditAccounts: false`, `deductStock: false`).

---

## 4. Qué **no** conviene centralizar de más

| Tema | Motivo |
|------|--------|
| Toda la transacción de compra en un solo “mega-servicio” | Mezcla promedio ponderado, productos y pagos; alta complejidad y merges difíciles. |
| Unificar venta y compra en una sola función | Signos, validaciones y documentos destino distintos; el beneficio es bajo. |
| Poner helpers en `core/` que importen Firestore | Violación de capas del proyecto (`core` vs `data/services`). Los helpers deben vivir en `lib/data/services/` o `lib/data/mappers/`. |

---

## 5. Orden de implementación sugerido (seguro para el equipo)

1. Extraer **solo** lectura/validación de cuenta + `applyBalanceIncrement/Decrement` (sección 2.1) y migrar **ventas** y **compras** a usarlos — comportamiento observable idéntico, tests existentes en verde.
2. Extraer escritura de documento de venta (sección 2.2) manteniendo `saveSale` como fachada pública.
3. Añadir **`recordSaleLedgerOnly`** (venta sin stock ni acreditación de cuentas) con tests `fake_cloud_firestore`.
4. Implementar transacciones de `DebtFirestoreService` (crear deuda, abono, cierre) reutilizando estos bloques + `StockMovementService`.

**Estado en código (pasos 1–3 y arranque paso 4):** ver sección 8.

---

## 5.1 Plan de implementación seguro (checklist por PR)

Objetivo: que cada integración sea **reversible** y no rompa ventas/compras/transferencias existentes.

| Paso | Acción | Verificación |
|------|--------|--------------|
| 0 | `flutter test` en verde antes de tocar código | Baseline guardado |
| 1 | Refactor mecánico: solo mover validación de cuenta a [FinancialAccountTransactionHelpers](lib/data/services/financial_account_transaction_helpers.dart) | Misma salida ante mismos errores; prueba manual venta + compra |
| 2 | Extraer escritura de `sales`/`payment_splits`/`details` a [SaleFirestoreTransactionWrites](lib/data/services/sale_firestore_transaction_writes.dart) | `saveSale` sin cambio de orden lectura/escritura en transacción |
| 3 | Añadir `recordSaleLedgerOnly` + test `fake_cloud_firestore` | `test/sales_save_and_ledger_fake_firestore_test.dart` |
| 4 | Constantes Firestore de deudas en [firebase_service.dart](lib/data/services/firebase_service.dart) + [DebtFirestoreService.watchDebtors](lib/data/services/debt_firestore_service.dart) + [DebtRepository](lib/data/repositories/debt_repository.dart) + bindings | App arranca; lista de deudores vacía hasta reglas/colección |
| 5 | Implementar crear deuda / abono / cierre en `DebtFirestoreService` | Tests transaccionales; reglas Firestore en `docs/` |

**Reglas de oro:** un PR por paso cuando sea posible; no mezclar UI de deudas con el primer PR del refactor; no cambiar textos de error en el paso 1 salvo unificación explícita acordada.

---

## 6. Criterios de hecho del refactor

- `SalesFirestoreService.saveSale` y `PurchaseFirestoreService.registerPurchase` **no** contienen bloques copy-paste de validación de cuenta; delegan en helpers compartidos.
- Existe un camino documentado para **venta sin movimiento de stock** reutilizando el mismo shape de `sales`/`details`/`payment_splits` (`recordSaleLedgerOnly`).
- Los nuevos servicios (deudas) **no** reimplementan `increment` de cuentas ni validación de cuenta en línea.
- `flutter test` en verde; tests nuevos cubren al menos un flujo de “venta con stock” y “venta solo ledger”.

---

## 7. Referencias de código actuales (ancla para el refactor)

- Helpers de cuenta en transacción: `lib/data/services/financial_account_transaction_helpers.dart`.
- Escritura transaccional de documento de venta: `lib/data/services/sale_firestore_transaction_writes.dart`.
- Venta normal + ledger: `lib/data/services/sales_firestore_service.dart` (`saveSale`, `recordSaleLedgerOnly`).
- Compra: `lib/data/services/purchase_firestore_service.dart` (`registerPurchase`).
- Ownership de cuenta (otros flujos): `lib/data/services/financial_firestore_service.dart` (`_assertAccountOwnedByUser`).
- Stock agregado y chequeo: `lib/core/services/stock_movement_service.dart`.
- Transacciones envueltas: `lib/data/services/firebase_service.dart` (`runTransaction`).

---

## 8. Estado implementado (código)

| Pieza | Archivo | Nota |
|-------|---------|------|
| Constantes `debtors` / `debts` / `lines` / `payments` | `lib/data/services/firebase_service.dart` | Nombres snake_case en Firestore |
| Helpers cuenta + increment/decrement | `lib/data/services/financial_account_transaction_helpers.dart` | Usado por venta y compra |
| Escritura venta en transacción | `lib/data/services/sale_firestore_transaction_writes.dart` | Flag `deductStockFromProducts` |
| Venta solo registro (`recordSaleLedgerOnly`) | `lib/data/services/sales_firestore_service.dart` | Cierre de deuda sin doble stock |
| Stream deudores (MVP) | `lib/data/services/debt_firestore_service.dart` | Requiere colección + reglas en Firebase |
| Repositorio | `lib/data/repositories/debt_repository.dart` | `watchDebtors()` |
| DI | `lib/core/bindings.dart` | `DebtFirestoreService` en `MainBindings`; `DebtRepository` en `InventoryBinding` + limpieza en sesión |

Tests: `test/sales_save_and_ledger_fake_firestore_test.dart`.

Este documento define **qué** centralizar y **dónde**; los nombres finales de clases/funciones se fijan en PR respetando convenciones del repo y comentarios `///` en métodos públicos nuevos.
