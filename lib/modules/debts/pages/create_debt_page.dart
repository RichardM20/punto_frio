import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/debts/debts.dart';

/// Formulario de nuevo fiado: deudor + líneas con precio pactado y total visible.
class CreateDebtPage extends GetView<CreateDebtController> {
  const CreateDebtPage({super.key});

  static const _canvasBackground = AppDesignColors.background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset =
        MediaQuery.of(context).padding.bottom + 100; // espacio sobre barra fija

    return Scaffold(
      backgroundColor: _canvasBackground,
      appBar: AppBar(
        backgroundColor: AppDesignColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.05),
        scrolledUnderElevation: 2,
        iconTheme: IconThemeData(color: AppDesignColors.primary),
        title: Text(
          'Nuevo fiado',
          style: theme.textTheme.titleMedium?.copyWith(
            color: AppDesignColors.primary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: ResponsivePageWidth(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) {
                  final wide =
                      c.maxWidth >= LayoutService.wideLayoutBreakpoint;
                  const formColumn = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CreateDebtDebtorBlock(),
                      SizedBox(height: 24),
                      CreateDebtLinesBlock(),
                      SizedBox(height: 24),
                      CreateDebtLimitReminderCard(),
                    ],
                  );
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(0, 12, 0, 24 + bottomInset),
                    child: wide
                        ? Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: LayoutService.formColumnMaxWidth,
                              ),
                              child: formColumn,
                            ),
                          )
                        : formColumn,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CreateDebtSummaryBar(),
    );
  }
}
