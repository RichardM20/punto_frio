import 'package:punto_frio_donde_angel/core/release_notes/release_notes_version_sort.dart';

/// Notas de novedades por versión publicada (`X.Y.Z+build`).
class AppReleaseNote {
  const AppReleaseNote({
    required this.versionKey,
    required this.title,
    required this.items,
  });

  /// Debe coincidir con [AppVersionUtils.getVersionKey] / `pubspec.yaml`.
  final String versionKey;

  /// Título del modal (p. ej. «Novedades en v2.2.1»).
  final String title;

  /// Bullets en lenguaje de producto para el usuario del negocio.
  final List<String> items;
}

/// Catálogo estático de novedades por versión publicada.
///
/// Al cerrar una funcionalidad notable o publicar release, actualizar aquí.
/// Ver `docs/RELEASE_NOTES.md`.
class AppReleaseNotes {
  AppReleaseNotes._();

  /// Todas las novedades publicadas; el orden en esta lista no importa (se ordena al mostrar).
  static const List<AppReleaseNote> _catalog = [
    AppReleaseNote(
      versionKey: '2.8.3+39',
      title: 'Novedades en v2.8.3',
      items: [
        'Arqueo de inventario: al guardar verás un aviso de carga mientras se actualiza el stock; en móvil, tras confirmar el descuento vuelves al resumen del arqueo.',
        'Arqueo de inventario: el resumen muestra ventas y utilidad estimadas del periodo (textos más claros que «faltantes»).',
        'Cuentas: puedes designar cualquier cuenta activa (efectivo o banco) como caja mayor del negocio.',
        'Cobra diarios: al pagar una cuota puedes registrar un monto mayor o menor al sugerido; las cuotas restantes se recalculan y si cubres todo el saldo el préstamo queda liquidado.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.8.2+38',
      title: 'Novedades en v2.8.2',
      items: [
        'Cierre de caja: si el saldo esperado de una cuenta (por ejemplo el banco) queda en negativo, ya puedes cerrar registrando tu efectivo real sin el aviso de «efectivo no puede ser negativo».',
        'Cierre de caja: las transferencias de saldo entre tus cuentas ya no se cuentan como gasto en el resumen; se reflejan en «Ingresos» como movimiento neto.',
        'Cierre de caja: textos más claros en el resumen y en la cuenta bancaria del turno (el saldo esperado ahora dice «según movimientos»).',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.8.1+37',
      title: 'Novedades en v2.8.1',
      items: [
        'Arqueo de inventario (Inventario → acciones rápidas): abre un periodo con conteo inicial, registra compras con normalidad y al cerrar compara con el conteo físico para estimar ventas y utilidad del periodo.',
        'Semana a semana: el costo de lo vendido (CMV) usa el costo guardado al registrar cada venta; las ventas antiguas siguen estimándose con el catálogo actual.',
        'Fiados: al crear o ampliar un fiado se guarda el costo de mercancía; al liquidar, ese costo pasa a la venta del historial.',
        'Extractos trimestrales: PDF más estable con muchas transacciones y generación en segundo plano para no bloquear la pantalla.',
        'Catálogo de precios (Productos): aviso de carga mientras se prepara el PDF.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.8.0+36',
      title: 'Novedades en v2.8.0',
      items: [
        'Compras: debes elegir un proveedor en el resumen (buscador + botón + para crear uno nuevo). Al confirmar, la deuda con ese proveedor sube y el pago sale solo de las cuentas que indiques.',
        'Compras: edita cantidad, presentación y costo de cada línea con el ícono de lápiz antes de cargar al inventario.',
        'Extractos trimestrales (Inventario → Otras acciones → Extractos): PDF de ventas o compras por trimestre calendario cerrado.',
        'El extracto de compras incluye el nombre del proveedor en el detalle de cada compra del periodo.',
        'Semana a semana: pantalla renovada en móvil y web, con ayuda al tocar cada métrica.',
        'Mejoras de tamaño y proporción en web para el resumen de compra y la hoja de surtido.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.7.2+35',
      title: 'Novedades en v2.7.2',
      items: [
        'Al entrar a la app, si tienes turno abierto y ya pasó la hora del recordatorio de cierre, verás un aviso para ir directo a Cierre de caja (dueño).',
        'Inventario: accesos rápidos agrupados en «Acciones rápidas» y «Otras acciones» según tu rol; mismo acceso a Deudores, cierre, semana, productos, proveedores, gastos y cobra diario.',
        'Panel de cuentas en Inventario más compacto para dejar más espacio a los accesos del negocio.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.7.1+34',
      title: 'Novedades en v2.7.1',
      items: [
        'Buscador unificado con panel desplegable en ventas, nuevo fiado y líneas de compra: escribe, elige en la lista y el campo se limpia para seguir.',
        'Selector de cantidad [−] y [+] compartido en el carrito de ventas, líneas de fiado y compras.',
        'Al crear un fiado buscas al deudor por nombre (como en ventas) en lugar de una lista desplegable; el botón + sigue sirviendo para dar de alta uno nuevo.',
        'Ayuda in-app ampliada: Cobra diarios, migración de productos, costo por unidad base y promedio ponderado en compras.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.7.0+33',
      title: 'Novedades en v2.7.0',
      items: [
        'Ventas más rápidas con atajos inteligentes: verás una fila única de chips con recientes de hoy y top de la semana.',
        'Los atajos ahora guardan presentación y temperatura para agregar al carrito con menos pasos, incluso en productos dual.',
        'Permisos de ayudantes ampliados y mejor organización visual en la gestión de accesos.',
        'Mejoras en fiados/deudas: registro de pago total, exportes y ajustes de experiencia en detalle y listados.',
        'Ajustes de estabilidad en costos ponderados, cuentas financieras y migración de productos legacy.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.6.1+32',
      title: 'Novedades en v2.6.1',
      items: [
        'Cobra diarios: el interés se calcula por cuota sobre el capital prestado (ej. 500.000 al 10 % → 50.000 de interés en cada cuota).',
        'Al crear préstamo: el plazo (días, semanas o meses) define cuántas cuotas hay; ya no hay un campo aparte de número de cuotas.',
        'Modo «Sin porcentaje»: indicas el total a cobrar y el plan reparte ese monto sin interés; el campo de % no aparece.',
        'Cuenta de desembolso preseleccionada; detalle con carga más clara, pago de cuota vigente y abono rápido si solo tienes una cuenta.',
        'Búsqueda de deudores en Cobra diarios y campos de formulario con el mismo estilo visual.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.6.0+31',
      title: 'Novedades en v2.6.0',
      items: [
        'Cobra diarios: préstamos en efectivo, desembolso desde cuenta y registro de abonos.',
        'Deudores con dirección, teléfono, ubicación (Maps) y enlace a WhatsApp.',
        'Exporta PDF del estado de cuenta con plan de cuotas y abonos.',
        'Permisos por ayudante: el dueño activa o desactiva accesos desde Inventario → Ayudantes.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.5.1+30',
      title: 'Novedades en v2.5.1',
      items: [
        'Cierre de caja con caja menor operativa: al abrir transfieres un fondo desde la caja mayor a la caja del turno.',
        'Conciliación bancaria al cerrar: eliges una cuenta banco del día y comparas el saldo de tu app con lo registrado.',
        'Reglas de apertura: tras un cierre normal abres al día siguiente; si cierras un turno vencido de ayer, puedes abrir el turno de hoy el mismo día.',
        'Ventas en efectivo solo en la caja menor del turno; el efectivo contado vuelve a la caja mayor al cerrar.',
        'Historial de los últimos cierres con acceso al Reporte Z desde la pantalla de caja.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.5.0+29',
      title: 'Novedades en v2.5.0',
      items: [
        'Cierre de caja del día: abre un turno, opera ventas y compras, y cierra con arqueo en tres pasos.',
        'Reporte Z en PDF al cerrar (ventas, gastos, movimientos y diferencias de arqueo).',
        'Caja mayor: marca una cuenta de efectivo como referencia principal del turno.',
        'Ventas y compras requieren turno abierto del día; si quedó abierto desde ayer, debes cerrarlo primero.',
        'Recordatorio configurable: notificación en el celular o banner en inventario a la hora que elijas.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.4.1+28',
      title: 'Novedades en v2.4.1',
      items: [
        'El buscador de ventas se vacía de forma más fiable al agregar un producto, para registrar el siguiente sin limpiar a mano.',
        'Escáner de código de barras con recuadro guía en la cámara (al configurar una presentación y al vender en móvil).',
        'Al escanear un código: si el producto tiene una sola presentación vendible se agrega al carrito; si tiene varias, se abre la venta con esa presentación ya elegida.',
        'El PDF de catálogo de precios (pestaña Productos) incluye solo productos con stock mayor a 1.',
        'Al editar precios en una presentación, el margen estimado se actualiza al escribir; la calculadora de stock redistribuye si el total ya no coincide con el desglose guardado.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.4.0+27',
      title: 'Novedades en v2.4.0',
      items: [
        'Ayuda integrada: en Inventario toca el icono ? para buscar cómo usar Deudores, Ventas, Cuentas y el resto de funciones; filtros por módulo e imágenes que puedes ampliar.',
        'En Productos puedes compartir o descargar un PDF con el catálogo de precios de venta de productos con stock mayor a 1 (sin costos ni stock).',
        'En la pantalla de fiados de un cliente, exporta el PDF del saldo pendiente desde la tarjeta superior (móvil: compartir; web: descargar).',
        'Mejoras en botones y entrega de PDFs en web y móvil.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.3.0+26',
      title: 'Novedades en v2.3.0',
      items: [
        'Al actualizar la app verás un resumen de novedades; también puedes consultarlo tocando la versión (v…) en la barra de usuario del inicio.',
        'Historial de novedades en la app: toca la versión en inicio y consulta todas las versiones en «Novedades de la app».',
        'El buscador de ventas se vacía solo al agregar un producto.',
        'En confirmar venta puedes indicar «Pagó con» y ver el vuelto o faltante (solo informativo).',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.2.1+25',
      title: 'Novedades en v2.2.1',
      items: [
        'El buscador de ventas se vacía solo al agregar un producto, para que puedas registrar el siguiente más rápido.',
        'En confirmar venta puedes indicar «Pagó con» y ver el vuelto o faltante (solo informativo, no cambia el cobro registrado).',
        'Mejoras de estabilidad y ajustes en pantallas de inventario y ventas.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.1.1+23',
      title: 'Novedades en v2.1.1',
      items: [
        'Resumen «Semana a semana» alineado entre móvil y web.',
        'Ajustes de filtros en pantallas de historial.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.0.0+20',
      title: 'Novedades en v2.0',
      items: [
        'Productos configurables con presentaciones de venta propias.',
        'Tarjetas de inventario rediseñadas (presentaciones, precios y reabastecer).',
        'Detalle de venta y compra en pantalla completa desde el historial.',
        'Filtros ampliados en historial de ventas (producto, categoría, cuenta, ayudante).',
        'Ventas en una sola pantalla: búsqueda, carrito y cobro.',
        'Código de barras opcional por presentación.',
        'Colores y estilos unificados en toda la app.',
      ],
    ),
  ];

  /// Catálogo completo para la pantalla historial (más reciente primero).
  static List<AppReleaseNote> get catalogSortedDesc {
    final copy = List<AppReleaseNote>.from(_catalog);
    copy.sort(
      (a, b) => compareReleaseVersionKeysDesc(a.versionKey, b.versionKey),
    );
    return copy;
  }

  /// Notas para [versionKey], o `null` si no hay entrada (no se muestra modal).
  static AppReleaseNote? forVersionKey(String versionKey) {
    final key = versionKey.trim();
    for (final note in _catalog) {
      if (note.versionKey == key) return note;
    }
    return null;
  }
}
