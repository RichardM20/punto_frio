import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/report_z/cash_shift_report_bank_reconciliation_section.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/report_z/report_z_preview_web_footer.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/report_z/report_z_preview_web_header.dart';

/// Preview WEB del Reporte Z (Stitch `12_reporte_z_preview.png`, 720px).
class ReporteZPreviewWeb extends StatelessWidget {
  const ReporteZPreviewWeb({
    super.key,
    required this.report,
    this.onClose,
  });

  final CashShiftReportData report;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final salesRows = CashShiftReportDisplayUtils.salesDisplayRows(report);
    final transfersNet = CashShiftReportDisplayUtils.transfersNetCop(report);
    final userName = CashShiftReportDisplayUtils.reportUserName(report);
    final dateLabel = formatDayMonthAbbrYearEs(
      report.closedAt ?? report.generatedAt,
    );

    return ColoredBox(
      color: AppDesignColors.surface,
      child: Column(
        children: [
          ReportZPreviewWebHeader(
            businessLabel: report.businessDisplayName.trim().isEmpty
                ? 'Negocio'
                : report.businessDisplayName.trim(),
            dateLabel: dateLabel,
            onClose: onClose ?? () => Get.back<void>(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel('PERÍODO DEL TURNO'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _periodStatCard(
                          'Apertura',
                          formatDayMonthTimeAmPmEsOrDash(report.openedAt),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _periodStatCard(
                          'Cierre',
                          formatDayMonthTimeAmPmEsOrDash(report.closedAt),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _periodStatCard(
                          'Usuario',
                          userName,
                          icon: Icons.person_outline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _sectionLabel('VENTAS DEL TURNO'),
                  const SizedBox(height: 8),
                  _borderedCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Ventas',
                              style: AppDesignTextStyles.semiboldInter14(
                                AppDesignColors.onSurface,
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
                        const SizedBox(height: 12),
                        _salesTable(salesRows),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _sectionLabel('OTROS MOVIMIENTOS'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _movementStatCard(
                          'Gastos',
                          formatSignedMovementCop(
                            -report.operationalExpensesCop,
                          ),
                          valueColor: report.operationalExpensesCop > 0
                              ? AppDesignColors.error
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _movementStatCard(
                          'Compras',
                          formatSignedMovementCop(-report.purchasesCop),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _movementStatCard(
                          'Transferencias',
                          formatSignedMovementCop(transfersNet),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _sectionLabel('ARQUEO DE EFECTIVO'),
                  const SizedBox(height: 8),
                  _borderedCard(child: _arqueoTable()),
                  if (report.bankReconciliation != null) ...[
                    const SizedBox(height: 20),
                    _sectionLabel('CONCILIACIÓN BANCARIA'),
                    const SizedBox(height: 8),
                    _borderedCard(
                      child: CashShiftReportBankReconciliationSection(
                        reconciliation: report.bankReconciliation!,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _mainCashBanner(),
                  if (report.notes != null &&
                      report.notes!.trim().isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _sectionLabel('NOTAS DEL CAJERO'),
                    const SizedBox(height: 8),
                    _borderedCard(
                      child: Text(
                        report.notes!.trim(),
                        style: AppDesignTextStyles.regularInter14(
                          AppDesignColors.onSurfaceVariant,
                        ).copyWith(fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          ReportZPreviewWebFooter(report: report),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: AppDesignTextStyles.semiboldInter12(
        AppDesignColors.onSurfaceVariant,
      ).copyWith(letterSpacing: 0.5),
    );
  }

  Widget _borderedCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: child,
    );
  }

  Widget _periodStatCard(String label, String value, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppDesignTextStyles.regularInter12(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          if (icon != null)
            Row(
              children: [
                Icon(icon, size: 16, color: AppDesignColors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    value,
                    style: AppDesignTextStyles.semiboldInter14(
                      AppDesignColors.onSurface,
                    ),
                  ),
                ),
              ],
            )
          else
            Text(
              value,
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurface,
              ),
            ),
        ],
      ),
    );
  }

  Widget _movementStatCard(String label, String value, {Color? valueColor}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppDesignTextStyles.regularInter12(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppDesignTextStyles.semiboldInter16(
              valueColor ?? AppDesignColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _salesTable(List<(String, int)> rows) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                'Método de Pago',
                style: AppDesignTextStyles.semiboldInter11(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: Text(
                'Subtotal',
                textAlign: TextAlign.end,
                style: AppDesignTextStyles.semiboldInter11(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 16),
        if (rows.isEmpty)
          Text(
            'Sin ventas en el turno',
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          )
        else
          ...rows.map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      row.$1,
                      style: AppDesignTextStyles.regularInter14(
                        AppDesignColors.onSurface,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row.$2.toCOP,
                      textAlign: TextAlign.end,
                      style: AppDesignTextStyles.semiboldInter14(
                        AppDesignColors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _arqueoTable() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                'Cuenta',
                style: AppDesignTextStyles.boldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
            Expanded(
              child: Text(
                'Esperado',
                style: AppDesignTextStyles.boldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
            Expanded(
              child: Text(
                'Contado',
                style: AppDesignTextStyles.boldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                'Diferencia',
                style: AppDesignTextStyles.boldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 12),
        ...report.arqueoRows.map(_arqueoRow),
      ],
    );
  }

  Widget _arqueoRow(CashShiftReportArqueoRow row) {
    final badge = CashShiftReportDisplayUtils.varianceBadge(row.varianceCop);
    final diffLabel = formatCashShiftVarianceDifferenceCop(row.varianceCop);
    final accountLabel = row.isMainAccount
        ? row.accountName
        : CashShiftReportDisplayUtils.shortAccountLabel(row);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              accountLabel,
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurface,
              ),
            ),
          ),
          Expanded(
            child: Text(
              row.expectedCop.toCOP,
              style: AppDesignTextStyles.regularInter14(
                AppDesignColors.onSurface,
              ),
            ),
          ),
          Expanded(
            child: Text(
              row.countedCop.toCOP,
              style: AppDesignTextStyles.regularInter14(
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
                      const SizedBox(width: 6),
                      Text(
                        diffLabel,
                        style: AppDesignTextStyles.semiboldInter14(badge.$3),
                      ),
                    ],
                  )
                : Text(
                    '${badge.$1 == 'FALTANTE' ? 'Faltante' : 'Sobrante'} $diffLabel',
                    style: AppDesignTextStyles.semiboldInter14(badge.$3),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _mainCashBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppDesignColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(10),
        border: Border(
          top: BorderSide(color: AppDesignColors.primary, width: 3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.account_balance_outlined,
            color: AppDesignColors.primary,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Resumen de Caja Mayor:',
              style: AppDesignTextStyles.semiboldInter14(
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
