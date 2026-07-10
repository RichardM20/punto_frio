import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/create_loan/create_loan_field_help_dialog_content.dart';

void _openCreateLoanFieldHelp({
  required String title,
  required List<CreateLoanFieldHelpItem> items,
}) {
  Get.dialog<void>(
    CustomAlertDialog(
      title: title,
      showCancelButton: false,
      saveButtonLabel: 'Entendido',
      onSave: () => Get.back<void>(),
      content: CreateLoanFieldHelpDialogContent(items: items),
    ),
  );
}

/// Ayuda sobre Días / Semanas / Quincenas / Meses en el formulario de nuevo préstamo.
void openCreateLoanTermUnitHelp() {
  _openCreateLoanFieldHelp(
    title: 'Plazo',
    items: const [
      CreateLoanFieldHelpItem(
        heading: 'Diario',
        body:
            'Indica cuántos días dura el préstamo. Cada día es una cuota '
            '(4 días = 4 cuotas diarias).',
      ),
      CreateLoanFieldHelpItem(
        heading: 'Semanal',
        body:
            'Indica cuántas semanas dura el préstamo (1 semana = 7 días). '
            'Cada semana es una cuota (4 semanas = 4 cuotas semanales).',
      ),
      CreateLoanFieldHelpItem(
        heading: 'Quincenal',
        body:
            'Indica cuántas quincenas dura el préstamo (1 quincena = 15 días). '
            'Cada quincena es una cuota (4 quincenas = 4 cuotas quincenales).',
      ),
      CreateLoanFieldHelpItem(
        heading: 'Mensual',
        body:
            'Indica cuántos meses dura el préstamo (1 mes = 30 días). '
            'Cada mes es una cuota (4 meses = 4 cuotas mensuales).',
      ),
    ],
  );
}
