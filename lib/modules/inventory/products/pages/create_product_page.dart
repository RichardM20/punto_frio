import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/product.dart';

/// Pantalla principal del flujo **Configurar producto** (seis secciones + guardar).
///
/// Requiere [ProductConfigureController] vía binding. Persistencia: [ProductConfigureController.saveProduct].
class CreateProductPage extends GetView<ProductConfigureController> {
  const CreateProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesignColors.background,
      appBar: AppBar(
        title: Obx(
          () => Text(
            controller.isEditing ? 'Editar producto' : 'Configurar producto',
          ),
        ),
        backgroundColor: AppDesignColors.primary,
        foregroundColor: AppDesignColors.onPrimary,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoadingProduct.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            spacing: 12,
            children: [
              ExpandableSectionCard(
                icon: Icons.assignment_turned_in,
                title: 'Datos Básicos',
                initiallyExpanded: true,
                child: const BasicDataCard(),
              ),
              const ExpandableSectionCard(
                icon: Icons.payments_outlined,
                title: 'Costos del producto',
                initiallyExpanded: false,
                child: ProductCostCard(),
              ),
              const ExpandableSectionCard(
                icon: Icons.tune,
                title: 'Atributos de Variación',
                child: VariationAttributesCard(),
              ),
              Obx(
                () => ExpandableSectionCard(
                  icon: Icons.layers_outlined,
                  title: controller.presentationsSectionTitleValue,
                  trailing: TextButton.icon(
                    onPressed: openAddPresentationSheet,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('AÑADIR'),
                    style: TextButton.styleFrom(
                      backgroundColor: AppDesignColors.primaryLight,
                      foregroundColor: AppDesignColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  child: const ListPresentationCard(),
                ),
              ),
              const ExpandableSectionCard(
                icon: Icons.calculate_outlined,
                title: 'Calculadora de Stock',
                child: CalculateStockCard(),
              ),
              const ExpandableSectionCard(
                icon: Icons.trending_up,
                title: 'Ganancias por presentación',
                child: PresentationProfitsCard(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      }),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Obx(
            () => PrimaryButton(
              color: AppDesignColors.primary,
              label: controller.isEditing
                  ? 'Actualizar producto'
                  : 'Guardar producto',
              icon: Icons.save,
              isLoading: controller.isSaving.value,
              onPressed: controller.isSaving.value
                  ? null
                  : controller.saveProduct,
            ),
          ),
        ),
      ),
    );
  }
}
