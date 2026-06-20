# Firestore — reglas sugeridas para `cash_shifts`

La app escribe en la colección **`cash_shifts`** (`collectionNameCashShifts` en `lib/data/services/general/firebase_service.dart`; prefijo `pruebas_` en flavor developer).

Documentos: `user_id`, `status` (`open`|`closed`), `opened_by`, `opened_by_name`, `opened_at`, `closed_at?`, `main_account_id`, `opening_balances`, `operating_openings` (map menores → fondo COP), `bank_operating_account_id?`, `bank_opening_balance_cop?`, `bank_expected_closing_cop?`, `bank_closing_balance_cop?`, `bank_variance_cop?`, `expected_closing`, `counted_closing`, `variances`, `notes?`, `closed_by?`, `closed_by_name?`, `created_at`, `updated_at`.

**No sustituye** el archivo completo de reglas del proyecto.

```javascript
    match /cash_shifts/{shiftId} {
      allow read: if signedIn() && ownsResource();

      allow create: if signedIn() && ownsRequest()
        && request.resource.data.status == 'open'
        && request.resource.data.main_account_id is string
        && request.resource.data.opening_balances is map;

      allow update: if signedIn() && ownsResource()
        && resource.data.status == 'open'
        && request.resource.data.status == 'closed';

      allow delete: if false;
    }
```

Usa los helpers `ownsResource` / `ownsRequest` con `businessUserId()` de [`docs/firestore_rules_roles.md`](firestore_rules_roles.md).

- **Lectura:** dueño y ayudante del negocio (`user_id` == `businessUserId()`).
- **Alta / cierre:** dueño y ayudante con `user_id` del dueño en el documento; la app valida unicidad de turno abierto en transacción.
- **Delete:** denegado.

### Índices compuestos

1. Turno abierto: `user_id` + `status` (`== open`), `limit(1)`.
2. Historial cerrados y validación de apertura: `user_id` + `status` (`== closed`) + `orderBy('opened_at', descending: true)` (la app toma el `closed_at` más reciente en memoria entre los últimos 50 docs).

Crear en consola Firebase si el SDK lo solicita al ejecutar las queries.

### Preferencias de recordatorio (`users/{uid}`)

Campos opcionales que escribe el dueño en su perfil (merge):

- `cash_close_reminder_enabled` (bool, default `true` en app)
- `cash_close_reminder_hour` (int 0–23, default `22`)
- `cash_close_reminder_minute` (int 0–59, default `0`)

Regla sugerida en `users/{uid}`: solo el propio usuario (`request.auth.uid == uid`) puede actualizar estos campos (junto con `name`, etc.). Ver [`docs/firestore_rules_roles.md`](firestore_rules_roles.md).
