import 'package:punto_frio_donde_angel/data/models/debt/create_debt_line_input.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';

/// Costo COP de una línea de carrito al momento del alta (`unitsToDeduct × costo unitario`).
int saleLineCostCop(CartItemModel item) =>
    item.unitsToDeduct * item.product.costPerUnitFromBox;

/// Suma el costo de mercancía de varias líneas de carrito (COP).
int totalSaleCostCopFromItems(Iterable<CartItemModel> items) => items.fold<int>(
  0,
  (sum, item) => sum + saleLineCostCop(item),
);

/// Suma el costo congelado de líneas de fiado al crear la deuda.
int totalDebtCostCopFromLines(Iterable<CreateDebtLineInput> lines) =>
    lines.fold<int>(
      0,
      (sum, line) => sum + saleLineCostCop(line.toCartItemForStockValidation()),
    );
