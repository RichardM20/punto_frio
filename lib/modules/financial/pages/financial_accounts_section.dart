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
    final caps = AuthorizationService.instance.capabilities;
    return Material(
      color: AppDesignColors.primaryExtraLight,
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
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet,
                            color: AppDesignColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Cuentas',
                            style: AppDesignTextStyles.boldInter16(
                              AppDesignColors.primaryDark,
                            ).copyWith(
                              fontSize: rawW >= 600 ? 17 : 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (caps.canManageFinancialAccounts)
                      ActionChip(
                        avatar: const Icon(Icons.add_circle_outline, size: 18),
                        label: const Text('Nueva cuenta'),
                        onPressed: _openCreateDialog,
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
                          color: AppDesignColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Total en cuentas: ${total.toCOP}',
                            style: AppDesignTextStyles.semiboldInter14(
                              AppDesignColors.primaryDark,
                            ).copyWith(
                              fontSize: rawW >= 600 ? 15 : 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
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
                            style: AppDesignTextStyles.regularInter12(
                              AppDesignColors.onSurfaceMuted,
                            ).copyWith(
                              fontSize: rawW >= 600 ? 13 : 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return SizedBox(
                    height: 172,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) {
                              return AccountChip(
                                account: fin.accounts[index],
                                nameMaxWidth: rawW >= 900 ? 220 : 180,
                                onEdit: caps.canManageFinancialAccounts
                                    ? () => _openEditDialog(fin.accounts[index])
                                    : null,
                                onDelete: caps.canManageFinancialAccounts
                                    ? () =>
                                          _openDeleteDialog(fin.accounts[index])
                                    : null,
                              );
                            },
                            itemCount: fin.accounts.length,
                          ),
                        ),

                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            spacing: 6,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ActionChip(
                                avatar: const Icon(Icons.add, size: 18),
                                label: const Text('Ingresar saldo'),
                                onPressed: () =>
                                    Get.toNamed(Routes.ACCOUNT_BALANCE_CREDIT),
                              ),
                              ActionChip(
                                avatar: const Icon(Icons.swap_horiz, size: 18),
                                label: const Text('Transferir saldo'),
                                onPressed: () =>
                                    Get.toNamed(Routes.BALANCE_TRANSFER),
                              ),
                              ActionChip(
                                avatar: const Icon(Icons.history, size: 18),
                                label: const Text('Historial'),
                                onPressed: () => Get.toNamed(
                                  Routes.BALANCE_TRANSFER_HISTORY,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
    Get.dialog<void>(const CreateAccountDialogContent());
  }

  void _openEditDialog(FinancialAccountModel account) {
    Get.dialog<void>(EditAccountDialogContent(account: account));
  }

  void _openDeleteDialog(FinancialAccountModel account) {
    Get.dialog<void>(DeleteAccountDialog(account: account));
  }
}
