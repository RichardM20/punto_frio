# Firestore — reglas sugeridas para `account_balance_credits`

**Estado:** fragmento de referencia para desplegar en consola Firebase; fusionar con las reglas del proyecto. La app ya valida cuenta, monto y nota en transacción en el cliente.

La app escribe en la colección **`account_balance_credits`** (getter `collectionNameAccountBalanceCredits` en `lib/data/services/firebase_service.dart`; sin prefijo `pruebas_` en prod). Cada documento incluye al menos: `user_id`, `account_id`, `account_name`, `account_type`, `amount_cop`, `performed_by_name`, `note` (obligatoria), `created_at`.

**No sustituye** tu archivo completo de reglas: fusiona el bloque `match` con las reglas existentes.

```javascript
    match /account_balance_credits/{creditId} {
      allow read: if request.auth != null
        && resource.data.user_id == request.auth.uid;

      allow create: if request.auth != null
        && request.resource.data.user_id == request.auth.uid
        && request.resource.data.amount_cop is int
        && request.resource.data.amount_cop > 0
        && request.resource.data.performed_by_name is string
        && request.resource.data.performed_by_name.size() > 0
        && request.resource.data.performed_by_name.size() <= 120
        && request.resource.data.note is string
        && request.resource.data.note.size() > 0
        && request.resource.data.note.size() <= 500
        && request.resource.data.account_id is string
        && request.resource.data.account_id.size() > 0;

      allow update, delete: if false;
    }
```

### Índice compuesto (historial en app)

La app usa **`getAccountBalanceCredits`**: `where('user_id', isEqualTo: uid)` + **`orderBy('created_at', descending: true)`**. Si Firestore pide índice compuesto, créalo desde el enlace del error en la consola.
