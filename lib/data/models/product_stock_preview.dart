class ProductStockPreview {
  const ProductStockPreview({
    required this.productName,
    required this.currentStockUnits,
    required this.unitsToDeduct,
  });

  final String productName;
  final int currentStockUnits;
  final int unitsToDeduct;

  int get projectedStockUnits => currentStockUnits - unitsToDeduct;
}
