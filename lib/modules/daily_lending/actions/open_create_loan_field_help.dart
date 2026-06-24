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

/// Ayuda sobre Fijo vs Variable en el formulario de nuevo préstamo.
void openCreateLoanInterestModeHelp() {
  _openCreateLoanFieldHelp(
    title: 'Tipo de interés',
    items: const [
      CreateLoanFieldHelpItem(
        heading: 'Fijo',
        body:
            'El interés se calcula sobre el capital según el porcentaje '
            'y la duración del plazo. El total a pagar queda definido '
            'desde el inicio del préstamo.',
      ),
      CreateLoanFieldHelpItem(
        heading: 'Variable',
        body:
            'El interés se devenga día a día sobre el capital pendiente. '
            'El plan de cuotas es estimado y puede variar según los abonos '
            'y el tiempo transcurrido.',
      ),
    ],
  );
}

/// Ayuda sobre Días / Semanas / Meses en el formulario de nuevo préstamo.
void openCreateLoanTermUnitHelp() {
  _openCreateLoanFieldHelp(
    title: 'Unidad de plazo',
    items: const [
      CreateLoanFieldHelpItem(
        heading: 'Días',
        body: 'Indica cuántos días dura el préstamo.',
      ),
      CreateLoanFieldHelpItem(
        heading: 'Semanas',
        body: 'Indica cuántas semanas dura el préstamo (1 semana = 7 días).',
      ),
      CreateLoanFieldHelpItem(
        heading: 'Meses',
        body: 'Indica cuántos meses dura el préstamo (1 mes = 30 días).',
      ),
    ],
  );
}
