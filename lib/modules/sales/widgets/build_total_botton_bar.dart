import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class BuildTotalBottonBar extends GetView<SalesController> {
  const BuildTotalBottonBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: Colors.transparent),
        child: SafeArea(
          child: InkWell(
            onTap: () => Get.bottomSheet<void>(
              const SalesSummary(),
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: BoxDecoration(
                color: AppDesignColors.onSuccess,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.shopping_cart,
                        color: AppDesignColors.onPrimary,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Ver detalle',
                        style: AppDesignTextStyles.boldInter14(
                          AppDesignColors.onPrimary,
                        ),
                      ),
                    ],
                  ),
                  Obx(
                    () => Text(
                      'TOTAL: ${controller.totalSales.toCOP}',
                      style: AppDesignTextStyles.boldInter18(
                        AppDesignColors.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
