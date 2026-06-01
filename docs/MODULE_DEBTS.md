# Módulo Deudas / fiados

Referencia técnica del módulo `lib/modules/debts/` y capa `lib/data/.../debt/`.

## Rutas (GetX)

| Ruta | Pantalla | Binding |
|------|----------|---------|
| `Routes.DEBTS` | `DebtsPage` | `DebtsController` (global) |
| `Routes.DEBTOR_DEBTS` (`/:debtorId`) | `DebtorDebtsPage` | `DebtorDebtsBinding` |
| `Routes.DEBT_DETAIL` (`/:debtId`) | `DebtDetailPage` | `DebtDetailBinding` |
| `Routes.DEBT_CREATE` | `CreateDebtPage` | `CreateDebtBinding` |

## Firestore

- `debtors/{debtorId}` — ficha del deudor (`name`, `phone`, `user_id`, timestamps).
- `debts/{debtId}` — cabecera del fiado (`debtor_id`, `debtor_name`, montos, `status`).
- `debts/{debtId}/lines` — productos fiados.
- `debts/{debtId}/payments` — abonos.

El campo **`debtor_name`** en cada `debts` es una copia al crear el fiado; al **editar el deudor** (`updateDebtor`) se actualiza en todos los fiados de ese `debtor_id` para mantener listados, detalle y PDF coherentes.

## Servicio y repositorio

- **`DebtFirestoreService`**: `createDebtor`, **`updateDebtor`**, `createDebt`, `registerDebtPayment`, `getDebtorMap`, `getOpenDebtMapsForDebtor`, lecturas de líneas/abonos.
- **`DebtRepository`**: casos de uso para la UI; tenant vía `businessUserId`.

### Export PDF (fiados abiertos)

1. `buildOpenDebtorStatement(debtorId)` — agrega deudor, fiados abiertos, líneas y abonos (`DebtorStatementData`).
2. `DebtorStatementPdfBuilder` — genera bytes PDF.
3. Entrega por plataforma (`deliverDebtorStatementPdf`):
   - **Móvil/desktop:** `SharePlus` + archivo temporal.
   - **Web:** descarga con `package:web` (Blob + anchor).

UI: botón **Exportar PDF** / **Descargar PDF** en `DebtorDebtsPage` (solo si hay fiados con saldo).

### Editar deudor

- **`UpdateDebtorParams`**: `debtorId`, `name`, `phone`.
- **`DebtorFormDialog`**: modal único para crear (desde nuevo fiado) y editar (nombre + teléfono).
- Entradas: menú **Editar deudor** en `DebtorDebtGroupCard` (`DebtsPage`); icono editar en AppBar de `DebtorDebtsPage`.

## Tests

- `test/debt_flow_fake_firestore_test.dart` — flujo crear / abonar / liquidar.
- `test/debtor_update_fake_firestore_test.dart` — `updateDebtor` y sync `debtor_name`.
- `test/debtor_statement_pdf_test.dart` — generación PDF (`%PDF`).

## Índices Firestore (export PDF / listados)

Query fiados abiertos por deudor: `user_id` + `debtor_id` + `status == open`. Si Firestore lo pide, crear índice compuesto en consola.
