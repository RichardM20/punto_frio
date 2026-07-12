import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_idle_content.dart';

void main() {
  testWidgets('InventoryPeriodIdleContent muestra CTA hacer arqueo', (
    tester,
  ) async {
    var startTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InventoryPeriodIdleContent(
            props: InventoryPeriodBodyProps(
              openPeriod: null,
              closedPeriods: const [],
              activeSnapshot: null,
              lastClosedLabel: null,
              purchaseCountPreview: 0,
              purchasesCostPreviewCop: 0,
              loading: false,
              submitting: false,
              onRefresh: () async {},
              onStartOpen: () => startTapped = true,
              onStartClose: () {},
              onViewClosed: (_) {},
              onBackFromSummary: () {},
              products: const [],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Hacer arqueo'), findsOneWidget);
    await tester.tap(find.text('Hacer arqueo'));
    await tester.pump();
    expect(startTapped, isTrue);
  });
}
