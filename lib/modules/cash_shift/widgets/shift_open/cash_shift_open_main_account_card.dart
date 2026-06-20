import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

enum CashShiftOpenMainAccountCardStyle { mobile, web }

/// Card de caja mayor en turno abierto (mobile y web).
class CashShiftOpenMainAccountCard extends StatelessWidget {
  const CashShiftOpenMainAccountCard({
    super.key,
    required this.style,
    required this.mainAccountName,
    required this.mainAccountBalanceCop,
    this.openedByName,
    this.salesTotalCop,
    this.expensesTotalCop,
    this.netTotalCop,
  });

  final CashShiftOpenMainAccountCardStyle style;
  final String mainAccountName;
  final int mainAccountBalanceCop;
  final String? openedByName;
  final int? salesTotalCop;
  final int? expensesTotalCop;
  final int? netTotalCop;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppDesignColors.onSurface04,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: style == CashShiftOpenMainAccountCardStyle.mobile
          ? _buildMobile()
          : _buildWeb(),
    );
  }

  Widget _buildMobile() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'CAJA MAYOR',
              style: AppDesignTextStyles.semiboldInter11(
                AppDesignColors.primaryDark,
              ).copyWith(letterSpacing: 0.5),
            ),
            const Spacer(),
            _accountNameChip(),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Saldo actual en caja',
          style: AppDesignTextStyles.regularInter12(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          mainAccountBalanceCop.toCOP,
          style: AppDesignTextStyles.extraBoldManrope26(
            AppDesignColors.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildWeb() {
    final operator = _operatorLabel();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (operator != null) ...[
                    Text(
                      operator,
                      style: AppDesignTextStyles.regularInter13(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  Text(
                    mainAccountName,
                    style: AppDesignTextStyles.semiboldInter15(
                      AppDesignColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            _cajaMayorBadge(),
          ],
        ),
        const Divider(height: 24),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saldo actual en caja',
                    style: AppDesignTextStyles.regularInter13(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    mainAccountBalanceCop.toCOP,
                    style: AppDesignTextStyles.semiboldInter16(
                      AppDesignColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            if (salesTotalCop != null && expensesTotalCop != null) ...[
              const SizedBox(width: 20),
              Expanded(
                child: Row(
                  children: [
                    _webStat(
                      label: 'Ventas',
                      amount: salesTotalCop!.toCOP,
                      color: AppDesignColors.success,
                    ),
                    const SizedBox(width: 16),
                    _webStat(
                      label: 'Gastos',
                      amount: expensesTotalCop!.toCOP,
                      color: AppDesignColors.error,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        if (netTotalCop != null) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Neto',
                  style: AppDesignTextStyles.regularInter13(
                    AppDesignColors.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                netTotalCop!.toCOP,
                style: AppDesignTextStyles.semiboldInter16(
                  AppDesignColors.onSurface,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  String? _operatorLabel() {
    final name = openedByName?.trim();
    if (name == null || name.isEmpty) return null;
    return 'Abierto por: $name';
  }

  Widget _accountNameChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppDesignColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        mainAccountName,
        style: AppDesignTextStyles.semiboldInter11(
          AppDesignColors.primaryDark,
        ),
      ),
    );
  }

  Widget _cajaMayorBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppDesignColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'CAJA MAYOR',
        style: AppDesignTextStyles.semiboldInter11(
          AppDesignColors.primaryDark,
        ),
      ),
    );
  }

  Widget _webStat({
    required String label,
    required String amount,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppDesignTextStyles.regularInter12(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        Text(
          amount,
          style: AppDesignTextStyles.boldInter14(color),
        ),
      ],
    );
  }
}
