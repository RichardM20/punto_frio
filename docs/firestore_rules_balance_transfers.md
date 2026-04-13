# Firestore — reglas sugeridas para `balance_transfers`

La app escribe en la colección **`balance_transfers`** (constante `collectionNameBalanceTransfers` en `lib/data/services/firebase_service.dart`). Los documentos incluyen al menos: `user_id`, `from_account_id`, `to_account_id`, `amount_cop`, `performed_by_name`, `created_at`, y opcionalmente `note`, `from_account_name`, `to_account_name`.

**No sustituye** tu archivo completo de reglas del proyecto: copia el bloque `match` siguiente dentro de `match /databases/{database}/documents { ... }` y fusiónalo con las reglas existentes (`products`, `sales`, `financial_accounts`, etc.).

```javascript
    match /balance_transfers/{transferId} {
      allow read: if request.auth != null
        && resource.data.user_id == request.auth.uid;

      allow create: if request.auth != null
        && request.resource.data.user_id == request.auth.uid
        && request.resource.data.amount_cop is int
        && request.resource.data.amount_cop > 0
        && request.resource.data.performed_by_name is string
        && request.resource.data.performed_by_name.size() > 0
        && request.resource.data.performed_by_name.size() <= 120
        && request.resource.data.from_account_id is string
        && request.resource.data.to_account_id is string
        && request.resource.data.from_account_id.size() > 0
        && request.resource.data.to_account_id.size() > 0;

      allow update, delete: if false;
    }
```

- **Lectura:** solo el dueño (`user_id` == `request.auth.uid`).
- **Alta:** mismo `user_id`, validación mínima de forma (el servidor de la app ya valida saldos en transacción).
- **Update/delete:** denegados; las transferencias son inmutables.

### Índice compuesto (solo si añades historial)

Si más adelante consultas con `where('user_id', == uid).orderBy('created_at', descending: true)`, crea en la consola Firebase el índice compuesto que sugiera el error de la query, o añádelo en `firestore.indexes.json` si versionas índices en el repo.
