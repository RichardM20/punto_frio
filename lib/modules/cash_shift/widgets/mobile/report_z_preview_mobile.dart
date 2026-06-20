import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/report_z/cash_shift_report_bank_reconciliation_section.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/report_z/report_z_preview_mobile_footer.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/report_z/report_z_preview_mobile_header.dart';

/// Preview MOBILE del Reporte Z (Stitch `12_reporte_z_preview.png`).
class ReporteZPreviewMobile extends StatelessWidget {
  const ReporteZPreviewMobile({super.key, required this.report});

  final CashShiftReportData report;

  @override
  Widget build(BuildContext context) {
    final salesRows = CashShiftReportDisplayUtils.salesDisplayRows(report);
    final transfersNet = CashShiftReportDisplayUtils.transfersNetCop(report);

    return ColoredBox(
      color: AppDesignColors.surfaceContainerLow,
      child: Column(
        children: [
          ReportZPreviewMobileHeader(
            subtitle: CashShiftReportDisplayUtils.businessSubtitle(report),
            onBack: () => Get.back<void>(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(Icons.schedule_outlined, 'PERÍODO DEL TURNO'),
                  _sectionCard([
                    _detailRow(
                      'Apertura',
                      formatDayMonthTimeAmPmEsOrDash(
                        report.openedAt,
                      ),
                    ),
                    _detailRow(
                      'Cierre',
                      formatDayMonthTimeAmPmEsOrDash(
                        report.closedAt,
                      ),
                    ),
                    _userRow(
                      CashShiftReportDisplayUtils.reportUserName(report),
                      CashShiftReportDisplayUtils.userInitial(report),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _sectionTitle(Icons.payments_outlined, 'VENTAS DEL TURNO'),
                  _sectionCard([
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total',
                          style: AppDesignTextStyles.regularInter14(
                            AppDesignColors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          report.salesTotalCop.toCOP,
                          style: AppDesignTextStyles.extraBoldManrope22(
                            AppDesignColors.primary,
                          ),
                        ),
                      ],
                    ),
                    if (salesRows.isNotEmpty) const Divider(height: 20),
                    ...salesRows.map(
                      (row) => _salesRow(row.$1, row.$2),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _sectionTitle(Icons.swap_horiz, 'OTROS MOVIMIENTOS'),
                  _sectionCard([
                    _detailRow(
                      'Gastos',
                      formatSignedMovementCop(
                        -report.operationalExpensesCop,
                      ),
                      valueColor: report.operationalExpensesCop > 0
                          ? AppDesignColors.error
                          : null,
                    ),
                    _detailRow(
                      'Compras',
                      formatSignedMovementCop(
                        -report.purchasesCop,
                      ),
                    ),
                    _detailRow(
                      'Transferencias',
                      formatSignedMovementCop(
                        transfersNet,
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _sectionTitle(
                    Icons.fact_check_outlined,
                    report.bankReconciliation != null
                        ? 'ARQUEO DE EFECTIVO'
                        : 'ARQUEO',
                  ),
                  _arqueoTable(),
                  if (report.bankReconciliation != null) ...[
                    const SizedBox(height: 16),
                    _sectionTitle(
                      Icons.account_balance_outlined,
                      'CONCILIACIÓN BANCARIA',
                    ),
                    _sectionCard([
                      CashShiftReportBankReconciliationSection(
                        reconciliation: report.bankReconciliation!,
                        compact: true,
                      ),
                    ]),
                  ],
                  const SizedBox(height: 16),
                  _mainCashBanner(),
                  if (report.notes != null && report.notes!.trim().isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _sectionTitle(Icons.notes_outlined, 'NOTAS DEL CAJERO'),
                    _sectionCard([
                      Text(
                        report.notes!.trim(),
                        style: AppDesignTextStyles.regularInter14(
                          AppDesignColors.onSurfaceVariant,
                        ).copyWith(fontStyle: FontStyle.italic),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          ),
          ReportZPreviewMobileFooter(report: report),
        ],
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppDesignColors.primary),
          const SizedBox(width: 6),
          Text(
            title,
            style: AppDesignTextStyles.semiboldInter13(
              AppDesignColors.onSurfaceVariant,
            ).copyWith(letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(children: children),
    );
  }

  Widget _detailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: AppDesignTextStyles.semiboldInter14(
              valueColor ?? AppDesignColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _userRow(String name, String initial) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Usuario',
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppDesignColors.warningSurface,
                child: Text(
                  initial,
                  style: AppDesignTextStyles.semiboldInter12(
                    AppDesignColors.onWarning,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                name,
                style: AppDesignTextStyles.semiboldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _salesRow(String label, int amountCop) {
    final icon = label.toLowerCase().contains('banco')
        ? Icons.account_balance_outlined
        : Icons.payments_outlined;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppDesignColors.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: AppDesignTextStyles.regularInter14(
                AppDesignColors.onSurface,
              ),
            ),
          ),
          Text(
            amountCop.toCOP,
            style: AppDesignTextStyles.semiboldInter14(
              AppDesignColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _arqueoTable() {
    return _sectionCard([
      Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'Cuenta',
              style: AppDesignTextStyles.semiboldInter11(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'Esperado',
              style: AppDesignTextStyles.semiboldInter11(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'Contado',
              style: AppDesignTextStyles.semiboldInter11(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Diferencia',
              style: AppDesignTextStyles.semiboldInter11(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
      const Divider(height: 16),
      ...report.arqueoRows.map(_arqueoDataRow),
    ]);
  }

  Widget _arqueoDataRow(CashShiftReportArqueoRow row) {
    final badge = CashShiftReportDisplayUtils.varianceBadge(row.varianceCop);
    final diffLabel =
        formatCashShiftVarianceDifferenceCop(row.varianceCop);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              CashShiftReportDisplayUtils.shortAccountLabel(row),
              style: AppDesignTextStyles.semiboldInter13(
                AppDesignColors.onSurface,
              ),
            ),
          ),
          Expanded(
            child: Text(
              row.expectedCop.toCOP,
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurface,
              ),
            ),
          ),
          Expanded(
            child: Text(
              row.countedCop.toCOP,
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurface,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: row.varianceCop == 0
                ? Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: badge.$2,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badge.$1,
                          style: AppDesignTextStyles.semiboldInter11(badge.$3),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        diffLabel,
                        style: AppDesignTextStyles.semiboldInter12(badge.$3),
                      ),
                    ],
                  )
                : Text(
                    '${badge.$1 == 'FALTANTE' ? 'Faltante' : 'Sobrante'} $diffLabel',
                    style: AppDesignTextStyles.semiboldInter12(badge.$3),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _mainCashBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppDesignColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: AppDesignColors.onPrimary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'TOTAL EN ${report.mainAccountName.toUpperCase()}',
              style: AppDesignTextStyles.semiboldInter13(
                AppDesignColors.primaryDark,
              ),
            ),
          ),
          Text(
            report.mainAccountCountedCop.toCOP,
            style: AppDesignTextStyles.extraBoldManrope22(
              AppDesignColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
