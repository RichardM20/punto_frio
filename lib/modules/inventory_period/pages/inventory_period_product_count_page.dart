import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/actions/open_inventory_period_discount_sheet.dart';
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
  final TextEditingController _discountController = TextEditingController(
    text: '0',
  );
  String _query = '';
  Worker? _productsWorker;

  InventoryPeriodController get _controller => Get.find();

  List<ProductModel> get _products => _controller.products.toList();

  @override
  void initState() {
    super.initState();
    // Los productos pueden no estar cargados si se entra por deep link directo
    // (el controller los carga async en su onInit), así que sembramos los
    // campos de conteo también cuando el listado llegue.
    _seedMissingControllers();
    _productsWorker = ever<List<ProductModel>>(_controller.products, (_) {
      if (_seedMissingControllers() && mounted) setState(() {});
    });
  }

  /// Crea el `TextEditingController` de cada producto que aún no lo tenga,
  /// precargado con el stock actual de la app. Devuelve `true` si agregó alguno.
  bool _seedMissingControllers() {
    var changed = false;
    for (final p in _products) {
      _controllers.putIfAbsent(p.id, () {
        changed = true;
        return TextEditingController(text: '${p.stockUnits}');
      });
    }
    return changed;
  }

  @override
  void dispose() {
    _productsWorker?.dispose();
    for (final c in _controllers.values) {
      c.dispose();
    }
    _searchController.dispose();
    _discountController.dispose();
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

  /// Guardado web: el descuento vive inline en el panel lateral.
  Future<void> _submit() async {
    final discount = extractNumbersOnly(_discountController.text) ?? 0;
    await _submitWithDiscount(discount);
  }

  /// Guardado mobile: pide el descuento en una hoja antes de confirmar.
  Future<void> _submitFromMobile() async {
    if (_products.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure('No hay productos para arquear.'),
      );
      return;
    }

    final discount = await openInventoryPeriodDiscountSheet(
      initialValue: _discountController.text,
      confirmLabel: _confirmLabel,
    );
    if (discount == null || !mounted) return;
    _discountController.text = discount == 0 ? '' : '$discount';

    // El Future del bottom sheet resuelve al iniciar su cierre, no al
    // terminarlo. Esperamos a que termine la animación antes de abrir el modal
    // de carga y guardar, para no competir con la pila de navegación.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    await _submitWithDiscount(discount);
  }

  Future<void> _submitWithDiscount(int discountCop) async {
    if (_products.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure('No hay productos para arquear.'),
      );
      return;
    }

    showBlockingLoadingDialog(
      title: 'Guardando arqueo…',
      subtitle: 'Actualizando el stock al conteo físico.',
    );
    var success = false;
    try {
      success = await _controller.submitInstantCount(
        _collectUnits(),
        periodDiscountCop: discountCop,
      );
    } finally {
      dismissBlockingLoadingDialog();
    }

    if (!mounted) return;
    if (success) {
      Get.back<void>();
      CustomSnackbar.showSuccess(
        title: 'Arqueo',
        message: 'Arqueo guardado. Stock actualizado al conteo físico.',
      );
    }
  }

  void _close() {
    if (_controller.submitting.value) return;
    Get.back<void>();
  }

  void _openHelp() {
    Get.dialog<void>(
      CustomAlertDialog(
        title: '¿Cómo hacer el arqueo?',
        saveButtonLabel: 'ENTENDIDO',
        showCancelButton: false,
        content: Text(
          _subtitle,
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        onSave: () => Get.back<void>(),
      ),
      barrierDismissible: true,
    );
  }

  Widget _buildFormBody({
    required bool compact,
    required bool compactToolbar,
    required bool submitting,
    required bool hideSubtitle,
    required bool showDiscountField,
  }) {
    return InventoryPeriodProductCountFormBody(
      subtitle: _subtitle,
      isModal: hideSubtitle,
      compact: compact,
      compactToolbar: compactToolbar,
      filteredProducts: _filtered,
      controllers: _controllers,
      searchController: _searchController,
      discountController: _discountController,
      showCopyFromStock: true,
      showDiscountField: showDiscountField,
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
          actions: [
            IconButton(
              icon: const Icon(Icons.help_outline),
              tooltip: 'Ayuda',
              onPressed: _openHelp,
            ),
          ],
          bodyMobile: LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(
                height: constraints.maxHeight,
                child: _buildFormBody(
                  compact: true,
                  compactToolbar: true,
                  submitting: submitting,
                  hideSubtitle: true,
                  showDiscountField: false,
                ),
              );
            },
          ),
          bodyWeb: InventoryPeriodProductCountPageBodyWeb(
            confirmLabel: _confirmLabel,
            discountController: _discountController,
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
              showDiscountField: false,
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
                      onSubmit: _submitFromMobile,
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
        CancelTextButton(height: 55, onPressed: isSubmitting ? null : onClose),
        Expanded(
          child: PrimaryButton(
            label: confirmLabel,
            isLoading: isSubmitting,
            onPressed: isSubmitting ? null : onSubmit,
          ),
        ),
      ],
    );
  }
}
