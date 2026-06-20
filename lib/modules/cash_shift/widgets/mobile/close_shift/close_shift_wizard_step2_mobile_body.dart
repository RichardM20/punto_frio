import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_flow.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/close_cash_shift_wizard_controller.dart';

/// Paso 2 del wizard — arqueo por cuenta en cards (Stitch mobile 09).
class CloseShiftWizardStep2MobileBody extends StatefulWidget {
  const CloseShiftWizardStep2MobileBody({
    super.key,
    required this.wizard,
  });

  final CloseCashShiftWizardController wizard;

  @override
  State<CloseShiftWizardStep2MobileBody> createState() =>
      _CloseShiftWizardStep2MobileBodyState();
}

class _CloseShiftWizardStep2MobileBodyState
    extends State<CloseShiftWizardStep2MobileBody> {
  @override
  void initState() {
    super.initState();
    for (final controller in widget.wizard.countedControllers.values) {
      controller.addListener(_refresh);
    }
    widget.wizard.notesController.addListener(_refresh);
  }

  @override
  void dispose() {
    for (final controller in widget.wizard.countedControllers.values) {
      controller.removeListener(_refresh);
    }
    widget.wizard.notesController.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final wizard = widget.wizard;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ingresa el dinero físico encontrado en cada caja.',
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        ...wizard.arqueoAccountLedgers.map((account) {
          final variance = wizard.varianceFor(account.accountId);
          final isError = variance != 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _ArqueoAccountCard(
              nombre: account.accountName,
              badgeText: wizard.varianceBadgeLabel(account.accountId),
              badgeColor: isError
                  ? AppDesignColors.errorSurface
                  : AppDesignColors.successSurface,
              badgeTextColor: isError
                  ? AppDesignColors.error
                  : AppDesignColors.onSuccess,
              esperado: wizard.expectedFor(account.accountId).toCOP,
              contadoController: wizard.countedControllers[account.accountId]!,
              isError: isError,
            ),
          );
        }),
        if (wizard.cashVariancesRequireNotes) ...[
          const SizedBox(height: 4),
          CustomTextField(
            controller: wizard.notesController,
            labelText: 'Notas (obligatorio si hay diferencia)',
            hintText: 'Explica la diferencia en el arqueo...',
            maxLines: 3,
            validator: (_) => null,
          ),
        ],
      ],
    );
  }
}

/// Diferencia total fija en el pie del sheet (Stitch mobile 09).
class CloseShiftWizardStep2MobileFooterSummary extends StatefulWidget {
  const CloseShiftWizardStep2MobileFooterSummary({super.key});

  @override
  State<CloseShiftWizardStep2MobileFooterSummary> createState() =>
      _CloseShiftWizardStep2MobileFooterSummaryState();
}

class _CloseShiftWizardStep2MobileFooterSummaryState
    extends State<CloseShiftWizardStep2MobileFooterSummary> {
  @override
  void initState() {
    super.initState();
    for (final controller in closeCashShiftWizard.countedControllers.values) {
      controller.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    for (final controller in closeCashShiftWizard.countedControllers.values) {
      controller.removeListener(_refresh);
    }
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final wizard = closeCashShiftWizard;
    final totalVariance = wizard.totalVarianceCop;
    final varianceColor = totalVariance == 0
        ? AppDesignColors.onSurface
        : AppDesignColors.error;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Diferencia total:',
            style: AppDesignTextStyles.semiboldInter14(
              AppDesignColors.onSurface,
            ),
          ),
          Text(
            totalVariance.toCOP,
            style: AppDesignTextStyles.extraBoldManrope22(varianceColor),
          ),
        ],
      ),
    );
  }
}

class _ArqueoAccountCard extends StatelessWidget {
  const _ArqueoAccountCard({
    required this.nombre,
    required this.badgeText,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.esperado,
    required this.contadoController,
    required this.isError,
  });

  final String nombre;
  final String badgeText;
  final Color badgeColor;
  final Color badgeTextColor;
  final String esperado;
  final TextEditingController contadoController;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isError ? AppDesignColors.error : AppDesignColors.divider,
          width: isError ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  nombre,
                  style: AppDesignTextStyles.boldInter16(
                    AppDesignColors.onSurface,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: AppDesignTextStyles.semiboldInter11(badgeTextColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Esperado: $esperado',
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          PriceInputField(
            controller: contadoController,
            labelText: 'Contado (COP)',
            validator: (_) => null,
          ),
        ],
      ),
    );
  }
}
