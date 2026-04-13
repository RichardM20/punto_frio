import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/financial/financial.dart';

/// Panel superior con saldos y acceso rápido para crear cuentas.
///
/// En pantallas anchas (web) centra el contenido y reparte las cuentas en [Wrap];
/// en móvil mantiene scroll horizontal compacto.
class FinancialAccountsSection extends StatelessWidget {
  const FinancialAccountsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final fin = FinancialAccountsController.to;

    return Material(
      color: Colors.indigo.shade50,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final layout = LayoutService.financialAccountsLayoutForWidth(
            constraints.maxWidth,
          );
          final rawW = layout.rawWidth;
          final useWrap = layout.useWrap;
          final horizontalPad = layout.horizontalPadding;

          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPad,
              vertical: 10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.account_balance_wallet,
                      color: Colors.indigo.shade800,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Cuentas',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo.shade900,
                          fontSize: rawW >= 600 ? 17 : 16,
                        ),
                      ),
                    ),
                    Flexible(
                      fit: FlexFit.loose,
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 4,
                        runSpacing: 0,
                        children: [
                          TextButton.icon(
                            onPressed: () => Get.toNamed(Routes.BALANCE_TRANSFER),
                            icon: const Icon(Icons.swap_horiz, size: 20),
                            label: const Text('Transferir saldo'),
                          ),
                          TextButton.icon(
                            onPressed: _openCreateDialog,
                            icon: const Icon(Icons.add_circle_outline, size: 20),
                            label: const Text('Nueva cuenta'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Obx(() {
                  final total = fin.totalBalanceAcrossAccounts;
                  return Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 2),
                    child: Row(
                      children: [
                        Icon(
                          Icons.summarize_outlined,
                          size: rawW >= 600 ? 18 : 16,
                          color: Colors.indigo.shade700,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Total en cuentas: ${total.toCOP}',
                            style: TextStyle(
                              fontSize: rawW >= 600 ? 15 : 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.indigo.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 6),
                Obx(() {
                  if (fin.accounts.isEmpty) {
                    return SizedBox(
                      height: useWrap ? null : 88,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Text(
                            'Agrega al menos una cuenta de efectivo y/o banco '
                            'para registrar compras y ventas.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: rawW >= 600 ? 13 : 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        return AccountChip(
                          account: fin.accounts[index],
                          nameMaxWidth: rawW >= 900 ? 220 : 180,
                          onDelete: () =>
                              _openDeleteDialog(fin.accounts[index]),
                        );
                      },
                      itemCount: fin.accounts.length,
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openCreateDialog() {
    Get.dialog<void>(CreateAccountDialogContent());
  }

  void _openDeleteDialog(FinancialAccountModel account) {
    Get.dialog<void>(DeleteAccountDialog(account: account));
  }
}
