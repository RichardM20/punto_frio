/// Estado del documento en `inventory_periods`.
enum InventoryPeriodStatus {
  open('open'),
  closed('closed');

  const InventoryPeriodStatus(this.value);

  final String value;

  static InventoryPeriodStatus fromFirestore(String? raw) {
    return switch (raw) {
      'closed' => InventoryPeriodStatus.closed,
      _ => InventoryPeriodStatus.open,
    };
  }
}
