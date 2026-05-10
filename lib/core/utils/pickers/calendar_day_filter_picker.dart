import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Abre [showDatePicker] con opciones unificadas para filtrar listados por día
/// (historial de ventas, compras, etc.).
///
/// Retorna el día elegido en hora local **sin** componente de hora, o `null` si cancela.
///
/// Parámetros:
/// [initialDate] - Día mostrado al abrir (típicamente el filtro actual).
/// [firstDate] - Límite inferior; por defecto 1 ene 2020.
/// [lastDate] - Límite superior; por defecto hoy (no permite fechas futuras).
Future<DateTime?> pickCalendarDayForFilter(
  BuildContext context, {
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate ?? DateTime(2020),
    lastDate: lastDate ?? DateTime.now(),
    locale: Get.locale ?? const Locale('es'),
  );
  if (picked == null) return null;
  return DateTime(picked.year, picked.month, picked.day);
}
