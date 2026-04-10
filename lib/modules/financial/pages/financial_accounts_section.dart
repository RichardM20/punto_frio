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
          final contentW = layout.contentWidth;
          final useWrap = layout.useWrap;
          final horizontalPad = layout.horizontalPadding;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentW),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPad,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.account_balance_wallet,
                          color: Colors.indigo.shade800,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Cuentas',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo.shade900,
                            fontSize: rawW >= 600 ? 17 : 16,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: _openCreateDialog,
                          icon: const Icon(Icons.add_circle_outline, size: 20),
                          label: const Text('Nueva cuenta'),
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

                      if (useWrap) {
                        return Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.start,
                          children: fin.accounts
                              .map(
                                (account) => AccountChip(
                                  account: account,
                                  nameMaxWidth: rawW >= 900 ? 220 : 180,
                                  onDelete: () => _openDeleteDialog(account),
                                ),
                              )
                              .toList(),
                        );
                      }

                      return SizedBox(
                        height: 104,
                        child: ListView.separated(
                          padding: EdgeInsets.only(right: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: fin.accounts.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final account = fin.accounts[index];
                            return AccountChip(
                              account: account,
                              nameMaxWidth: 140,
                              onDelete: () => _openDeleteDialog(account),
                            );
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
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
