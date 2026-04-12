import 'package:cloud_firestore/cloud_firestore.dart';

/// Convierte un campo de fecha leído de Firestore a [DateTime] sin `as Timestamp`.
///
/// En **web**, el SDK puede entregar un objeto JS ([LegacyJavaScriptObject]) que no
/// cumple `is Timestamp` en Dart; aquí se prueba [Timestamp], mapa estándar y
/// acceso dinámico a `toDate()` / `seconds`+`nanoseconds` como en el Timestamp JS.
DateTime? dateTimeFromFirestoreField(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) {
    return _dateTimeFromFirestoreNum(value);
  }
  if (value is num) {
    return _dateTimeFromFirestoreNum(value.toInt());
  }
  if (value is Map) {
    final m = Map<String, dynamic>.from(value);
    final sec = m['seconds'] ?? m['_seconds'];
    final nano = m['nanoseconds'] ?? m['_nanoseconds'] ?? 0;
    if (sec is num) {
      final ni = nano is num ? nano.toInt() : 0;
      return Timestamp(sec.toInt(), ni).toDate();
    }
  }

  // Web: Timestamp JS con .toDate() → a veces devuelve DateTime ya convertido.
  try {
    final dynamic v = value;
    final dynamic r = v.toDate();
    if (r is DateTime) return r;
  } catch (_) {}

  // Web: propiedades seconds / nanoseconds (API de Firestore JS).
  try {
    final dynamic v = value;
    final dynamic sec = v.seconds;
    final dynamic nano = v.nanoseconds ?? 0;
    if (sec is num) {
      final n = nano is num ? nano.toInt() : 0;
      return Timestamp(sec.toInt(), n).toDate();
    }
  } catch (_) {}

  return null;
}

DateTime _dateTimeFromFirestoreNum(int n) {
  // Timestamps en segundos ~1e9; en ms ~1e12+
  if (n > 100000000000) {
    return DateTime.fromMillisecondsSinceEpoch(n);
  }
  return DateTime.fromMillisecondsSinceEpoch(n * 1000);
}
