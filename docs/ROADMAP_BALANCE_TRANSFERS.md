# Roadmap — transferencias de saldo entre cuentas

**Objetivo:** permitir mover dinero entre cuentas operativas (`financial_accounts`) sin venta ni compra — por ejemplo retiro bancario que pasa a efectivo en caja — con **atomicidad** y alineación con [`docs/ARCHITECTURE.md`](ARCHITECTURE.md) y las reglas del proyecto ([`.cursor/rules/flutter-architecture.mdc`](../.cursor/rules/flutter-architecture.mdc)).

**Última revisión:** 13 de abril de 2026.

**Contexto actual:** ya existe transferencia **obligatoria al dar de baja** una cuenta (`FinancialFirestoreService.deactivateAccount`: origen a 0, destino `increment`, misma transacción). Este módulo cubre **transferencias entre cuentas activas** con monto explícito (total o parcial).

**Auditoría:** cada operación debe **dejar un registro persistido** en Firestore (no solo mutar saldos). En ese registro va un **nombre obligatorio** de la persona que ejecuta o declara la transferencia en el momento del registro (responsabilidad operativa; distinto del `user_id` técnico de Auth si en el futuro hubiera varios operadores con la misma sesión).

---

## 1. Alcance funcional

| Aspecto | Decisión recomendada |
|--------|----------------------|
| Origen / destino | Dos cuentas **distintas**, **activas**, mismo `user_id`. |
| Monto | Entero **COP** (`int`), `> 0`, `≤ current_balance` del origen. |
| Tipos de cuenta | **Fase 1:** permitir cualquier par (caja↔banco) salvo origen = destino. **Opcional posterior:** reglas de negocio (ej. solo `bank` → `cash` para “retiro a caja”). |
| Efecto contable | Origen: `current_balance -= amount`. Destino: `current_balance += amount`. Sin tocar `stock` ni `sales`/`purchases`. |
| **Registro de la transacción** | **Obligatorio:** un documento por transferencia en colección dedicada (p. ej. `balance_transfers`), escrito en la **misma transacción** Firestore que los `update` de saldo. |
| **Quién hizo la transferencia** | **Obligatorio:** campo de texto en el registro, p. ej. `performed_by_name` (snake_case en Firestore). La UI exige capturarlo antes de confirmar; el servicio rechaza si está vacío o solo espacios tras `trim`. Valor **congelado** en el documento (no se recalcula después). |
| Nota / memo | Opcional en el mismo documento (`note`) para contexto adicional. |

---

## 2. Arquitectura (obligatorio según el repo)

Flujo: **Controller → Repository → Service → Firestore**. Ver checklist en [`docs/ARCHITECTURE.md`](ARCHITECTURE.md) (*Nuevo módulo o funcionalidad*).

| Capa | Entregable |
|------|------------|
| **Model** | `TransferBalanceParams`: `fromAccountId`, `toAccountId`, `amountCop`, `userId`, **`performedByName`** (String obligatorio en dominio); modelo de lectura del registro (`BalanceTransferRecord` o similar) con `fromFirestore` / `fromMap`. Incluir en el doc persistido snapshots útiles para listados: p. ej. `from_account_name`, `to_account_name` (opcional pero recomendado para no depender de joins en UI de historial). |
| **Service** | `FinancialFirestoreService` (cohesión con cuentas) **o** servicio dedicado si el archivo supera el umbral orientativo — en ambos casos: **una sola** `runTransaction`: validaciones, dos `update` de `financial_accounts`, **`set` del documento** en la colección de transferencias (mismo commit). |
| **Repository** | `FinancialRepository.transferBalance(...)` — orquesta, sin Firebase en firma pública hacia UI. |
| **Controller** | GetX: cuentas disponibles (reutilizar lista de `FinancialAccountsController` o inyectar repo), validación de formulario, llamada al repo, `AppFailure` → snackbar vía `FailureMapper`. |
| **UI** | Montos con **`.toCOP`**; selectores de cuenta alineados con patrones existentes (`PaymentMethodAccountSelector` / `FinancialAccountsController.accountsOfType` si se filtra por tipo). Campo de texto **obligatorio** para el nombre de quien registra la transferencia (etiqueta clara: p. ej. «Registrado por» / «Nombre de quien realiza el movimiento»). |

**Documentación:** `///` en métodos públicos tocados, describiendo efecto en Firestore y orden lógico (transacción atómica: saldos + documento de registro; rechazo si saldo insuficiente o `performed_by_name` inválido).

**Firebase:** constante `collectionNameBalanceTransfers` (o nombre acordado) en `firebase_service.dart` junto a `collectionNameFinancialAccounts`. Reglas de seguridad: solo el `user_id` dueño puede crear/leer sus registros (alineado con el resto de colecciones por usuario).

---

## 3. Persistencia

### Transacción única (obligatoria)

En **una** `runTransaction`:

1. Lee documentos origen y destino en `financial_accounts`.
2. Valida existencia, `is_active`, propiedad `user_id`, origen ≠ destino, `amountCop > 0`, `performedByName.trim().isNotEmpty`.
3. Valida `amountCop <= current_balance` del origen.
4. Actualiza saldos (p. ej. `FieldValue.increment` en ambos lados con signo opuesto, o lectura + escritura explícita) y `updated_at` en ambas cuentas.
5. Crea con `transaction.set` un documento nuevo en la colección de transferencias con al menos:
   - `user_id`
   - `from_account_id`, `to_account_id`
   - `amount_cop`
   - **`performed_by_name`** (string no vacío, ya normalizado en servidor con el mismo `trim` que la validación)
   - `created_at`: `FieldValue.serverTimestamp()`
   - `note` (opcional)
   - Recomendado: `from_account_name`, `to_account_name` leídos de los snapshots en la transacción para listados e informes sin lecturas extra.

Si falla cualquier paso, **no** debe quedar ni saldo inconsistente ni registro huérfano: todo commit o rollback conjunto.

### Evolutivo (opcional)

- Pantalla de **historial de transferencias** (query por `user_id` + `orderBy created_at desc`; índice compuesto si aplica).
- Unificación futura con *ledger* genérico (`financial_movements` en [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md)) si el producto lo pide; hasta entonces `balance_transfers` es la fuente de verdad de este tipo de movimiento.

---

## 4. Módulo UI y navegación

Siguiendo el checklist de [`docs/ARCHITECTURE.md`](ARCHITECTURE.md):

1. **`lib/modules/balance_transfer/`** (o nombre corto acordado: `transfers`, reservando `transactions` si ya existe barrel vacío):
   - `pages/` — pantalla principal del formulario.
   - `widgets/` — filas origen/destino, campo monto, **campo obligatorio nombre de quien registra**, botón confirmar (extraer si > ~200 líneas).
   - `controllers/` — `BalanceTransferController` (o similar).
   - Barrel `<módulo>.dart`.
2. **`app_pages.dart` / `Routes`** — ruta dedicada.
3. **`bindings.dart`** — registrar controller + dependencias (reutilizar `FinancialRepository` ya inyectado donde aplique, patrón `InventoryBinding` / `MainBindings`).
4. **Punto de entrada UX:** desde panel de cuentas en inventario (`FinancialAccountsSection`) — botón “Transferir saldo” — o ítem en home según producto; no mezclar lógica en `HomeController` más allá del índice de navegación.

**Errores:** `ValidationFailure` / `AppFailure` desde servicio; mensajes vía `FailureMapper` y snackbars de `core`.

---

## 5. Validaciones (dominio + servicio)

- `amountCop > 0`.
- IDs no vacíos, origen ≠ destino.
- **`performedByName`:** tras `trim`, longitud `> 0`; límite máximo razonable (p. ej. 120 caracteres) para evitar abusos y costos de doc.
- Tras `get` en transacción: ambas cuentas existen, `is_active == true`, `user_id` coherente con el usuario autenticado (mismo criterio que `deactivateAccount` / venta-compra).
- `current_balance_origen >= amountCop`.
- (Opcional) Si se exige “solo banco → caja”: validar `account_type` con `AccountType` existente.

---

## 6. Orden de implementación sugerido

| Orden | Tarea |
|-------|--------|
| 1 | Constante de colección + DTO `TransferBalanceParams` (`performedByName`) + modelo de registro `fromMap`/`fromFirestore`. |
| 2 | `FinancialFirestoreService.transferBalance`: transacción = updates de cuentas + `set` del registro + `///`. |
| 3 | `FinancialRepository.transferBalance`. |
| 4 | `BalanceTransferController` + página + widgets (incl. nombre obligatorio) + ruta + binding. |
| 5 | Enlace desde UI de cuentas (inventario). |
| 6 | Pruebas manuales: saldo insuficiente, cuenta inactiva, mismo origen/destino, **confirmar sin nombre**, nombre solo espacios, concurrencia. |
| 7 | Reglas Firestore para la colección de registros; índice si hay listado por fecha. |
| 8 | (Opcional) Pantalla o sección de historial de transferencias. |
| 9 | Tests automáticos en `test/`: `balance_transfer_record_test.dart` (`fromMap`), `widget_test.dart` (`TransferCard` + `.toCOP`), `financial_transfer_balance_fake_firestore_test.dart` (`transferBalance` con `FakeFirebaseFirestore`); `flutter test` en verde. |

**Nota:** el paso 6 (pruebas manuales) sigue siendo recomendable en dispositivo/emulador con proyecto Firebase real.

---

## 7. Criterios de hecho (DoD)

- Confirmar transferencia solo si **ambos** saldos y **el documento de registro** persisten en **un único** commit transaccional.
- El registro incluye **`performed_by_name`** válido (no vacío); la UI no permite enviar sin él.
- Ningún uso de Firestore en controllers.
- Montos visibles con `.toCOP`.
- Actualizar [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) (backlog / implementado) cuando el MVP esté en `main`.
- Aplicar checklist **«Cierre de módulo»** en [`docs/ARCHITECTURE.md`](ARCHITECTURE.md) (tests, contexto, reglas Firestore en `docs/`).

---

## 8. Riesgos y decisiones abiertas

- **Concurrencia:** la transacción de Firestore vuelve a leer; si dos transferencias compiten, una puede fallar y debe mostrarse mensaje claro (reintentar).
- **Total en panel:** `totalBalanceAcrossAccounts` no cambia con transferencias internas; la UX debe dejar claro que es **reubicación**, no ingreso/gasto.
- **Reportes futuros:** las transferencias no deben contarse como venta ni compra; el dashboard podrá leer `balance_transfers` (o ledger unificado) y filtrar por tipo.
- **Nombre declarado vs Auth:** `performed_by_name` es dato operativo capturado en pantalla; no sustituye auditoría de sesión (`user_id` sigue en el documento). Si más adelante hay perfiles con nombre legal, se puede prellenar el campo pero seguir permitiendo edición solo si negocio lo permite.

Este documento es la guía de implementación; los detalles de nombres de colección y copy de UI se fijan en PR respetando convenciones del repo.
