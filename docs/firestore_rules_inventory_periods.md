# Firestore — reglas sugeridas para arqueo de inventario

Colección:

- **`inventory_periods`** — arqueos con totales congelados. En el **arqueo instantáneo** (flujo actual) el documento se crea directamente en `closed` con `is_instant_count: true` y `opened_at == closed_at`.
- Subcolección **`lines`** — una línea por `product_id` con conteos y montos inferidos.

Getter: `collectionNameInventoryPeriods` en `lib/data/services/general/firebase_service.dart` (prefijo `pruebas_` en flavor developer).

> Importante: el guardado del arqueo instantáneo (`saveInstantCount`) escribe la cabecera, sus `lines` y **`products/{id}.stockUnits`** en un mismo `WriteBatch`. La actualización de `stockUnits` se rige por las reglas de la colección `products` (el dueño puede actualizar sus productos); asegúrate de que esas reglas ya permitan al dueño escribir sus productos.

```javascript
    match /inventory_periods/{periodId} {
      allow read: if request.auth != null
        && resource.data.user_id == request.auth.uid;

      // El arqueo instantáneo crea el documento ya cerrado (is_instant_count).
      // Se admite también 'open' por compatibilidad con el flujo legacy de dos pasos.
      allow create: if request.auth != null
        && request.resource.data.user_id == request.auth.uid
        && request.resource.data.opened_by_name is string
        && request.resource.data.opened_by_name.size() > 0
        && request.resource.data.status in ['open', 'closed'];

      // Cierre del flujo legacy de dos pasos (open -> closed).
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

- `user_id` + `status` + `closed_at` desc (historial de cierres; también usado para el último cierre).
- `user_id` + `status` (consulta de periodo abierto del flujo legacy).

### Despliegue

Incorporar el fragmento al `firestore.rules` del proyecto y desplegar con el flujo habitual del equipo. Verificar que las reglas de `products` permitan al dueño actualizar `stockUnits` (necesario para que `saveInstantCount` complete el batch).
