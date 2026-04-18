import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/create_debt_controller.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/create_debt_debtor_block.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/create_debt_dialogs.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/create_debt_lines_block.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/create_debt_summary_bar.dart';

/// Formulario de nuevo fiado: deudor + líneas con precio pactado y total visible.
class CreateDebtPage extends GetView<CreateDebtController> {
  const CreateDebtPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo fiado')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const CreateDebtDebtorBlock(),
                  const SizedBox(height: 22),
                  const CreateDebtLinesBlock(),
                  const SizedBox(height: 8),
                  OutlinedPrimaryButton(
                    label: 'Agregar producto',
                    icon: Icons.add_circle_outline,
                    onPressed: () =>
                        showCreateDebtAddLineDialog(context, controller),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CreateDebtSummaryBar(),
    );
  }
}
