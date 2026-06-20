import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/open_shift/open_shift_form_data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/open_shift/open_shift_main_cash_card.dart';
import 'package:punto_frio_donde_angel/modules/financial/financial.dart';

/// Formulario compartido: caja mayor (lectura), caja menor operativa y banco del turno.
class OpenShiftForm extends StatefulWidget {
  const OpenShiftForm({super.key, this.twoColumnAccounts = false});

  /// En web, dropdown e input de cada sección en la misma fila.
  final bool twoColumnAccounts;

  @override
  State<OpenShiftForm> createState() => OpenShiftFormState();
}

class OpenShiftFormState extends State<OpenShiftForm> {
  final TextEditingController _minorFundController = TextEditingController(
    text: '0',
  );
  final TextEditingController _bankOpeningController = TextEditingController();
  String? _selectedMinorId;
  String? _selectedBankId;

  @override
  void dispose() {
    _minorFundController.dispose();
    _bankOpeningController.dispose();
    super.dispose();
  }

  FinancialAccountModel? _selectedBank(
    List<FinancialAccountModel> bankAccounts,
  ) {
    if (_selectedBankId == null) return null;
    for (final account in bankAccounts) {
      if (account.id == _selectedBankId) return account;
    }
    return null;
  }

  void _fillBankOpeningBalance(FinancialAccountModel? account) {
    if (account == null) {
      _bankOpeningController.clear();
      return;
    }
    _bankOpeningController.text = account.currentBalance.toString();
  }

  void _ensureDefaults(
    List<FinancialAccountModel> minors,
    List<FinancialAccountModel> bankAccounts,
  ) {
    if (minors.isNotEmpty) {
      final hasValidMinor =
          _selectedMinorId != null &&
          minors.any((account) => account.id == _selectedMinorId);
      if (!hasValidMinor) {
        _selectedMinorId = minors.first.id;
      }
    }

    if (bankAccounts.isNotEmpty) {
      final hasValidBank =
          _selectedBankId != null &&
          bankAccounts.any((account) => account.id == _selectedBankId);
      if (!hasValidBank) {
        _selectedBankId = bankAccounts.first.id;
        _fillBankOpeningBalance(bankAccounts.first);
      }
    }
  }

  /// Valida y retorna los datos; muestra snackbar si hay error.
  OpenShiftFormData? collectFormData() {
    final fin = FinancialAccountsController.to;
    final main = fin.mainCashAccount;
    if (main == null) return null;

    final minors = minorOperatingCashAccounts(fin.accounts).toList();
    final minorId = _selectedMinorId?.trim() ?? '';
    if (minorId.isEmpty || !minors.any((account) => account.id == minorId)) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Selecciona la caja menor operativa del turno.',
        ),
      );
      return null;
    }

    final amount = extractNumbersOnly(_minorFundController.text) ?? 0;
    if (amount <= 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Indica el fondo a transferir a la caja menor seleccionada.',
        ),
      );
      return null;
    }

    final operatingOpenings = {minorId: amount};

    if (main.currentBalance < amount) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Saldo insuficiente en caja mayor para el fondo indicado.',
        ),
      );
      return null;
    }

    final bankAccounts = fin.accountsOfType(AccountType.bank);
    String? bankId;
    int? bankOpening;
    if (bankAccounts.isNotEmpty) {
      bankId = _selectedBankId;
      if (bankId == null || bankId.isEmpty) {
        CustomSnackbar.showFailure(
          const ValidationFailure('Selecciona la cuenta bancaria del turno.'),
        );
        return null;
      }
      bankOpening = extractNumbersOnly(_bankOpeningController.text);
      if (bankOpening == null || bankOpening < 0) {
        CustomSnackbar.showFailure(
          const ValidationFailure(
            'Indica el saldo de apertura de la cuenta bancaria.',
          ),
        );
        return null;
      }
    }

    return OpenShiftFormData(
      operatingOpenings: operatingOpenings,
      bankOperatingAccountId: bankId,
      bankOpeningBalanceCop: bankOpening,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final fin = FinancialAccountsController.to;
      fin.accounts.length;
      final main = fin.mainCashAccount;
      final minors = minorOperatingCashAccounts(fin.accounts).toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      final bankAccounts = fin.accountsOfType(AccountType.bank).toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      _ensureDefaults(minors, bankAccounts);

      final safeMinorId = minors.any((a) => a.id == _selectedMinorId)
          ? _selectedMinorId
          : null;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppDesignColors.primaryExtraLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppDesignColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Elige la caja menor donde operarás en efectivo y transfiere '
                    'el fondo desde caja mayor. Durante el día solo usas esa '
                    'caja y el banco del turno. Al cerrar, el efectivo vuelve '
                    'a caja mayor.',
                    style: AppDesignTextStyles.regularInter13(
                      AppDesignColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (main != null) OpenShiftMainCashCard(main: main),
          const SizedBox(height: 20),
          if (widget.twoColumnAccounts && bankAccounts.isNotEmpty) ...[
            _minorAccountSection(
              minors: minors,
              safeMinorId: safeMinorId,
              fieldsInRow: true,
            ),
            SizedBox(height: 8),

            _bankAccountSection(bankAccounts: bankAccounts, fieldsInRow: true),
          ] else ...[
            _minorAccountSection(minors: minors, safeMinorId: safeMinorId),
            if (bankAccounts.isNotEmpty) ...[
              SizedBox(height: 8),
              _bankAccountSection(bankAccounts: bankAccounts),
            ],
          ],
        ],
      );
    });
  }

  static const double _sectionTitleHeight = 32;

  Widget _sectionTitle(String label) {
    return SizedBox(
      height: _sectionTitleHeight,
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Text(
          label,
          style: AppDesignTextStyles.semiboldInter12(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _labeledFieldColumn({
    required String label,
    required Widget field,
    double? fieldHeight,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppDesignTextStyles.semiboldInter12(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        if (fieldHeight != null)
          SizedBox(height: fieldHeight, child: field)
        else
          field,
      ],
    );
  }

  Widget _fieldsRow({required Widget dropdown, required Widget input}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: dropdown),
        const SizedBox(width: 16),
        Expanded(child: input),
      ],
    );
  }

  Widget _minorAccountSection({
    required List<FinancialAccountModel> minors,
    required String? safeMinorId,
    bool fieldsInRow = false,
  }) {
    final dropdown = CustomDropdownHideUnderline<String>(
      label: fieldsInRow ? null : 'Cuenta de efectivo',
      showDecorationLabel: !fieldsInRow,
      hintText: fieldsInRow ? 'Seleccionar cuenta' : null,
      initialValue: safeMinorId,
      items: minors
          .map(
            (account) =>
                DropdownMenuItem(value: account.id, child: Text(account.name)),
          )
          .toList(),
      onChanged: (value) => setState(() => _selectedMinorId = value),
    );
    final fundInput = PriceInputField(
      controller: _minorFundController,
      labelText: fieldsInRow ? null : 'Fondo a transferir (COP)',
      validator: (_) => null,
    );

    final minorFields = fieldsInRow
        ? _fieldsRow(
            dropdown: _labeledFieldColumn(
              label: 'Cuenta de efectivo',
              fieldHeight: 50,
              field: dropdown,
            ),
            input: _labeledFieldColumn(
              label: 'Fondo a transferir (COP)',
              fieldHeight: 50,
              field: fundInput,
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [dropdown, const SizedBox(height: 12), fundInput],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('CAJA MENOR DEL TURNO'),
        const SizedBox(height: 12),
        if (minors.isEmpty)
          Text(
            'No hay cajas menores de efectivo. Crea una cuenta de efectivo '
            'que no sea caja mayor en el panel de cuentas.',
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          )
        else
          minorFields,
      ],
    );
  }

  Widget _bankAccountSection({
    required List<FinancialAccountModel> bankAccounts,
    bool fieldsInRow = false,
  }) {
    final dropdown = CustomDropdownHideUnderline<String>(
      label: fieldsInRow ? null : 'Cuenta bancaria',
      showDecorationLabel: !fieldsInRow,
      hintText: fieldsInRow ? 'Seleccionar cuenta' : null,
      initialValue: bankAccounts.any((a) => a.id == _selectedBankId)
          ? _selectedBankId
          : null,
      items: bankAccounts
          .map(
            (account) =>
                DropdownMenuItem(value: account.id, child: Text(account.name)),
          )
          .toList(),
      onChanged: (value) => setState(() {
        _selectedBankId = value;
        _fillBankOpeningBalance(_selectedBank(bankAccounts));
      }),
    );
    final openingInput = PriceInputField(
      controller: _bankOpeningController,
      labelText: fieldsInRow ? null : 'Saldo de apertura (COP)',
      validator: (_) => null,
    );

    final bankFields = fieldsInRow
        ? _fieldsRow(
            dropdown: _labeledFieldColumn(
              label: 'Cuenta bancaria',
              fieldHeight: 50,
              field: dropdown,
            ),
            input: _labeledFieldColumn(
              label: 'Saldo de apertura (COP)',
              fieldHeight: 50,
              field: openingInput,
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [dropdown, const SizedBox(height: 12), openingInput],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [_sectionTitle('CUENTA BANCARIA DEL TURNO'), bankFields],
    );
  }
}
