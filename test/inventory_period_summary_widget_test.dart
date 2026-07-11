import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_snapshot.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_status.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/mobile/inventory_period_mobile_scroll_content.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';

void main() {
  testWidgets('historial cerrado no lanza overflow en KPIs mobile', (tester) async {
    final snapshot = InventoryPeriodSnapshot(
      period: InventoryPeriodModel(
        id: 'p1',
        userId: 'u1',
        status: InventoryPeriodStatus.closed,
        openedByName: 'Dueño',
        openedAt: DateTime(2026, 7, 1),
        closedAt: DateTime(2026, 7, 5),
        closedByName: 'Dueño',
        periodDiscountCop: 10_000,
        totalInferredRevenueCop: 500_000,
        totalInferredCmvCop: 300_000,
        grossMarginCop: 200_000,
        netMarginCop: 190_000,
        totalInferredSoldUnits: 120,
        purchaseCount: 3,
        purchasesTotalCostCop: 250_000,
        daysInPeriod: 5,
        anomalyProductCount: 1,
      ),
      lines: const [],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: InventoryPeriodMobileScrollContent(
              props: InventoryPeriodBodyProps(
                openPeriod: null,
                closedPeriods: const [],
                activeSnapshot: snapshot,
                lastClosedLabel: null,
                purchaseCountPreview: 0,
                purchasesCostPreviewCop: 0,
                loading: false,
                submitting: false,
                onRefresh: () async {},
                onStartOpen: () {},
                onStartClose: () {},
                onViewClosed: (_) {},
                onBackFromSummary: () {},
                products: const [],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Resumen del arqueo'), findsOneWidget);
    expect(find.text('Unidades faltantes'), findsOneWidget);
    expect(find.text('Diferencias por producto'), findsOneWidget);
  });
}
