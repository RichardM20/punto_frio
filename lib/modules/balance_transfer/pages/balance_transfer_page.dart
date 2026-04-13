import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import '../controllers/balance_transfer_controller.dart';

/// Pantalla para mover saldo entre cuentas operativas (reubicación; no es ingreso ni gasto).
class BalanceTransferPage extends GetView<BalanceTransferController> {
  const BalanceTransferPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transferir saldo'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: Get.back,
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxW = LayoutService.maxContentWidth;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxW),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      color: Colors.indigo.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline, color: Colors.indigo.shade800),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Solo reubicas dinero entre tus cuentas. El total '
                                '«Total en cuentas» del inventario no cambia.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.indigo.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(() {
                      final list = controller.accounts;
                      if (list.isEmpty) {
                        return Text(
                          'No hay cuentas activas. Crea al menos dos en Inventario.',
                          style: TextStyle(color: Colors.orange.shade800),
                        );
                      }
                      return CustomDropdownHideUnderline<FinancialAccountModel>(
                        label: 'Cuenta origen',
                        initialValue: controller.fromAccount.value,
                        items: list
                            .map(
                              (a) => DropdownMenuItem(
                                value: a,
                                child: Text(
                                  '${a.name} · ${a.currentBalance.toCOP}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: controller.setFromAccount,
                      );
                    }),
                    const SizedBox(height: 8),
                    Obx(() {
                      final from = controller.fromAccount.value;
                      if (from == null) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Saldo disponible: ${from.currentBalance.toCOP}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    Obx(() {
                      final candidates = controller.toAccountCandidates;
                      if (candidates.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Agrega otra cuenta para poder transferir.',
                            style: TextStyle(color: Colors.orange.shade800),
                          ),
                        );
                      }
                      return CustomDropdownHideUnderline<FinancialAccountModel>(
                        label: 'Cuenta destino',
                        initialValue: controller.toAccount.value,
                        items: candidates
                            .map(
                              (a) => DropdownMenuItem(
                                value: a,
                                child: Text(
                                  '${a.name} · ${a.currentBalance.toCOP}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (a) => controller.toAccount.value = a,
                      );
                    }),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controller.amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Monto (COP)',
                        hintText: 'Ej: 50000',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controller.performedByController,
                      maxLength: kBalanceTransferPerformedByNameMaxLength,
                      decoration: const InputDecoration(
                        labelText: 'Registrado por',
                        hintText: 'Nombre de quien declara el movimiento',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller.noteController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Nota (opcional)',
                      ),
                    ),
                    const SizedBox(height: 24),
                    Obx(
                      () => FilledButton(
                        onPressed: controller.isSubmitting.value
                            ? null
                            : () => controller.submit(),
                        child: controller.isSubmitting.value
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Confirmar transferencia'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
