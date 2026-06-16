import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/cash_shift_sheet_helpers.dart';

class ModalCloseShiftStep1 extends StatelessWidget {
  const ModalCloseShiftStep1({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAlertDialog(
      title: 'Cerrar caja',
      content: ConstrainedBox(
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
                          'Paso 1 de 3 · Resumen',
                          style: AppDesignTextStyles.regularInter14(
                            AppDesignColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Botón cerrar (X)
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

              // Tabla de resumen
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
                      DataColumn(label: Text('Cuenta')),
                      DataColumn(label: Text('Apertura')),
                      DataColumn(label: Text('+Ventas')),
                      DataColumn(label: Text('+Ingresos')),
                      DataColumn(label: Text('-Gastos')),
                      DataColumn(label: Text('-Compras')),
                      DataColumn(label: Text('Esperado')),
                    ],
                    rows: [
                      // Fila Caja Principal
                      DataRow(
                        cells: [
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Caja Principal',
                                  style: AppDesignTextStyles.semiboldInter14(
                                    AppDesignColors.onSurface,
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.only(top: 2),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppDesignColors.primaryExtraLight,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'CAJA MAYOR',
                                    style: AppDesignTextStyles.semiboldInter11(
                                      AppDesignColors.primaryDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const DataCell(Text(r'$ 800.000')),
                          const DataCell(Text(r'$ 450.000')),
                          const DataCell(Text(r'$ 0')),
                          const DataCell(Text(r'$ 32.000')),
                          const DataCell(Text(r'$ 0')),
                          DataCell(
                            Text(
                              r'$ 1.218.000',
                              style: AppDesignTextStyles.boldInter14(
                                AppDesignColors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Fila Caja auxiliar
                      DataRow(
                        cells: [
                          const DataCell(Text('Caja auxiliar')),
                          const DataCell(Text(r'$ 50.000')),
                          const DataCell(Text(r'$ 0')),
                          const DataCell(Text(r'$ 0')),
                          const DataCell(Text(r'$ 0')),
                          const DataCell(Text(r'$ 0')),
                          DataCell(
                            Text(
                              r'$ 50.000',
                              style: AppDesignTextStyles.boldInter14(
                                AppDesignColors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Fila total
                      DataRow(
                        color: WidgetStateProperty.all(
                          AppDesignColors.primaryExtraLight,
                        ),
                        cells: [
                          DataCell(
                            Text(
                              'TOTAL',
                              style: AppDesignTextStyles.boldInter14(
                                AppDesignColors.onSurface,
                              ),
                            ),
                          ),
                          const DataCell(Text(r'$ 850.000')),
                          const DataCell(Text(r'$ 450.000')),
                          const DataCell(Text(r'$ 0')),
                          const DataCell(Text(r'$ 32.000')),
                          const DataCell(Text(r'$ 0')),
                          DataCell(
                            Text(
                              r'$ 1.268.000',
                              style: AppDesignTextStyles.extraBoldInter16(
                                AppDesignColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Total esperado destacado (como en el diseño web)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppDesignColors.primaryExtraLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total esperado en caja',
                      style: AppDesignTextStyles.semiboldInter14(
                        AppDesignColors.primaryDark,
                      ),
                    ),
                    Text(
                      r'$ 1.280.000',
                      style: AppDesignTextStyles.extraBoldManrope26(
                        AppDesignColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              cashShiftDialogActions(
                secondaryLabel: 'Cancelar',
                primaryLabel: 'Continuar al arqueo',
                primaryIcon: Icons.arrow_forward,
                onPrimary: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
