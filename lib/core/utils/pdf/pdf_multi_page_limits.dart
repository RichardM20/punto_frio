/// Estima `maxPages` para [pw.MultiPage] según filas de tabla.
///
/// El paquete `pdf` limita por defecto a 20 páginas y lanza
/// [TooManyPagesException] en modo debug si se supera.
int pdfMultiPageMaxPagesForTableRows(
  int rowCount, {
  int minPages = 20,
  int maxCap = 1000,
  int fixedContentPages = 2,
}) {
  const rowsPerPage = 40;
  final tablePages = rowCount <= 0 ? 0 : (rowCount / rowsPerPage).ceil();
  final estimated = fixedContentPages + tablePages + 2;
  return estimated.clamp(minPages, maxCap);
}
