import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Tabla de preview del plan de cuotas.
class LoanSchedulePreviewTable extends StatelessWidget {
  const LoanSchedulePreviewTable({
    super.key,
    required this.preview,
    this.showInstallmentBadge = false,
    this.hideInterestBreakdown = false,
  });

  final DailyLoanSchedulePreview preview;
  final bool showInstallmentBadge;

  /// Modo «Por total»: solo total a cobrar y cuotas, sin capital/interés.
  final bool hideInterestBreakdown;

  static const double _rowPaddingH = 14;
  static const double _rowPaddingV = 12;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _borderedTable(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _summaryHeaderRow(),
              ..._summaryDataRows(),
            ],
          ),
        ),
        if (!hideInterestBreakdown && preview.isEstimated) ...[
          const SizedBox(height: 10),
          Text(
            'Plan estimado (interés variable según días transcurridos).',
            style: AppDesignTextStyles.regularInter13(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
        ],
        if (preview.installments.isNotEmpty) ...[
          const SizedBox(height: 16),
          if (showInstallmentBadge)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Plan de pagos',
                    style: AppDesignTextStyles.semiboldInter15(),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppDesignColors.primaryExtraLight,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${preview.installments.length} cuotas',
                      style: AppDesignTextStyles.semiboldInter12(
                        AppDesignColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Plan de cuotas',
                style: AppDesignTextStyles.semiboldInter15(),
              ),
            ),
          _borderedTable(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _installmentHeaderRow(),
                ...preview.installments.asMap().entries.map((entry) {
                  final row = entry.value;
                  final isLast = entry.key == preview.installments.length - 1;
                  return _installmentDataRow(
                    installmentNumber: '${row.installmentNumber}',
                    dueDate: formatDayMonthAbbrYearEs(row.dueDate),
                    amount: row.totalCop.toCOP,
                    detail: showInstallmentBadge && !hideInterestBreakdown
                        ? 'Capital ${row.capitalCop.toCOP} · '
                            'Interés ${row.interestCop.toCOP}'
                        : null,
                    showDivider: !isLast,
                  );
                }),
              ],
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _summaryDataRows() {
    final rows = <Widget>[];

    if (hideInterestBreakdown) {
      rows.add(
        _keyValueRow(
          label: 'Total a cobrar',
          value: preview.totalDueCop.toCOP,
          emphasized: true,
          showDivider: preview.installments.isNotEmpty,
        ),
      );
    } else {
      rows.add(
        _keyValueRow(
          label: 'Capital',
          value: preview.principalCop.toCOP,
          showDivider: true,
        ),
      );
      rows.add(
        _keyValueRow(
          label: 'Interés',
          value: preview.totalInterestCop.toCOP,
          showDivider: true,
        ),
      );
      rows.add(
        _keyValueRow(
          label: 'Total a cobrar',
          value: preview.totalDueCop.toCOP,
          emphasized: true,
          showDivider: preview.installments.isNotEmpty,
        ),
      );
    }

    if (preview.installments.isNotEmpty) {
      rows.add(
        _keyValueRow(
          label: preview.installments.length == 1
              ? 'Pago único'
              : 'Valor de cada cuota',
          value: _installmentAmountLabel(preview),
          emphasized: true,
          showDivider: false,
        ),
      );
    }

    return rows;
  }

  Widget _borderedTable({required Widget child}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: child,
    );
  }

  Widget _summaryHeaderRow() {
    return _tableHeaderRow(
      left: 'CONCEPTO',
      right: 'MONTO',
    );
  }

  Widget _installmentHeaderRow() {
    return _tableHeaderRow(
      left: 'CUOTA',
      center: 'VENCE',
      right: 'MONTO',
    );
  }

  Widget _tableHeaderRow({
    required String left,
    String? center,
    required String right,
  }) {
    final style = AppDesignTextStyles.semiboldInter11(
      AppDesignColors.onSurfaceVariant,
    ).copyWith(letterSpacing: 0.5);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: _rowPaddingH,
        vertical: 10,
      ),
      color: AppDesignColors.surfaceContainerLow,
      child: Row(
        children: [
          if (center == null) ...[
            Expanded(child: Text(left, style: style)),
            Text(
              right,
              style: style,
              textAlign: TextAlign.right,
            ),
          ] else ...[
            SizedBox(
              width: 52,
              child: Text(left, style: style),
            ),
            Expanded(child: Text(center, style: style)),
            SizedBox(
              width: 100,
              child: Text(
                right,
                style: style,
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _keyValueRow({
    required String label,
    required String value,
    bool emphasized = false,
    bool showDivider = true,
  }) {
    final labelStyle = emphasized
        ? AppDesignTextStyles.semiboldInter14()
        : AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceVariant,
          );
    final valueStyle = emphasized
        ? AppDesignTextStyles.boldInter16(AppDesignColors.primary)
        : AppDesignTextStyles.semiboldInter14();

    return _tableDataShell(
      showDivider: showDivider,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: labelStyle)),
          const SizedBox(width: 12),
          Text(value, style: valueStyle, textAlign: TextAlign.right),
        ],
      ),
    );
  }

  Widget _installmentDataRow({
    required String installmentNumber,
    required String dueDate,
    required String amount,
    String? detail,
    bool showDivider = true,
  }) {
    return _tableDataShell(
      showDivider: showDivider,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Text(
              installmentNumber,
              style: AppDesignTextStyles.semiboldInter14(),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dueDate,
                  style: AppDesignTextStyles.regularInter14(),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            width: 100,
            child: Text(
              amount,
              style: AppDesignTextStyles.boldInter14(AppDesignColors.primary),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tableDataShell({
    required Widget child,
    required bool showDivider,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: _rowPaddingH,
        vertical: _rowPaddingV,
      ),
      decoration: showDivider
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppDesignColors.divider),
              ),
            )
          : null,
      child: child,
    );
  }

  String _installmentAmountLabel(DailyLoanSchedulePreview preview) {
    final totals = preview.installments.map((i) => i.totalCop).toList();
    if (totals.isEmpty) return '-';
    final first = totals.first;
    if (totals.every((t) => t == first)) return first.toCOP;
    final minTotal = totals.reduce((a, b) => a < b ? a : b);
    final maxTotal = totals.reduce((a, b) => a > b ? a : b);
    return '${minTotal.toCOP} – ${maxTotal.toCOP}';
  }
}
