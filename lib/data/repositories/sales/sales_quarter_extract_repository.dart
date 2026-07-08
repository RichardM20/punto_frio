import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Orquesta lecturas Firestore y agregación para extracto trimestral de ventas.
class SalesQuarterExtractRepository {
  SalesQuarterExtractRepository({
    required SalesRepository salesRepository,
    required UserSessionStorageService userSessionStorage,
  }) : _salesRepository = salesRepository,
       _userSessionStorage = userSessionStorage;

  final SalesRepository _salesRepository;
  final UserSessionStorageService _userSessionStorage;

  /// Carga ventas y detalles del trimestre **[start, end)** y compone el DTO.
  Future<SalesQuarterExtractData> buildForQuarter(QuarterPeriod quarter) async {
    final (start, end) = quarterRangeForPeriod(quarter);
    final generatedAt = DateTime.now();

    final sales = await _salesRepository.getSales(
      startInclusive: start,
      endExclusive: end,
    );

    final detailsBySale = await Future.wait(
      sales.map((s) => _salesRepository.getSaleDetails(s.id)),
    );

    return composeSalesQuarterExtractData(
      quarter: quarter,
      generatedAt: generatedAt,
      businessDisplayName: _userSessionStorage.userName,
      sales: sales,
      detailsBySale: detailsBySale,
    );
  }
}
