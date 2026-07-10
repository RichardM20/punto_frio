import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/open_period/inventory_period_product_count_row.dart';

/// Captura de unidades por producto (apertura o cierre de arqueo).
///
/// En vista ancha se muestra como modal centrado; en móvil como bottom sheet.
class InventoryPeriodProductCountSheet extends StatefulWidget {
  const InventoryPeriodProductCountSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.products,
    required this.initialUnits,
    required this.showCopyFromStock,
    required this.showDiscountField,
    required this.isSubmitting,
    required this.confirmLabel,
    required this.onConfirm,
    this.useModalShell = false,
  });

  final String title;
  final String subtitle;
  final List<ProductModel> products;
  final Map<String, int> initialUnits;
  final bool showCopyFromStock;
  final bool showDiscountField;
  final bool isSubmitting;
  final String confirmLabel;
  final Future<void> Function(Map<String, int> units, int discountCop) onConfirm;
  final bool useModalShell;

  @override
  State<InventoryPeriodProductCountSheet> createState() =>
      _InventoryPeriodProductCountSheetState();
}

class _InventoryPeriodProductCountSheetState
    extends State<InventoryPeriodProductCountSheet> {
  final Map<String, TextEditingController> _controllers = {};
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    for (final p in widget.products) {
      final initial = widget.initialUnits[p.id] ?? 0;
      _controllers[p.id] = TextEditingController(text: '$initial');
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _discountController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _copyFromStock() {
    for (final p in widget.products) {
      _controllers[p.id]?.text = '${p.stockUnits}';
    }
    setState(() {});
  }

  List<ProductModel> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.products;
    return widget.products
        .where((p) => p.name.toLowerCase().contains(q))
        .toList();
  }

  int get _filledCount {
    var count = 0;
    for (final c in _controllers.values) {
      final v = int.tryParse(c.text.trim()) ?? 0;
      if (v > 0) count++;
    }
    return count;
  }

  Map<String, int> _collectUnits() {
    final out = <String, int>{};
    for (final entry in _controllers.entries) {
      final v = int.tryParse(entry.value.text.trim()) ?? 0;
      if (v > 0) out[entry.key] = v;
    }
    return out;
  }

  Future<void> _submit() async {
    final units = _collectUnits();
    if (units.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Indica al menos un producto con unidades mayores a cero.',
        ),
      );
      return;
    }
    final discount = widget.showDiscountField
        ? (extractNumbersOnly(_discountController.text) ?? 0)
        : 0;
    await widget.onConfirm(units, discount);
  }

  void _close() {
    if (widget.isSubmitting) return;
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.useModalShell) {
      return _InventoryPeriodProductCountModalShell(
        title: widget.title,
        subtitle: widget.subtitle,
        isSubmitting: widget.isSubmitting,
        confirmLabel: widget.confirmLabel,
        onClose: _close,
        onSubmit: _submit,
        body: _buildFormBody(isModal: true),
      );
    }

    final maxH = MediaQuery.sizeOf(context).height * 0.9;
    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: widget.title,
      titleTrailing: widget.showCopyFromStock
          ? IconButton(
              tooltip: 'Copiar stock actual',
              onPressed: widget.isSubmitting ? null : _copyFromStock,
              icon: Icon(
                Icons.content_copy_outlined,
                color: AppDesignColors.primary,
              ),
            )
          : null,
      body: _buildFormBody(isModal: false),
      footer: _SheetFooter(
        confirmLabel: widget.confirmLabel,
        isSubmitting: widget.isSubmitting,
        onSubmit: _submit,
        onClose: _close,
      ),
    );
  }

  Widget _buildFormBody({required bool isModal}) {
    final filtered = _filtered;
    final filled = _filledCount;
    final total = widget.products.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isModal) ...[
          Text(
            widget.subtitle,
            style: AppDesignTextStyles.regularInter13(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (isModal)
          _ModalToolbar(
            searchController: _searchController,
            onSearchChanged: (v) => setState(() => _query = v),
            showCopyFromStock: widget.showCopyFromStock,
            isSubmitting: widget.isSubmitting,
            onCopyFromStock: _copyFromStock,
          )
        else
          _MobileToolbar(
            searchController: _searchController,
            onSearchChanged: (v) => setState(() => _query = v),
            showCopyFromStock: widget.showCopyFromStock,
            isSubmitting: widget.isSubmitting,
            onCopyFromStock: _copyFromStock,
          ),
        const SizedBox(height: 10),
        _CountSummaryChip(filled: filled, total: total),
        const SizedBox(height: 10),
        if (isModal)
          InventoryPeriodProductCountTableHeader(
            showStockColumn: widget.showCopyFromStock,
          ),
        if (isModal) const SizedBox(height: 6),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'No hay productos que coincidan con la búsqueda.',
                    textAlign: TextAlign.center,
                    style: AppDesignTextStyles.regularInter13(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => SizedBox(height: isModal ? 4 : 8),
                  itemBuilder: (context, index) {
                    final product = filtered[index];
                    final ctrl = _controllers[product.id]!;
                    return InventoryPeriodProductCountRow(
                      productName: product.name,
                      controller: ctrl,
                      enabled: !widget.isSubmitting,
                      stockUnits: widget.showCopyFromStock
                          ? product.stockUnits
                          : null,
                      showStockColumn: widget.showCopyFromStock,
                      useTableLayout: isModal,
                      zebra: index.isOdd,
                      onChanged: () => setState(() {}),
                    );
                  },
                ),
        ),
        if (widget.showDiscountField) ...[
          const SizedBox(height: 12),
          PriceInputField(
            labelText: 'Descuento del periodo (COP)',
            controller: _discountController,
            showCurrencyPrefix: false,
          ),
        ],
      ],
    );
  }
}

class _CountSummaryChip extends StatelessWidget {
  const _CountSummaryChip({required this.filled, required this.total});

  final int filled;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppDesignColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppDesignColors.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 18,
            color: AppDesignColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$filled de $total productos con unidades',
              style: AppDesignTextStyles.semiboldInter13(
                AppDesignColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileToolbar extends StatelessWidget {
  const _MobileToolbar({
    required this.searchController,
    required this.onSearchChanged,
    required this.showCopyFromStock,
    required this.isSubmitting,
    required this.onCopyFromStock,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final bool showCopyFromStock;
  final bool isSubmitting;
  final VoidCallback onCopyFromStock;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        CustomTextField(
          labelText: 'Buscar producto',
          controller: searchController,
          onChanged: onSearchChanged,
        ),
        if (showCopyFromStock)
          OutlinedPrimaryButton(
            label: 'Copiar stock actual',
            icon: Icons.content_copy_outlined,
            onPressed: isSubmitting ? null : onCopyFromStock,
          ),
      ],
    );
  }
}

class _ModalToolbar extends StatelessWidget {
  const _ModalToolbar({
    required this.searchController,
    required this.onSearchChanged,
    required this.showCopyFromStock,
    required this.isSubmitting,
    required this.onCopyFromStock,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final bool showCopyFromStock;
  final bool isSubmitting;
  final VoidCallback onCopyFromStock;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(
          child: CustomTextField(
            labelText: 'Buscar producto',
            controller: searchController,
            onChanged: onSearchChanged,
          ),
        ),
        if (showCopyFromStock)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: OutlinedPrimaryButton(
              label: 'Copiar stock',
              icon: Icons.content_copy_outlined,
              onPressed: isSubmitting ? null : onCopyFromStock,
            ),
          ),
      ],
    );
  }
}

class _SheetFooter extends StatelessWidget {
  const _SheetFooter({
    required this.confirmLabel,
    required this.isSubmitting,
    required this.onSubmit,
    required this.onClose,
  });

  final String confirmLabel;
  final bool isSubmitting;
  final Future<void> Function() onSubmit;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(
          label: confirmLabel,
          icon: Icons.check,
          isLoading: isSubmitting,
          onPressed: isSubmitting ? null : onSubmit,
        ),
        const SizedBox(height: 8),
        OutlinedPrimaryButton(
          label: 'Cerrar',
          icon: Icons.close,
          onPressed: isSubmitting ? null : onClose,
        ),
      ],
    );
  }
}

/// Encabezado de columnas en vista modal (escritorio).
class InventoryPeriodProductCountTableHeader extends StatelessWidget {
  const InventoryPeriodProductCountTableHeader({
    super.key,
    this.showStockColumn = true,
  });

  final bool showStockColumn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: showStockColumn ? 5 : 7,
            child: Text(
              'PRODUCTO',
              style: AppDesignTextStyles.semiboldInter11(
                AppDesignColors.onSurfaceMuted,
              ),
            ),
          ),
          if (showStockColumn)
            Expanded(
              flex: 2,
              child: Text(
                'STOCK SISTEMA',
                textAlign: TextAlign.center,
                style: AppDesignTextStyles.semiboldInter11(
                  AppDesignColors.onSurfaceMuted,
                ),
              ),
            ),
          Expanded(
            flex: 2,
            child: Text(
              'UNIDADES',
              textAlign: TextAlign.right,
              style: AppDesignTextStyles.semiboldInter11(
                AppDesignColors.onSurfaceMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InventoryPeriodProductCountModalShell extends StatelessWidget {
  const _InventoryPeriodProductCountModalShell({
    required this.title,
    required this.subtitle,
    required this.isSubmitting,
    required this.confirmLabel,
    required this.onClose,
    required this.onSubmit,
    required this.body,
  });

  final String title;
  final String subtitle;
  final bool isSubmitting;
  final String confirmLabel;
  final VoidCallback onClose;
  final Future<void> Function() onSubmit;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.88;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: LayoutService.historyListMaxWidth,
        maxHeight: maxH,
      ),
      child: Material(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 12, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppDesignTextStyles.semiboldInter20(
                            AppDesignColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: AppDesignTextStyles.regularInter13(
                            AppDesignColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: isSubmitting ? null : onClose,
                    icon: Icon(
                      Icons.close,
                      color: AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: AppDesignColors.dividerAlpha35),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: body,
              ),
            ),
            Divider(height: 1, color: AppDesignColors.dividerAlpha35),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: DialogActionButtonRow(
                secondaryLabel: 'Cancelar',
                primaryLabel: confirmLabel,
                onSecondary: onClose,
                onPrimary: isSubmitting ? null : onSubmit,
                isLoading: isSubmitting,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
