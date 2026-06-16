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
