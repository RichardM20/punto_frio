# Firestore — reglas sugeridas para `balance_transfers`

**Estado en proyecto operativo:** reglas equivalentes al fragmento siguiente **ya están desplegadas** en Firebase; este archivo sigue siendo la referencia para revisiones y nuevos entornos.

La app escribe en la colección **`balance_transfers`** (getter `collectionNameBalanceTransfers` en `lib/data/services/firebase_service.dart`; sin prefijo `pruebas_` en prod). Los documentos incluyen al menos: `user_id`, `from_account_id`, `to_account_id`, `amount_cop`, `performed_by_name`, `created_at`, y opcionalmente `note`, `from_account_name`, `to_account_name`.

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

### Índice compuesto (historial en app)

La app usa **`getBalanceTransfers`**: `where('user_id', isEqualTo: uid)` + **`orderBy('created_at', descending: true)`**. Si Firestore devuelve error pidiendo índice compuesto, créalo en la consola Firebase (enlace del error) o añádelo en `firestore.indexes.json` si versionas índices en el repo.
