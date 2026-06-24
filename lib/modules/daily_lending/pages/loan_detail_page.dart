import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/actions/export_daily_loan_statement_pdf.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/loan_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/mobile/loan_detail_body_mobile.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/web/loan_detail_body_web.dart';

class LoanDetailPage extends GetView<LoanDetailController> {
  const LoanDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      title: 'Detalle del préstamo',
      actions: [
        if (kIsWeb)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Center(
              child: SizedBox(
                height: 36,
                width: 160,
                child: OutlinedPrimaryButton(
                  label: 'Exportar PDF',
                  icon: Icons.picture_as_pdf_outlined,
                  onPressed: () =>
                      exportDailyLoanStatementPdf(controller.loanId),
                ),
              ),
            ),
          )
        else
          IconButton(
            tooltip: 'Exportar PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => exportDailyLoanStatementPdf(controller.loanId),
          ),
        IconButton(
          tooltip: 'Actualizar',
          icon: const Icon(Icons.refresh),
          onPressed: () => controller.refreshDetails(showLoadingOverlay: false),
        ),
      ],
      bodyMobile: const LoanDetailBodyMobile(),
      bodyWeb: const LoanDetailBodyWeb(),
    );
  }
}
