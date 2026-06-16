import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/cash_shift_sheet_helpers.dart';

class ModalCloseShiftStep2 extends StatefulWidget {
  const ModalCloseShiftStep2({super.key});

  @override
  State<ModalCloseShiftStep2> createState() => _ModalCloseShiftStep2State();
}

class _ModalCloseShiftStep2State extends State<ModalCloseShiftStep2> {
  final _contadoPrincipalController = TextEditingController(text: '1218000');
  final _contadoAuxiliarController = TextEditingController(text: '47000');
  final _notasController = TextEditingController();

  @override
  void dispose() {
    _contadoPrincipalController.dispose();
    _contadoAuxiliarController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: LayoutService.dialogMaxW(context)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título y stepper
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cerrar caja',
                        style: AppDesignTextStyles.semiboldInter20(
                          AppDesignColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Paso 2 de 3 · Arqueo',
                        style: AppDesignTextStyles.regularInter14(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Get.back<void>(),
                  icon: const Icon(Icons.close),
                  color: AppDesignColors.onSurfaceVariant,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Tabla de arqueo
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppDesignColors.divider),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 16,
                  horizontalMargin: 16,
                  headingRowColor: WidgetStateProperty.all(
                    AppDesignColors.surfaceContainerLow,
                  ),
                  columns: const [
                    DataColumn(label: Text('CUENTA')),
                    DataColumn(label: Text('ESPERADO')),
                    DataColumn(label: Text('CONTADO')),
                    DataColumn(label: Text('DIFERENCIA')),
                  ],
                  rows: [
                    // Fila Caja Principal
                    DataRow(
                      cells: [
                        DataCell(
                          Text(
                            'Caja Principal',
                            style: AppDesignTextStyles.semiboldInter14(
                              AppDesignColors.onSurface,
                            ),
                          ),
                        ),
                        const DataCell(Text(r'$ 1.218.000')),
                        DataCell(
                          SizedBox(
                            width: 130,
                            child: PriceInputField(
                              controller: _contadoPrincipalController,
                              validator: (_) => null,
                            ),
                          ),
                        ),
                        DataCell(
                          Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppDesignColors.success,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Cuadra',
                                style: AppDesignTextStyles.semiboldInter14(
                                  AppDesignColors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // Fila Caja auxiliar (con error)
                    DataRow(
                      color: WidgetStateProperty.all(
                        AppDesignColors.errorSurface.withValues(alpha: 0.3),
                      ),
                      cells: [
                        DataCell(
                          Text(
                            'Caja auxiliar',
                            style: AppDesignTextStyles.semiboldInter14(
                              AppDesignColors.onSurface,
                            ),
                          ),
                        ),
                        const DataCell(Text(r'$ 62.000')),
                        DataCell(
                          SizedBox(
                            width: 130,
                            child: PriceInputField(
                              controller: _contadoAuxiliarController,
                              validator: (_) => null,
                            ),
                          ),
                        ),
                        DataCell(
                          Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: AppDesignColors.error,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                r'Faltante -$15.000',
                                style: AppDesignTextStyles.semiboldInter14(
                                  AppDesignColors.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            CustomTextField(
              controller: _notasController,
              labelText: 'Notas (obligatorio)',
              hintText: 'Explica la diferencia en el arqueo...',
              maxLines: 3,
              validator: (_) => null,
            ),
            const SizedBox(height: 16),

            // Diferencia total
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppDesignColors.errorSurface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppDesignColors.error.withValues(alpha: 0.2),
                ),
              ),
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
                    r'− $ 15.000',
                    style: AppDesignTextStyles.extraBoldManrope22(
                      AppDesignColors.error,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            cashShiftDialogActions(
              secondaryLabel: 'Volver',
              primaryLabel: 'Continuar',
              primaryIcon: Icons.arrow_forward,
              onPrimary: () {},
            ),
          ],
        ),
      ),
    );
  }
}
