import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/quarter_extracts/actions/open_quarter_picker.dart';
import 'package:punto_frio_donde_angel/modules/quarter_extracts/widgets/picker/quarter_picker_content.dart';
import 'package:punto_frio_donde_angel/modules/quarter_extracts/widgets/shared/quarter_extract_type_tile.dart';

/// Hub de extractos trimestrales (ventas y compras).
class QuarterExtractsPage extends StatelessWidget {
  const QuarterExtractsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final caps = AuthorizationService.instance.capabilities;
    final showExtracts = caps.canAccessQuarterExtracts;

    return CustomScaffold(
      title: 'Extractos',
      bodyMobile: _QuarterExtractsBody(showExtracts: showExtracts, wide: false),
      bodyWeb: _QuarterExtractsBody(showExtracts: showExtracts, wide: true),
    );
  }
}

class _QuarterExtractsBody extends StatelessWidget {
  const _QuarterExtractsBody({required this.showExtracts, required this.wide});

  final bool showExtracts;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    if (!showExtracts) {
      return Center(
        child: Text(
          'No tienes permiso para exportar extractos.',
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceMuted,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    final tiles = <Widget>[
      QuarterExtractTypeTile(
        title: 'Extracto de ventas',
        subtitle:
            'Total vendido y detalle por producto por trimestre calendario.',
        icon: Icons.point_of_sale_outlined,
        onTap: () =>
            openQuarterPicker(context: context, kind: QuarterExtractKind.sales),
      ),
      QuarterExtractTypeTile(
        title: 'Extracto de compras',
        subtitle:
            'Total comprado y productos surtidos por trimestre calendario.',
        icon: Icons.shopping_cart_outlined,
        onTap: () => openQuarterPicker(
          context: context,
          kind: QuarterExtractKind.purchases,
        ),
      ),
    ];

    if (wide && tiles.length > 1) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Wrap(
              spacing: 16,
              runSpacing: 16,
              children: tiles
                  .map(
                    (tile) => SizedBox(
                      width: (constraints.maxWidth - 16) / 2,
                      child: tile,
                    ),
                  )
                  .toList(),
            ),
          );
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: tiles.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, index) => tiles[index],
    );
  }
}
