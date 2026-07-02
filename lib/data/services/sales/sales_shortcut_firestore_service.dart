import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sale_shortcut_entry.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';

/// Respaldo remoto de atajos de venta por usuario y periodo.
///
/// Estructura:
/// `sales_shortcuts/{userId}/weekly/{weekKey}` y `.../daily/{dayKey}`.
class SalesShortcutFirestoreService {
  SalesShortcutFirestoreService({required FirebaseService firebaseService})
    : _firebaseService = firebaseService;

  final FirebaseService _firebaseService;

  static const String weeklySubcollection = 'weekly';
  static const String dailySubcollection = 'daily';

  Future<List<SaleShortcutEntry>?> readWeekly({
    required String userId,
    required String weekKey,
  }) async {
    return _readPeriod(
      userId: userId,
      subcollection: weeklySubcollection,
      periodKey: weekKey,
    );
  }

  Future<List<SaleShortcutEntry>?> readDaily({
    required String userId,
    required String dayKey,
  }) async {
    return _readPeriod(
      userId: userId,
      subcollection: dailySubcollection,
      periodKey: dayKey,
    );
  }

  Future<void> writeWeekly({
    required String userId,
    required String weekKey,
    required List<SaleShortcutEntry> entries,
  }) async {
    await _writePeriod(
      userId: userId,
      subcollection: weeklySubcollection,
      periodKey: weekKey,
      entries: entries,
    );
  }

  Future<void> writeDaily({
    required String userId,
    required String dayKey,
    required List<SaleShortcutEntry> entries,
  }) async {
    await _writePeriod(
      userId: userId,
      subcollection: dailySubcollection,
      periodKey: dayKey,
      entries: entries,
    );
  }

  Future<List<SaleShortcutEntry>?> _readPeriod({
    required String userId,
    required String subcollection,
    required String periodKey,
  }) async {
    final snap = await _firebaseService.firestore
        .collection(collectionNameSalesShortcuts)
        .doc(userId)
        .collection(subcollection)
        .doc(periodKey)
        .get();
    if (!snap.exists) return null;
    final data = snap.data();
    if (data == null) return null;
    final rawEntries = data['entries'];
    if (rawEntries is! List) return null;
    return rawEntries
        .whereType<Map>()
        .map((e) => SaleShortcutEntry.tryFromMap(Map<String, dynamic>.from(e)))
        .whereType<SaleShortcutEntry>()
        .toList();
  }

  Future<void> _writePeriod({
    required String userId,
    required String subcollection,
    required String periodKey,
    required List<SaleShortcutEntry> entries,
  }) async {
    await _firebaseService.firestore
        .collection(collectionNameSalesShortcuts)
        .doc(userId)
        .collection(subcollection)
        .doc(periodKey)
        .set({
          'period_key': periodKey,
          'entries': entries.map((e) => e.toMap()).toList(),
          'updated_at': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }
}
