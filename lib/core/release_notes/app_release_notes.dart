/// Notas de novedades mostradas una vez por clave `X.Y.Z+build` en el home.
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

  static const List<AppReleaseNote> _catalog = [
    AppReleaseNote(
      versionKey: '2.4.0+27',
      title: 'Novedades en v2.4.0',
      items: [
        'Ayuda integrada: en Inventario toca el icono ? para buscar cómo usar Deudores, Ventas, Cuentas y el resto de funciones; filtros por módulo e imágenes que puedes ampliar.',
        'En Productos puedes compartir o descargar un PDF con el catálogo de precios de venta (sin costos ni stock).',
        'En la pantalla de fiados de un cliente, exporta el PDF del saldo pendiente desde la tarjeta superior (móvil: compartir; web: descargar).',
        'Mejoras en botones y entrega de PDFs en web y móvil.',
      ],
    ),
    AppReleaseNote(
      versionKey: '2.3.0+26',
      title: 'Novedades en v2.3.0',
      items: [
        'Al actualizar la app verás un resumen de novedades; también puedes consultarlo tocando la versión (v…) en la barra de usuario del inicio.',
        'Historial de novedades guardado en el dispositivo: cada versión confirmada queda en expandibles en «Novedades de la app».',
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
  ];

  /// Notas para [versionKey], o `null` si no hay entrada (no se muestra modal).
  static AppReleaseNote? forVersionKey(String versionKey) {
    final key = versionKey.trim();
    for (final note in _catalog) {
      if (note.versionKey == key) return note;
    }
    return null;
  }
}
