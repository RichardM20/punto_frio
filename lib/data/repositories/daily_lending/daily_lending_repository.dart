import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Casos de uso de cobra diarios para la UI.
class DailyLendingRepository {
  DailyLendingRepository({
    required DailyLendingFirestoreService service,
    required UserSessionStorageService userSessionStorage,
  }) : _service = service,
       _session = userSessionStorage;

  final DailyLendingFirestoreService _service;
  final UserSessionStorageService _session;

  String get _tenantId => _session.businessUserId;

  /// Filtra por operador si la sesión es ayudante.
  String? get _operatorFilter =>
      _session.role == AppRole.assistant ? _session.userId : null;

  Stream<List<LoanBorrowerModel>> watchBorrowers() {
    return _service
        .watchBorrowers(
          userId: _tenantId,
          operatorUserId: _operatorFilter,
        )
        .map(
          (list) => list
              .map((m) => LoanBorrowerModel.fromMap(m, m['id'] as String? ?? ''))
              .toList(),
        );
  }

  Stream<List<DailyLoanModel>> watchLoans({String? borrowerId}) {
    return _service
        .watchLoans(
          userId: _tenantId,
          operatorUserId: _operatorFilter,
          borrowerId: borrowerId,
        )
        .map(
          (list) => list
              .map((m) => DailyLoanModel.fromMap(m, m['id'] as String? ?? ''))
              .toList(),
        );
  }

  Future<String> createBorrower(CreateLoanBorrowerParams params) {
    return _service.createBorrower(
      userId: _tenantId,
      operatorUserId: _session.userId,
      operatorName: _session.userName,
      params: params,
    );
  }

  Future<void> updateBorrower({
    required String borrowerId,
    required CreateLoanBorrowerParams params,
  }) {
    return _service.updateBorrower(
      userId: _tenantId,
      borrowerId: borrowerId,
      params: params,
    );
  }

  Future<String> createLoan(CreateDailyLoanParams params) {
    return _service.createLoan(
      userId: _tenantId,
      operatorUserId: _session.userId,
      operatorName: _session.userName,
      params: params,
    );
  }

  Future<void> registerPayment(RegisterDailyLoanPaymentParams params) {
    return _service.registerPayment(userId: _tenantId, params: params);
  }

  Future<LoanBorrowerModel?> getBorrower(String borrowerId) async {
    final raw = await _service.getBorrowerMap(
      userId: _tenantId,
      borrowerId: borrowerId,
    );
    if (raw == null) return null;
    return LoanBorrowerModel.fromMap(raw, raw['id'] as String? ?? borrowerId);
  }

  Future<DailyLoanModel?> getLoan(String loanId) async {
    final raw = await _service.getLoanMap(userId: _tenantId, loanId: loanId);
    if (raw == null) return null;
    return DailyLoanModel.fromMap(raw, raw['id'] as String? ?? loanId);
  }

  Future<List<DailyLoanInstallmentModel>> getInstallments(String loanId) async {
    final raw = await _service.getInstallmentMaps(loanId);
    return raw
        .map((m) => DailyLoanInstallmentModel.fromMap(m, m['id'] as String? ?? ''))
        .toList();
  }

  Future<List<DailyLoanPaymentModel>> getPayments(String loanId) async {
    final raw = await _service.getPaymentMaps(loanId);
    return raw
        .map((m) => DailyLoanPaymentModel.fromMap(m, m['id'] as String? ?? ''))
        .toList();
  }

  /// Arma DTO para exportar PDF del préstamo.
  Future<DailyLoanStatementData> buildLoanStatement(String loanId) async {
    final loan = await getLoan(loanId);
    if (loan == null) {
      throw const ValidationFailure('No se encontró el préstamo.');
    }
    final borrower = await getBorrower(loan.borrowerId);
    final installments = await getInstallments(loanId);
    final payments = await getPayments(loanId);
    return DailyLoanStatementData(
      businessDisplayName: _session.userName,
      borrower: borrower,
      loan: loan,
      installments: installments,
      payments: payments.reversed.toList(),
      generatedAt: DateTime.now(),
    );
  }
}
