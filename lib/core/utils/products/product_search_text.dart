/// Normaliza para búsqueda insensible a mayúsculas y tildes comunes en español.
String foldSpanishSearch(String s) {
  var o = s.toLowerCase().trim();
  const pairs = <String, String>{
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ñ': 'n',
    'Á': 'a',
    'É': 'e',
    'Í': 'i',
    'Ó': 'o',
    'Ú': 'u',
    'Ü': 'u',
    'Ñ': 'n',
  };
  for (final e in pairs.entries) {
    o = o.replaceAll(e.key, e.value);
  }
  return o;
}
