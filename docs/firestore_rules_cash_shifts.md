# Firestore — reglas sugeridas para `cash_shifts`

La app escribe en la colección **`cash_shifts`** (`collectionNameCashShifts` en `lib/data/services/general/firebase_service.dart`; prefijo `pruebas_` en flavor developer).

Documentos: `user_id`, `status` (`open`|`closed`), `opened_by`, `opened_by_name`, `opened_at`, `closed_at?`, `main_account_id`, `opening_balances`, `expected_closing`, `counted_closing`, `variances`, `notes?`, `closed_by?`, `closed_by_name?`, `created_at`, `updated_at`.

**No sustituye** el archivo completo de reglas del proyecto.

```javascript
    match /cash_shifts/{shiftId} {
      allow read: if request.auth != null
        && resource.data.user_id == request.auth.uid;

      allow create: if request.auth != null
        && request.resource.data.user_id == request.auth.uid
        && request.resource.data.status == 'open'
        && request.resource.data.main_account_id is string
        && request.resource.data.opening_balances is map;

      allow update: if request.auth != null
        && resource.data.user_id == request.auth.uid
        && resource.data.status == 'open'
        && request.resource.data.status == 'closed';

      allow delete: if false;
    }
```

- **Lectura:** solo el dueño (`user_id` == `request.auth.uid`).
- **Alta:** turno `open` del negocio (la app valida unicidad de turno abierto en transacción).
- **Update:** solo cierre (`open` → `closed`); apertura y arqueo no se editan después.
- **Delete:** denegado.

### Índices compuestos

1. Turno abierto: `user_id` + `status` (`== open`), `limit(1)`.
2. Historial cerrados: `user_id` + `status` (`== closed`) + `orderBy('opened_at', descending: true)`.

Crear en consola Firebase si el SDK lo solicita al ejecutar las queries.
