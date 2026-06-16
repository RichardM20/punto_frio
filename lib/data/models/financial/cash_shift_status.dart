/// Estado persistible de un documento en [collectionNameCashShifts].
enum CashShiftStatus {
  open('open'),
  closed('closed');

  const CashShiftStatus(this.value);

  /// Valor en Firestore (`open` | `closed`).
  final String value;

  static CashShiftStatus fromValue(String? raw) {
    switch (raw) {
      case 'closed':
        return CashShiftStatus.closed;
      default:
        return CashShiftStatus.open;
    }
  }
}
