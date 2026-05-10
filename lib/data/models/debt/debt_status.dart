/// Estado persistible de un documento en [collectionNameDebts].
enum DebtStatus {
  open('open'),
  paid('paid');

  const DebtStatus(this.value);

  /// Valor en Firestore (`open` | `paid`).
  final String value;

  /// Parse desde string; desconocido se trata como [DebtStatus.open].
  static DebtStatus fromString(String? raw) {
    switch (raw) {
      case 'paid':
        return DebtStatus.paid;
      default:
        return DebtStatus.open;
    }
  }
}
