import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Fila de línea del carrito en el resumen de compra (editar o eliminar).
class PurchaseReviewCartLineTile extends StatelessWidget {
  const PurchaseReviewCartLineTile({
    super.key,
    required this.index,
    required this.item,
    required this.onEdit,
    required this.onRemove,
  });

  final int index;
  final CartItemModel item;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      color: AppDesignColors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        title: Text(
          item.product.name,
          style: AppDesignTextStyles.boldInter14(),
        ),
        subtitle: Text(purchaseCartLineIngressLabel(item)),
        trailing: Row(
          spacing: 8,
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(100),
              onTap: onEdit,
              child: Icon(Icons.edit_outlined, color: AppDesignColors.primary),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(100),
              onTap: onRemove,
              child: Icon(Icons.delete_outline, color: AppDesignColors.error),
            ),
          ],
        ),
      ),
    );
  }
}
