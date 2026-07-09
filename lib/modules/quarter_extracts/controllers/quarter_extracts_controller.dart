import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Orquesta exportación PDF de extractos trimestrales (ventas y compras).
///
/// Mantiene los repositorios de extracto vivos mientras la ruta está activa
/// ([QuarterExtractsBinding] con `fenix: true`).
class QuarterExtractsController extends GetxController {
  static QuarterExtractsController get to => Get.find<QuarterExtractsController>();

  QuarterExtractsController({
    required SalesQuarterExtractRepository salesQuarterExtractRepository,
    required PurchaseQuarterExtractRepository purchaseQuarterExtractRepository,
  }) : _salesQuarterExtractRepository = salesQuarterExtractRepository,
       _purchaseQuarterExtractRepository = purchaseQuarterExtractRepository;

  final SalesQuarterExtractRepository _salesQuarterExtractRepository;
  final PurchaseQuarterExtractRepository _purchaseQuarterExtractRepository;

  final RxBool isExporting = false.obs;

  /// Exporta extracto trimestral de ventas (Firestore + PDF + entrega).
  Future<void> exportSalesQuarter(QuarterPeriod quarter) async {
    if (isExporting.value) return;
    isExporting.value = true;
    showBlockingLoadingDialog(
      title: 'Generando extracto…',
      subtitle: 'Consultando ventas del trimestre y generando PDF…',
    );
    try {
      final data = await _salesQuarterExtractRepository.buildForQuarter(quarter);
      final bytes = await runPdfGenerationOffUi(
        () => const SalesQuarterExtractPdfBuilder().build(data),
      );
      final fileName = salesQuarterExtractPdfFileName(quarter: quarter);
      final shareText =
          'Extracto de ventas - ${quarterRangeLabel(quarter)}';

      await deliverPdfBytes(
        bytes: bytes,
        fileName: fileName,
        shareText: kIsWeb ? null : shareText,
      );

      CustomSnackbar.showSuccess(
        title: kIsWeb ? 'PDF descargado' : 'PDF listo',
        message: kIsWeb
            ? 'Revisa la carpeta de descargas de tu navegador.'
            : 'Elige WhatsApp u otra app para enviar el archivo.',
      );
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      dismissBlockingLoadingDialog();
      isExporting.value = false;
    }
  }

  /// Exporta extracto trimestral de compras (Firestore + PDF + entrega).
  Future<void> exportPurchaseQuarter(QuarterPeriod quarter) async {
    if (isExporting.value) return;
    isExporting.value = true;
    showBlockingLoadingDialog(
      title: 'Generando extracto…',
      subtitle: 'Consultando compras del trimestre y generando PDF…',
    );
    try {
      final data =
          await _purchaseQuarterExtractRepository.buildForQuarter(quarter);
      final bytes = await runPdfGenerationOffUi(
        () => const PurchaseQuarterExtractPdfBuilder().build(data),
      );
      final fileName = purchaseQuarterExtractPdfFileName(quarter: quarter);
      final shareText =
          'Extracto de compras - ${quarterRangeLabel(quarter)}';

      await deliverPdfBytes(
        bytes: bytes,
        fileName: fileName,
        shareText: kIsWeb ? null : shareText,
      );

      CustomSnackbar.showSuccess(
        title: kIsWeb ? 'PDF descargado' : 'PDF listo',
        message: kIsWeb
            ? 'Revisa la carpeta de descargas de tu navegador.'
            : 'Elige WhatsApp u otra app para enviar el archivo.',
      );
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      dismissBlockingLoadingDialog();
      isExporting.value = false;
    }
  }
}
