import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/controllers/inventory_period_controller.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/open_period/inventory_period_product_count_form_body.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/web/inventory_period_product_count_page_body_web.dart';

/// Pantalla de arqueo en un solo paso: el usuario ingresa el conteo físico
/// por producto (precargado con lo que tiene la app) y al confirmar se compara
/// con el stock del sistema y se actualiza al conteo físico.
class InventoryPeriodProductCountPage extends StatefulWidget {
  const InventoryPeriodProductCountPage({super.key});

  @override
  State<InventoryPeriodProductCountPage> createState() =>
      _InventoryPeriodProductCountPageState();
}

class _InventoryPeriodProductCountPageState
    extends State<InventoryPeriodProductCountPage> {
  static const String _title = 'Arqueo de inventario';
  static const String _subtitle =
      'Ingresa cuántas unidades tienes físicamente por producto. Se comparan '
      'con lo que la app tiene registrado y el stock se actualiza a tu conteo.';
  static const String _confirmLabel = 'Guardar arqueo';

  final Map<String, TextEditingController> _controllers = {};
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  InventoryPeriodController get _controller => Get.find();

  List<ProductModel> get _products => _controller.products.toList();

  @override
  void initState() {
    super.initState();
    for (final p in _products) {
      _controllers[p.id] = TextEditingController(text: '${p.stockUnits}');
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _searchController.dispose();
    super.dispose();
  }

  void _copyFromStock() {
    for (final p in _products) {
      _controllers[p.id]?.text = '${p.stockUnits}';
    }
    setState(() {});
  }

  List<ProductModel> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _products;
    return _products.where((p) => p.name.toLowerCase().contains(q)).toList();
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
      out[entry.key] = int.tryParse(entry.value.text.trim()) ?? 0;
    }
    return out;
  }

  Future<void> _submit() async {
    if (_products.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure('No hay productos para arquear.'),
      );
      return;
    }

    await _controller.submitInstantCount(_collectUnits());
    if (_controller.activeSnapshot.value != null) {
      Get.back<void>();
    }
  }

  void _close() {
    if (_controller.submitting.value) return;
    Get.back<void>();
  }

  Widget _buildFormBody({
    required bool compact,
    required bool compactToolbar,
    required bool submitting,
    required bool hideSubtitle,
  }) {
    return InventoryPeriodProductCountFormBody(
      subtitle: _subtitle,
      isModal: hideSubtitle,
      compact: compact,
      compactToolbar: compactToolbar,
      filteredProducts: _filtered,
      controllers: _controllers,
      searchController: _searchController,
      showCopyFromStock: true,
      isSubmitting: submitting,
      filledCount: _filledCount,
      totalCount: _products.length,
      onSearchChanged: (v) => setState(() => _query = v),
      onCopyFromStock: _copyFromStock,
      onCountChanged: () => setState(() {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usesWideLayout = PlatformLayout.usesWideLayoutForContext(context);

    return Obx(() {
      final submitting = _controller.submitting.value;
      return PopScope(
        canPop: !submitting,
        child: CustomScaffold(
          title: _title,
          bodyMobile: LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(
                height: constraints.maxHeight,
                child: _buildFormBody(
                  compact: true,
                  compactToolbar: true,
                  submitting: submitting,
                  hideSubtitle: false,
                ),
              );
            },
          ),
          bodyWeb: InventoryPeriodProductCountPageBodyWeb(
            subtitle: _subtitle,
            confirmLabel: _confirmLabel,
            filledCount: _filledCount,
            totalCount: _products.length,
            isSubmitting: submitting,
            onSubmit: _submit,
            onClose: _close,
            formBody: _buildFormBody(
              compact: false,
              compactToolbar: false,
              submitting: submitting,
              hideSubtitle: true,
            ),
          ),
          bottomNavigationBar: usesWideLayout
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: _CountPageFooter(
                      confirmLabel: _confirmLabel,
                      isSubmitting: submitting,
                      onSubmit: _submit,
                      onClose: _close,
                    ),
                  ),
                ),
        ),
      );
    });
  }
}

class _CountPageFooter extends StatelessWidget {
  const _CountPageFooter({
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
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: OutlinedPrimaryButton(
            label: 'Cancelar',
            icon: Icons.close,
            onPressed: isSubmitting ? null : onClose,
          ),
        ),
        Expanded(
          child: PrimaryButton(
            label: confirmLabel,
            icon: Icons.check,
            isLoading: isSubmitting,
            onPressed: isSubmitting ? null : onSubmit,
          ),
        ),
      ],
    );
  }
}
