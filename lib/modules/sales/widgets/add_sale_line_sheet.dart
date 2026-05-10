import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/sales_controller.dart';

/// Abre el bottom sheet para agregar una línea al carrito desde la grilla de ventas.
///
/// **Flujo:** temperatura (tarjetas) → **Continuar** → presentación con precios
/// ([ProductModel.getPrice]) → **Confirmar** ejecuta [SalesController.addToCart],
/// actualiza [SalesController.selectedTemp] / [SalesController.selectedType] y
/// cierra. **Cancelar** en paso 1 cierra sin tocar el carrito. En UI, «Al clima»
/// corresponde a [Temperature.ambient]; el mapa de precios sigue la clave
/// técnica `Caliente`.
///
/// **UI:** usa [SheetDragHandle] desde `core`; el contenedor redondeado y los pies
/// son propios del archivo (no [RoundedDraggableSheetShell]). Entrada habitual:
/// [ListProducts] en `lib/modules/sales/widgets/list_products.dart`.
void openAddSaleLineSheet(ProductModel product) {
  Get.bottomSheet<void>(
    AddSaleLineSheet(product: product),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

enum _SaleLineSheetStep { temperature, presentation }

/// Estado interno del flujo temperatura → presentación (ver [openAddSaleLineSheet]).
class AddSaleLineSheet extends StatefulWidget {
  const AddSaleLineSheet({super.key, required this.product});

  final ProductModel product;

  @override
  State<AddSaleLineSheet> createState() => _AddSaleLineSheetState();
}

class _AddSaleLineSheetState extends State<AddSaleLineSheet> {
  final SalesController _c = SalesController.to;

  _SaleLineSheetStep _step = _SaleLineSheetStep.temperature;
  late Temperature _temperature;
  late UnitType _unit;

  @override
  void initState() {
    super.initState();
    _temperature = _c.selectedTemp.value;
    _unit = _c.selectedType.value;
  }

  bool get _isCold => _temperature == Temperature.cold;

  int _price(UnitType u) => widget.product.getPrice(u, _isCold);

  String _priceLine(UnitType u) {
    final p = _price(u);
    if (p <= 0) return 'Sin precio';
    if (u == UnitType.unit) return '${p.toCOP} c/u';
    return '${p.toCOP} total';
  }

  void _advanceToPresentation() {
    setState(() => _step = _SaleLineSheetStep.presentation);
  }

  void _confirmAdd() {
    _c.selectedTemp.value = _temperature;
    _c.selectedType.value = _unit;
    _c.addToCart(product: widget.product, type: _unit, temp: _temperature);
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final screenH = MediaQuery.sizeOf(context).height;
    final maxH = _step == _SaleLineSheetStep.temperature
        ? screenH * 0.5
        : screenH * 0.55;
    final name = widget.product.name.capitalizeFirst ?? widget.product.name;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          constraints: BoxConstraints(maxHeight: maxH),
          child: Material(
            color: Colors.transparent,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
                bottom: Radius.circular(16),
              ),
              child: ColoredBox(
                color: cs.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SheetDragHandle(color: cs.outlineVariant),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        4,
                        _step == _SaleLineSheetStep.presentation ? 4 : 20,
                        8,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              spacing: 6,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _step == _SaleLineSheetStep.temperature
                                      ? 'Temperatura'
                                      : 'Presentación',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface,
                                  ),
                                ),
                                LabeledRichText(
                                  label: 'Selecciona para ',
                                  value: name.capitalizeFirst ?? name,
                                  labelStyle: theme.textTheme.bodyMedium
                                      ?.copyWith(
                                        color: cs.onSurface.withValues(
                                          alpha: 0.55,
                                        ),
                                        fontWeight: FontWeight.w500,
                                      ),
                                  valueStyle: theme.textTheme.bodyMedium
                                      ?.copyWith(
                                        color: cs.onSurface,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          if (_step == _SaleLineSheetStep.presentation)
                            IconButton(
                              tooltip: 'Cerrar',
                              onPressed: () => Get.back<void>(),
                              icon: Icon(Icons.close, color: cs.onSurface),
                            ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: _step == _SaleLineSheetStep.temperature
                          ? _temperatureBody(cs, theme)
                          : _presentationBody(cs, theme),
                    ),

                    _footer(cs, theme),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _temperatureBody(ColorScheme cs, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      physics: const BouncingScrollPhysics(),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _TemperatureOptionCard(
                selected: _temperature == Temperature.cold,
                selectedBg: cs.primary,
                selectedOnColor: cs.onPrimary,
                unselectedBg: const Color(0xFFF4F5F7),
                title: Temperature.cold.label,
                subtitle: 'Ideal para beber',
                icon: Icons.ac_unit_rounded,
                iconCircleSelected: Colors.white24,
                iconCircleUnselected: Colors.grey.shade200,
                iconColorSelected: cs.onPrimary,
                iconColorUnselected: cs.primary,
                onTap: () => setState(() => _temperature = Temperature.cold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _TemperatureOptionCard(
                selected: _temperature == Temperature.ambient,
                selectedBg: cs.primary,
                selectedOnColor: cs.onPrimary,
                unselectedBg: const Color(0xFFF4F5F7),
                title: 'Al clima',
                subtitle: 'Sin refrigerar',
                icon: Icons.wb_sunny_rounded,
                iconCircleSelected: Colors.white24,
                iconCircleUnselected: Colors.grey.shade200,
                iconColorSelected: cs.onPrimary,
                iconColorUnselected: Colors.orange.shade700,
                onTap: () => setState(() => _temperature = Temperature.ambient),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _presentationBody(ColorScheme cs, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _PresentationTileCard.square(
                  selected: _unit == UnitType.unit,
                  cs: cs,
                  icon: Icons.sports_bar_rounded,
                  title: UnitType.unit.label,
                  priceLine: _priceLine(UnitType.unit),
                  onTap: () => setState(() => _unit = UnitType.unit),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PresentationTileCard.square(
                  selected: _unit == UnitType.sixpack,
                  cs: cs,
                  icon: Icons.grid_view_rounded,
                  title:
                      '${UnitType.sixpack.label} (x${UnitType.sixpack.multiplier})',
                  priceLine: _priceLine(UnitType.sixpack),
                  onTap: () => setState(() => _unit = UnitType.sixpack),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _PresentationTileCard.listRow(
            selected: _unit == UnitType.box,
            cs: cs,
            icon: Icons.inventory_2_outlined,
            title: '${UnitType.box.label} (x${UnitType.box.multiplier})',
            priceLine: _priceLine(UnitType.box),
            onTap: () => setState(() => _unit = UnitType.box),
          ),
        ],
      ),
    );
  }

  Widget _footer(ColorScheme cs, ThemeData theme) {
    if (_step == _SaleLineSheetStep.temperature) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: _advanceToPresentation,
              style: FilledButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Continuar',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => Get.back<void>(),
                child: Text(
                  'Cancelar',
                  style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.55),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TextButton.icon(
            onPressed: () {
              setState(() => _step = _SaleLineSheetStep.temperature);
            },
            icon: Icon(Icons.arrow_back_rounded, size: 20, color: cs.primary),
            label: Text(
              'Cambiar temperatura',
              style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600),
            ),
          ),
          const Spacer(),
          FilledButton(
            onPressed: _confirmAdd,
            style: FilledButton.styleFrom(
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Confirmar',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

class _TemperatureOptionCard extends StatelessWidget {
  const _TemperatureOptionCard({
    required this.selected,
    required this.selectedBg,
    required this.selectedOnColor,
    required this.unselectedBg,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconCircleSelected,
    required this.iconCircleUnselected,
    required this.iconColorSelected,
    required this.iconColorUnselected,
    required this.onTap,
  });

  final bool selected;
  final Color selectedBg;
  final Color selectedOnColor;
  final Color unselectedBg;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconCircleSelected;
  final Color iconCircleUnselected;
  final Color iconColorSelected;
  final Color iconColorUnselected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? selectedBg : unselectedBg;
    final onMain = selected ? selectedOnColor : const Color(0xFF2D2D2D);
    final onSub = selected
        ? selectedOnColor.withValues(alpha: 0.92)
        : Colors.grey.shade600;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? iconCircleSelected : iconCircleUnselected,
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: selected ? iconColorSelected : iconColorUnselected,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: onMain,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                  color: onSub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PresentationTileCard extends StatelessWidget {
  const _PresentationTileCard.square({
    required this.selected,
    required this.cs,
    required this.icon,
    required this.title,
    required this.priceLine,
    required this.onTap,
  }) : _square = true;

  const _PresentationTileCard.listRow({
    required this.selected,
    required this.cs,
    required this.icon,
    required this.title,
    required this.priceLine,
    required this.onTap,
  }) : _square = false;

  final bool _square;
  final bool selected;
  final ColorScheme cs;
  final IconData icon;
  final String title;
  final String priceLine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = Border.all(
      color: selected ? cs.primary : cs.outline.withValues(alpha: 0.35),
      width: selected ? 2 : 1,
    );
    final fill = selected ? cs.primary.withValues(alpha: 0.08) : cs.surface;

    if (_square) {
      return Material(
        color: fill,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 148,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: border,
            ),
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (selected)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: cs.primary,
                      size: 22,
                    ),
                  ),
                Align(
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 36, color: cs.primary),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        priceLine,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: border,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Stack(
            children: [
              if (selected)
                Positioned(
                  top: 0,
                  right: 36,
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: cs.primary,
                    size: 22,
                  ),
                ),
              Row(
                children: [
                  Icon(icon, size: 28, color: cs.primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          priceLine,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: cs.onSurface.withValues(alpha: 0.4),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
