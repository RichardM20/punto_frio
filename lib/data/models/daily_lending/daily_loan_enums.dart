/// Perfil de préstamo diario en Firestore `daily_loans/{id}`.
enum DailyLoanInterestMode {
  fixed('fixed'),
  variable('variable');

  const DailyLoanInterestMode(this.value);
  final String value;

  static DailyLoanInterestMode fromString(String? raw) {
    return switch (raw) {
      'variable' => DailyLoanInterestMode.variable,
      _ => DailyLoanInterestMode.fixed,
    };
  }
}

/// Unidad de plazo del préstamo.
enum DailyLoanTermUnit {
  days('days'),
  months('months');

  const DailyLoanTermUnit(this.value);
  final String value;

  static DailyLoanTermUnit fromString(String? raw) {
    return switch (raw) {
      'months' => DailyLoanTermUnit.months,
      _ => DailyLoanTermUnit.days,
    };
  }
}

enum DailyLoanStatus {
  active('active'),
  paid('paid');

  const DailyLoanStatus(this.value);
  final String value;

  static DailyLoanStatus fromString(String? raw) {
    return switch (raw) {
      'paid' => DailyLoanStatus.paid,
      _ => DailyLoanStatus.active,
    };
  }
}
