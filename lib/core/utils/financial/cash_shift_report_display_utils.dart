import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/core/utils/formatters/date_format_utils.dart';
import 'package:punto_frio_donde_angel/data/models/financial/cash_shift_report_data.dart';

/// Etiquetas y datos de presentación del Reporte Z (preview UI).
abstract final class CashShiftReportDisplayUtils {
  static List<(String label, int amountCop)> salesDisplayRows(
    CashShiftReportData report,
  ) {
    final accountEntries = report.salesByAccountName.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    if (accountEntries.isNotEmpty) {
      return accountEntries.map((e) => (e.key, e.value)).toList();
    }
    final methodEntries = report.salesByPaymentMethodLabel.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return methodEntries.map((e) => (e.key, e.value)).toList();
  }

  static String reportUserName(CashShiftReportData report) {
    final closed = report.closedByName.trim();
    if (closed.isNotEmpty) return closed;
    return report.openedByName.trim().isEmpty ? 'Operador' : report.openedByName;
  }

  static String userInitial(CashShiftReportData report) {
    final name = reportUserName(report);
    return name.isEmpty ? '?' : name[0].toUpperCase();
  }

  static String businessSubtitle(CashShiftReportData report) {
    final business = report.businessDisplayName.trim();
    final label = business.isEmpty ? 'Negocio' : business;
    final date = report.closedAt ?? report.generatedAt;
    return '$label · ${formatDayMonthAbbrYearEs(date)}';
  }

  static int transfersNetCop(CashShiftReportData report) =>
      report.transfersInCop - report.transfersOutCop;

  static String shortAccountLabel(CashShiftReportArqueoRow row) {
    final name = row.accountName.toLowerCase();
    if (row.isMainAccount || name.contains('principal') || name.contains('ppal')) {
      return 'Caja Ppal.';
    }
    if (name.contains('aux')) return 'Caja aux.';
    return row.accountName;
  }

  static (String label, Color background, Color foreground) varianceBadge(
    int varianceCop,
  ) {
    if (varianceCop == 0) {
      return (
        'CUADRA',
        AppDesignColors.successSurface,
        AppDesignColors.onSuccess,
      );
    }
    if (varianceCop > 0) {
      return (
        'SOBRANTE',
        AppDesignColors.warningSurface,
        AppDesignColors.onWarning,
      );
    }
    return (
      'FALTANTE',
      AppDesignColors.errorSurface,
      AppDesignColors.error,
    );
  }
}
