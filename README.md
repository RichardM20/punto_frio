# inventario productos

Aplicación **Flutter** para inventario y ventas de bebidas: stock en unidades reales, precios por presentación y temperatura, ventas y compras alineadas con **cuentas financieras** en Firestore.

## Documentación del repositorio

| Documento | Contenido |
|-----------|-----------|
| [`PROJECT_CONTEXT.md`](PROJECT_CONTEXT.md) | Contexto funcional, reglas de datos, estado **implementado / pendiente**, backlog y roadmap. |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Arquitectura en capas, convenciones, checklist para **nuevos módulos**, límites orientativos de tamaño por archivo `.dart`. |
| [`.cursorrules`](.cursorrules) y [`.cursor/rules/flutter-architecture.mdc`](.cursor/rules/flutter-architecture.mdc) | Instrucciones para asistentes en Cursor: seguir los documentos anteriores y las normas de código. |

Mantén **`PROJECT_CONTEXT.md`** al día cuando cambien prioridades o funcionalidad; las normas estables de ingeniería viven en **`docs/ARCHITECTURE.md`**.

## Stack

- **Flutter** 3.x (SDK Dart ^3.10 en `pubspec.yaml`)
- **GetX** (estado y rutas)
- **Firebase** Auth + Firestore
- **Locale:** español (`initializeDateFormatting('es')`, `flutter_localizations` en `main.dart`)

Flujo de código: **Controller → Repository → Service → Firestore** (sin Firebase directo en controllers). Errores: **`AppFailure`** + **`FailureMapper`**. Montos en UI: extensión **`.toCOP`**.

## Qué está implementado (resumen)

- **Autenticación** y middleware de rutas.
- **Inventario:** listado en tiempo real, búsqueda, formulario de producto con precios dinámicos, **costo por caja**, **márgenes objetivo** y sugerencias de precio; desglose visual **caja / sixpack / unidad**; alerta **REABASTECER** (`ProductModel.needsRestock`).
- **Cuentas financieras:** alta, listado en vivo, total en cuentas activas, baja con **transferencia transaccional** de saldo; integradas en la pantalla de inventario (`modules/financial/`).
- **Ventas:** carrito con presentación y temperatura, **descuento por venta**, método y cuenta (`PaymentMethodAccountSelector`); persistencia **transaccional** (stock + saldo + documento + detalles).
- **Historial de ventas:** filtro por día, resumen, lista y detalle en bottom sheet.
- **Compras / surtido:** registro con costo, validación de saldo, débito de cuenta y entrada de stock en **una transacción**; **historial de compras** con el mismo patrón de filtro por día y detalle.
- **Home:** shell responsive (navigation rail vs bottom bar), destinos en `home_nav_destinations.dart`; pestaña **Deudas** como placeholder.
- **Módulos reservados:** `modules/debts/` y `modules/transactions/` solo con barrel mínimo (sin feature aún).

Detalle por archivos, modelo de datos Firestore y tabla de capas: **`PROJECT_CONTEXT.md`**.

## Pendiente (alto nivel)

Deudas/fiados, anulación de ventas, reportes y dashboard financiero ampliado, utilidad neta, roles, exportaciones, tests y refinar validaciones cuenta/método de pago. Lista priorizada y tareas abiertas: **`PROJECT_CONTEXT.md`** (secciones *Pendiente* y *Backlog*).

## Puesta en marcha

1. Instalar [Flutter](https://docs.flutter.dev/get-started/install) acorde al `environment.sdk` del proyecto.
2. Configurar Firebase para tu entorno (`firebase_options.dart`, reglas e índices en consola si las queries por día lo requieren).
3. En la raíz del repo:

```bash
flutter pub get
flutter run
```

Para análisis estático: `flutter analyze`.

---

*Nombre del paquete en `pubspec.yaml`: `punto_frio_donde_angel`.*
