import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_surface_card.dart';

/// Historial de abonos del préstamo (lista mobile o tabla web).
class LoanDetailPaymentsSection extends StatelessWidget {
  const LoanDetailPaymentsSection({
    super.key,
    required this.payments,
    required this.compact,
  });

  final List<DailyLoanPaymentModel> payments;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) {
      return Text(
        'Sin abonos registrados.',
        style: AppDesignTextStyles.regularInter13(
          AppDesignColors.onSurfaceVariant,
        ),
      );
    }

    if (compact) {
      return Column(
        children: payments
            .map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(top: 6),
                      decoration: const BoxDecoration(
                        color: AppDesignColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                p.amountCop.toCOP,
                                style: AppDesignTextStyles.boldInter14(),
                              ),
                              Text(
                                formatDebtPaymentRowStamp(p.createdAt),
                                style: AppDesignTextStyles.regularInter12(
                                  AppDesignColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Vía ${p.financialAccountName}',
                            style: AppDesignTextStyles.regularInter12(
                              AppDesignColors.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      );
    }

    return DailyLendingSurfaceCard(
      title: 'Historial de abonos',
      padding: EdgeInsets.zero,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            AppDesignColors.surfaceContainerLow,
          ),
          columns: const [
            DataColumn(label: Text('FECHA')),
            DataColumn(label: Text('MONTO')),
            DataColumn(label: Text('CAPITAL')),
            DataColumn(label: Text('INTERÉS')),
            DataColumn(label: Text('CUENTA')),
          ],
          rows: payments
              .map(
                (p) => DataRow(
                  cells: [
                    DataCell(Text(formatDebtPaymentRowStamp(p.createdAt))),
                    DataCell(
                      Text(
                        p.amountCop.toCOP,
                        style: AppDesignTextStyles.boldInter14(
                          AppDesignColors.primary,
                        ),
                      ),
                    ),
                    DataCell(Text(p.capitalCop.toCOP)),
                    DataCell(Text(p.interestCop.toCOP)),
                    DataCell(Text(p.financialAccountName)),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
