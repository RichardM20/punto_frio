import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Exporta PDF del préstamo y lo entrega (share / descarga).
Future<void> exportDailyLoanStatementPdf(String loanId) async {
  Get.dialog<void>(
    const CustomLoadingDialog(
      body: AsyncLoadingDialogContent(
        title: 'Generando PDF…',
        subtitle: 'Preparando estado de cuenta del préstamo.',
      ),
    ),
    barrierDismissible: false,
  );
  try {
    final repo = Get.find<DailyLendingRepository>();
    final data = await repo.buildLoanStatement(loanId);
    final bytes = await const DailyLoanStatementPdfBuilder().build(data);
    final fileName =
        'cobra_diarios_${data.loan.borrowerName.replaceAll(' ', '_')}.pdf';
    await deliverPdfBytes(
      bytes: bytes,
      fileName: fileName,
      shareText: 'Estado de cuenta — ${data.loan.borrowerName}',
    );
  } catch (e, stack) {
    CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
  } finally {
    if (Get.isDialogOpen == true) Get.back<void>();
  }
}
