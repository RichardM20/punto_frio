import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/product.dart';

/// Lista reactiva de [ProductConfigureController.presentations] con [SalesPresentationCard].
///
/// Vacía: mensaje para usar «AÑADIR». Edición: [openAddPresentationSheet].
class ListPresentationCard extends GetView<ProductConfigureController> {
  const ListPresentationCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Obx(() {
        final items = c.presentations;
        if (items.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border.all(color: AppDesignColors.outlineVariant),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'No hay presentaciones. Toca «AÑADIR» para crear una.',
                textAlign: TextAlign.center,
                style: AppDesignTextStyles.regularInter12(AppDesignColors.hint),
              ),
            ),
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox.shrink(),
          itemBuilder: (context, index) {
            final p = items[index];
            return SalesPresentationCard(
              nombre: p.name,
              conversion: p.conversionFactor,
              costoPresentacionCop: p.costPresentationCop(c.costPerBaseUnitCop),
              precioFrioCop: p.priceColdCop,
              precioClimaCop: p.priceAmbientCop,
              precioUnicoCop: p.priceSingleCop,
              showPrecioFrio: c.showPrecioFrio,
              showPrecioClima: c.showPrecioClima,
              showPrecioUnico: c.showPrecioUnico,
              conversionSuffix: c.conversionSuffix,
              barcode: p.barcode,
              onDelete: () => c.removePresentationAt(index),
              onEdit: () => openAddPresentationSheet(editIndex: index),
            );
          },
        );
      }),
    );
  }
}
