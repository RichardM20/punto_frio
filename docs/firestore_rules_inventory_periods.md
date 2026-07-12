# Firestore — reglas sugeridas para arqueo de inventario

Colección:

- **`inventory_periods`** — periodos de arqueo (`open` | `closed`) con totales congelados al cierre.
- Subcolección **`lines`** — una línea por `product_id` con conteos y montos inferidos.

Getter: `collectionNameInventoryPeriods` en `lib/data/services/general/firebase_service.dart` (prefijo `pruebas_` en flavor developer).

```javascript
    match /inventory_periods/{periodId} {
      allow read: if request.auth != null
        && resource.data.user_id == request.auth.uid;

      allow create: if request.auth != null
        && request.resource.data.user_id == request.auth.uid
        && request.resource.data.status == 'open'
        && request.resource.data.opened_by_name is string
        && request.resource.data.opened_by_name.size() > 0;

      allow update: if request.auth != null
        && resource.data.user_id == request.auth.uid
        && resource.data.status == 'open'
        && request.resource.data.status == 'closed';

      allow delete: if false;

      match /lines/{productId} {
        allow read: if request.auth != null
          && get(/databases/$(database)/documents/inventory_periods/$(periodId)).data.user_id == request.auth.uid;

        allow write: if request.auth != null
          && get(/databases/$(database)/documents/inventory_periods/$(periodId)).data.user_id == request.auth.uid;
      }
    }
```

### Índices compuestos

- `user_id` + `status` (periodo abierto).
- `user_id` + `status` + `closed_at` desc (historial de cierres).

### Despliegue

Incorporar el fragmento al `firestore.rules` del proyecto y desplegar con el flujo habitual del equipo.
