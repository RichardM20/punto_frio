# Firestore — reglas sugeridas para disposición mensual del dueño

Colecciones:

- **`owner_profit_withdrawals`** — retiros (Recaudar): débito en `financial_accounts` + documento con id `{userId}_{calendarMonthKey}`.
- **`owner_profit_reinvest_decisions`** — decisión de reinversión (sin débito), mismo id determinístico.

Getters: `collectionNameOwnerProfitWithdrawals`, `collectionNameOwnerProfitReinvestDecisions` en `lib/data/services/general/firebase_service.dart` (prefijo `pruebas_` en flavor developer).

```javascript
    match /owner_profit_withdrawals/{docId} {
      allow read: if request.auth != null
        && resource.data.user_id == request.auth.uid;

      allow create: if request.auth != null
        && request.resource.data.user_id == request.auth.uid
        && request.resource.data.calendar_month_key is string
        && request.resource.data.amount_cop is int
        && request.resource.data.amount_cop > 0
        && request.resource.data.performed_by_name is string
        && request.resource.data.performed_by_name.size() > 0;

      allow update, delete: if false;
    }

    match /owner_profit_reinvest_decisions/{docId} {
      allow read: if request.auth != null
        && resource.data.user_id == request.auth.uid;

      allow create: if request.auth != null
        && request.resource.data.user_id == request.auth.uid
        && request.resource.data.calendar_month_key is string
        && request.resource.data.performed_by_name is string
        && request.resource.data.performed_by_name.size() > 0;

      allow update, delete: if false;
    }
```

### Índices compuestos (historial)

Consultas en app: `where('user_id', == uid)` + `orderBy('created_at', descending: true)` en cada colección. Crear índice en consola Firebase si lo solicita el error.

### Despliegue

El fragmento de reglas anterior debe **incorporarse al `firestore.rules` del proyecto** (o equivalente) y desplegarse con el flujo habitual del equipo; las queries de historial pueden requerir **índice compuesto** creado desde el enlace del error de Firestore o desde la consola.
