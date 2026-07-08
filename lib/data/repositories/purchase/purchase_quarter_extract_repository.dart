import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Orquesta lecturas Firestore y agregación para extracto trimestral de compras.
class PurchaseQuarterExtractRepository {
  PurchaseQuarterExtractRepository({
    required PurchaseRepository purchaseRepository,
    required UserSessionStorageService userSessionStorage,
  }) : _purchaseRepository = purchaseRepository,
       _userSessionStorage = userSessionStorage;

  final PurchaseRepository _purchaseRepository;
  final UserSessionStorageService _userSessionStorage;

  /// Carga compras y detalles del trimestre **[start, end)** y compone el DTO.
  Future<PurchaseQuarterExtractData> buildForQuarter(
    QuarterPeriod quarter,
  ) async {
    final (start, end) = quarterRangeForPeriod(quarter);
    final generatedAt = DateTime.now();

    final purchases = await _purchaseRepository.getPurchases(
      startInclusive: start,
      endExclusive: end,
    );

    final detailLists = await Future.wait(
      purchases.map((p) => _purchaseRepository.getPurchaseDetails(p.id)),
    );
    final allDetails = detailLists.expand((e) => e).toList();

    return composePurchaseQuarterExtractData(
      quarter: quarter,
      generatedAt: generatedAt,
      businessDisplayName: _userSessionStorage.userName,
      purchases: purchases,
      allDetails: allDetails,
    );
  }
}
