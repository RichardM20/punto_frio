import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sale_detail_model.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sale_shortcut_entry.dart';
import 'package:punto_frio_donde_angel/core/utils/products/configurable_sale_line_utils.dart';

/// Agrega señales en ranking semanal por `unitsDeducted` y recencia.
List<SaleShortcutEntry> aggregateWeeklyTopShortcuts(
  Iterable<SaleShortcutSignal> signals, {
  int limit = 5,
}) {
  final byKey = <String, SaleShortcutEntry>{};
  for (final signal in signals) {
    if (!_isCountableSignal(signal)) continue;
    final units = signal.unitsDeducted;
    final key = signal.toEntry(score: units).lineKey;
    final existing = byKey[key];
    if (existing == null) {
      byKey[key] = signal.toEntry(score: units);
      continue;
    }
    final mergedScore = existing.score + units;
    final latest = _latest(existing.lastSoldAt, signal.soldAt);
    byKey[key] = existing.copyWith(score: mergedScore, lastSoldAt: latest);
  }
  return _sortWeeklyTop(byKey.values, limit: limit);
}

/// Fusiona señales nuevas sobre un ranking semanal existente.
List<SaleShortcutEntry> mergeWeeklyShortcutEntries({
  required List<SaleShortcutEntry> existing,
  required Iterable<SaleShortcutSignal> signals,
  int limit = 5,
}) {
  final merged = <SaleShortcutEntry>[...existing];
  for (final signal in signals) {
    if (!_isCountableSignal(signal)) continue;
    final key = signal.toEntry(score: signal.unitsDeducted).lineKey;
    final index = merged.indexWhere((e) => e.lineKey == key);
    if (index == -1) {
      merged.add(signal.toEntry(score: signal.unitsDeducted));
      continue;
    }
    final prev = merged[index];
    merged[index] = prev.copyWith(
      productName: signal.productName,
      presentationName: signal.presentationName ?? prev.presentationName,
      score: prev.score + signal.unitsDeducted,
      lastSoldAt: _latest(prev.lastSoldAt, signal.soldAt),
    );
  }
  return _sortWeeklyTop(merged, limit: limit);
}

/// Antepone líneas recientes del día, sin duplicar claves.
List<SaleShortcutEntry> mergeTodayRecentShortcutEntries({
  required List<SaleShortcutEntry> existing,
  required Iterable<SaleShortcutSignal> signals,
  int limit = 8,
}) {
  final out = <SaleShortcutEntry>[];
  final seen = <String>{};

  void addEntry(SaleShortcutEntry entry) {
    if (entry.productId.isEmpty) return;
    if (entry.salePresentationId.trim().isEmpty) return;
    if (seen.contains(entry.lineKey)) return;
    seen.add(entry.lineKey);
    out.add(entry);
  }

  for (final signal in signals) {
    if (!_isCountableSignal(signal)) continue;
    addEntry(signal.toEntry(score: signal.unitsDeducted));
    if (out.length >= limit) return out;
  }
  for (final entry in existing) {
    addEntry(entry);
    if (out.length >= limit) break;
  }
  return out;
}

/// Límites de la fila única de atajos en ventas (3 recientes + 3 semanales).
const int salesShortcutRecentDisplayLimit = 3;
const int salesShortcutWeeklyDisplayLimit = 3;
const int salesShortcutDisplayTotalLimit =
    salesShortcutRecentDisplayLimit + salesShortcutWeeklyDisplayLimit;

/// Lista única para la UI: hasta 3 recientes de hoy + hasta 3 top semanal sin repetir.
List<SaleShortcutEntry> mergeSalesShortcutDisplayEntries({
  required List<SaleShortcutEntry> todayRecent,
  required List<SaleShortcutEntry> weeklyTop,
  int recentLimit = salesShortcutRecentDisplayLimit,
  int weeklyLimit = salesShortcutWeeklyDisplayLimit,
}) {
  final out = <SaleShortcutEntry>[];
  final seen = <String>{};

  void add(SaleShortcutEntry entry) {
    if (entry.salePresentationId.trim().isEmpty) return;
    if (seen.contains(entry.lineKey)) return;
    seen.add(entry.lineKey);
    out.add(entry);
  }

  var recentAdded = 0;
  for (final entry in todayRecent) {
    if (recentAdded >= recentLimit) break;
    final before = out.length;
    add(entry);
    if (out.length > before) recentAdded++;
  }

  var weeklyAdded = 0;
  for (final entry in weeklyTop) {
    if (weeklyAdded >= weeklyLimit) break;
    final before = out.length;
    add(entry);
    if (out.length > before) weeklyAdded++;
  }

  return out;
}

/// Filtra atajos cuyo producto/presentación ya no es vendible en inventario.
List<SaleShortcutEntry> filterValidSaleShortcuts({
  required List<SaleShortcutEntry> shortcuts,
  required List<ProductModel> products,
}) {
  final byId = {for (final p in products) p.id: p};
  final out = <SaleShortcutEntry>[];
  for (final entry in shortcuts) {
    if (entry.salePresentationId.trim().isEmpty) continue;
    final product = byId[entry.productId];
    if (product == null) continue;
    if (!_isShortcutSellable(entry: entry, product: product)) continue;
    out.add(entry);
  }
  return out;
}

bool _isCountableSignal(SaleShortcutSignal signal) {
  return signal.productId.isNotEmpty &&
      signal.salePresentationId.trim().isNotEmpty &&
      signal.unitsDeducted > 0;
}

List<SaleShortcutEntry> _sortWeeklyTop(
  Iterable<SaleShortcutEntry> entries, {
  required int limit,
}) {
  final list = entries.toList()
    ..sort((a, b) {
      final scoreCmp = b.score.compareTo(a.score);
      if (scoreCmp != 0) return scoreCmp;
      final aTime = a.lastSoldAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.lastSoldAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
  if (list.length <= limit) return list;
  return list.sublist(0, limit);
}

DateTime _latest(DateTime? a, DateTime b) {
  if (a == null) return b;
  return a.isAfter(b) ? a : b;
}

/// Etiqueta de chip de atajo; incluye temperatura solo en productos dual.
String salesShortcutChipLabel({
  required SaleShortcutEntry entry,
  required ProductModel product,
}) {
  final base = entry.chipLabel;
  if (!saleLineNeedsTemperatureStep(product)) return base;
  return '$base · ${entry.temperatureEnum.label}';
}

bool _isShortcutSellable({
  required SaleShortcutEntry entry,
  required ProductModel product,
}) {
  final presId = entry.salePresentationId.trim();
  final pick = salePresentationPickById(
    product: product,
    temperature: entry.temperatureEnum,
    presentationId: presId,
  );
  return pick != null;
}

/// Construye señales desde líneas del carrito al confirmar venta.
List<SaleShortcutSignal> saleShortcutSignalsFromCart(
  List<CartItemModel> items,
  DateTime soldAt,
) {
  final out = <SaleShortcutSignal>[];
  for (final item in items) {
    final presId = item.salePresentationId?.trim();
    if (presId == null || presId.isEmpty) continue;
    out.add(
      SaleShortcutSignal(
        productId: item.product.id,
        productName: item.product.name,
        temperature: item.temperature.value,
        salePresentationId: presId,
        unitsDeducted: item.unitsToDeduct,
        soldAt: soldAt,
        presentationName: item.presentationDisplayName,
      ),
    );
  }
  return out;
}

/// Construye señal desde detalle histórico; `null` si no hay presentación.
SaleShortcutSignal? saleShortcutSignalFromDetail(
  SaleDetailModel detail,
  DateTime soldAt,
) {
  final presId = detail.salePresentationId?.trim();
  if (presId == null || presId.isEmpty) return null;
  if (detail.productId.isEmpty) return null;

  return SaleShortcutSignal(
    productId: detail.productId,
    productName: detail.productName,
    temperature: detail.temperature,
    salePresentationId: presId,
    unitsDeducted: detail.unitsDeducted > 0
        ? detail.unitsDeducted
        : detail.quantity,
    soldAt: soldAt,
    presentationName: detail.presentationName,
  );
}
