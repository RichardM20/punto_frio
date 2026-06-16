// lib/screens/reporte_z_preview_web.dart
import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class ReporteZPreviewWeb extends StatelessWidget {
  const ReporteZPreviewWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppDesignColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppDesignColors.onSurface04,
                      blurRadius: 12,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Negocio',
                          style: AppDesignTextStyles.semiboldInter20(
                            AppDesignColors.onSurface,
                          ),
                        ),
                        Text(
                          '16 jun 2026',
                          style: AppDesignTextStyles.regularInter14(
                            AppDesignColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppDesignColors.primaryExtraLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'CIERRE Z #842',
                        style: AppDesignTextStyles.semiboldInter11(
                          AppDesignColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Grid 2 columnas: Período y Ventas
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildCard(
                      title: 'PERÍODO DEL TURNO',
                      children: [
                        _buildDetailRow('Apertura', '16 jun, 8:00 a. m.'),
                        _buildDetailRow('Cierre', '16 jun, 10:30 p. m.'),
                        _buildDetailRow('Usuario', 'Ángel'),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildCard(
                      title: 'VENTAS DEL TURNO',
                      children: [
                        _buildTable(
                          headers: ['Método de Pago', 'Subtotal'],
                          rows: [
                            ['Efectivo Caja Principal', r'$ 400.000'],
                            ['Banco', r'$ 50.000'],
                          ],
                          total: r'$ 450.000',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Otros movimientos (fila horizontal)
              _buildCard(
                title: 'OTROS MOVIMIENTOS',
                children: [
                  Row(
                    children: [
                      _buildSmallStat(
                        'Gastos',
                        r'-$ 32.000',
                        AppDesignColors.error,
                      ),
                      const SizedBox(width: 24),
                      _buildSmallStat('Compras', r'$ 0'),
                      const SizedBox(width: 24),
                      _buildSmallStat('Transferencias', r'$ 0'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Arqueo
              _buildCard(
                title: 'ARQUEO DE EFECTIVO',
                children: [
                  _buildArqueoTableWeb(
                    rows: [
                      {
                        'cuenta': 'Caja Principal',
                        'esperado': r'$ 1.218.000',
                        'contado': r'$ 1.218.000',
                        'badge': 'CUADRA',
                        'badgeColor': AppDesignColors.successSurface,
                        'badgeTextColor': AppDesignColors.onSuccess,
                        'diferencia': r'$ 0',
                      },
                      {
                        'cuenta': 'Caja auxiliar',
                        'esperado': r'$ 50.000',
                        'contado': r'$ 35.000',
                        'badge': 'Faltante',
                        'badgeColor': AppDesignColors.errorSurface,
                        'badgeTextColor': AppDesignColors.error,
                        'diferencia': r'-$ 15.000',
                      },
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Resumen de Caja Mayor:',
                        style: AppDesignTextStyles.semiboldInter14(
                          AppDesignColors.onSurface,
                        ),
                      ),
                      Text(
                        r'$ 1.218.000',
                        style: AppDesignTextStyles.extraBoldManrope22(
                          AppDesignColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Footer y firma
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppDesignColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Firmado digitalmente por Admin POS #001',
                      style: AppDesignTextStyles.regularInter12(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: 140,
                          child: OutlinedPrimaryButton(
                            label: 'Compartir',
                            icon: Icons.share,
                            onPressed: () {},
                            height: 40,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 180,
                          child: PrimaryButton(
                            label: 'Descargar PDF',
                            icon: Icons.download,
                            onPressed: () {},
                            height: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppDesignTextStyles.semiboldInter12(
              AppDesignColors.onSurfaceVariant,
            ).copyWith(letterSpacing: 0.5),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: AppDesignTextStyles.semiboldInter14(
              AppDesignColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable({
    required List<String> headers,
    required List<List<String>> rows,
    required String total,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: headers
              .map(
                (h) => Expanded(
                  child: Text(
                    h,
                    style: AppDesignTextStyles.semiboldInter11(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 4),
        ...rows.map(
          (row) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: row
                  .map(
                    (cell) => Expanded(
                      child: Text(
                        cell,
                        style: AppDesignTextStyles.regularInter14(
                          AppDesignColors.onSurface,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        const Divider(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total',
              style: AppDesignTextStyles.boldInter14(AppDesignColors.onSurface),
            ),
            Text(
              total,
              style: AppDesignTextStyles.boldInter16(AppDesignColors.onSurface),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSmallStat(String label, String value, [Color? color]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppDesignTextStyles.regularInter12(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: AppDesignTextStyles.semiboldInter14(
            color ?? AppDesignColors.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildArqueoTableWeb({required List<Map<String, dynamic>> rows}) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                'Cuenta',
                style: AppDesignTextStyles.boldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
            Expanded(
              child: Text(
                'Esperado',
                style: AppDesignTextStyles.boldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
            Expanded(
              child: Text(
                'Contado',
                style: AppDesignTextStyles.boldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
            Expanded(
              child: Text(
                'Diferencia',
                style: AppDesignTextStyles.boldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 12),
        ...rows.map(
          (row) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    row['cuenta'] as String,
                    style: AppDesignTextStyles.semiboldInter14(
                      AppDesignColors.onSurface,
                    ),
                  ),
                ),
                Expanded(child: Text(row['esperado'] as String)),
                Expanded(child: Text(row['contado'] as String)),
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: row['badgeColor'] as Color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          row['badge'] as String,
                          style: AppDesignTextStyles.semiboldInter11(
                            row['badgeTextColor'] as Color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        row['diferencia'] as String,
                        style: AppDesignTextStyles.semiboldInter14(
                          row['badgeTextColor'] as Color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
