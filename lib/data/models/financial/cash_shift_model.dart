import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/data/models/financial/cash_shift_status.dart';
import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/cash_shift_operating_utils.dart';

/// Turno de caja (`cash_shifts`): apertura, movimientos del período y cierre con arqueo.
class CashShiftModel {
  const CashShiftModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.openedBy,
    required this.openedByName,
    required this.openedAt,
    required this.mainAccountId,
    required this.openingBalances,
    this.operatingOpenings = const {},
    this.bankOperatingAccountId,
    this.bankOpeningBalanceCop,
    this.bankExpectedClosingCop,
    this.bankClosingBalanceCop,
    this.bankVarianceCop,
    this.closedAt,
    this.expectedClosing = const {},
    this.countedClosing = const {},
    this.variances = const {},
    this.notes,
    this.closedBy,
    this.closedByName,
  });

  final String id;
  final String userId;
  final CashShiftStatus status;
  final String openedBy;
  final String openedByName;
  final DateTime? openedAt;
  final String mainAccountId;

  /// Saldos COP al abrir turno (legacy: todas las cajas; nuevo: menores + banco).
  final Map<String, int> openingBalances;

  /// Fondos transferidos desde caja mayor a cajas menores al abrir el turno.
  final Map<String, int> operatingOpenings;

  /// Cuenta bancaria única operativa del turno (cobros/pagos digitales).
  final String? bankOperatingAccountId;

  /// Saldo de apertura según app bancaria / extracto (snapshot).
  final int? bankOpeningBalanceCop;

  /// Conciliación bancaria al cierre (persistido en turno cerrado).
  final int? bankExpectedClosingCop;
  final int? bankClosingBalanceCop;
  final int? bankVarianceCop;

  final DateTime? closedAt;
  final Map<String, int> expectedClosing;
  final Map<String, int> countedClosing;
  final Map<String, int> variances;
  final String? notes;
  final String? closedBy;
  final String? closedByName;

  bool get isOpen => status == CashShiftStatus.open;

  /// Turno con modelo caja mayor/menor (menores explícitas en apertura).
  bool get usesOperatingOpenings => operatingOpenings.isNotEmpty;

  /// Ids de cajas menores abiertas en este turno (vacío en turnos legacy).
  Set<String> get operatingCashAccountIds => operatingOpenings.keys.toSet();

  /// Saldos iniciales para [CashShiftLedgerService] (menores + banco o legacy).
  Map<String, int> ledgerOpeningBalances() => cashShiftLedgerOpeningBalances(
    openingBalances: openingBalances,
    operatingOpenings: operatingOpenings,
    bankOperatingAccountId: bankOperatingAccountId,
    bankOpeningBalanceCop: bankOpeningBalanceCop,
  );

  factory CashShiftModel.fromMap(Map<String, dynamic> data) {
    final id = data['id'] as String?;
    if (id == null || id.isEmpty) {
      throw ArgumentError('Mapa de turno sin id válido');
    }
    final bankId = (data['bank_operating_account_id'] as String?)?.trim();
    return CashShiftModel(
      id: id,
      userId: data['user_id'] as String? ?? '',
      status: CashShiftStatus.fromValue(data['status'] as String?),
      openedBy: data['opened_by'] as String? ?? '',
      openedByName: data['opened_by_name'] as String? ?? '',
      openedAt: dateTimeFromFirestoreField(data['opened_at']),
      mainAccountId: data['main_account_id'] as String? ?? '',
      openingBalances: copMapFromFirestore(data['opening_balances']),
      operatingOpenings: copMapFromFirestore(data['operating_openings']),
      bankOperatingAccountId: bankId?.isEmpty == true ? null : bankId,
      bankOpeningBalanceCop: _optionalInt(data['bank_opening_balance_cop']),
      bankExpectedClosingCop: _optionalInt(data['bank_expected_closing_cop']),
      bankClosingBalanceCop: _optionalInt(data['bank_closing_balance_cop']),
      bankVarianceCop: _optionalInt(data['bank_variance_cop']),
      closedAt: dateTimeFromFirestoreField(data['closed_at']),
      expectedClosing: copMapFromFirestore(data['expected_closing']),
      countedClosing: copMapFromFirestore(data['counted_closing']),
      variances: copMapFromFirestore(data['variances']),
      notes: (data['notes'] as String?)?.trim(),
      closedBy: data['closed_by'] as String?,
      closedByName: data['closed_by_name'] as String?,
    );
  }

  factory CashShiftModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Turno de caja sin datos: ${doc.id}');
    }
    return CashShiftModel.fromMap({...data, 'id': doc.id});
  }

  static int? _optionalInt(dynamic raw) {
    if (raw == null) return null;
    return (raw as num).toInt();
  }

  /// Parsea mapas `account_id → int COP` desde Firestore.
  static Map<String, int> copMapFromFirestore(dynamic raw) {
    if (raw is! Map) return {};
    return raw.map(
      (key, value) => MapEntry(
        key.toString(),
        (value as num?)?.toInt() ?? 0,
      ),
    );
  }
}
