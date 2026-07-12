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
              closedPeriods: const [],
              activeSnapshot: null,
              lastClosedLabel: null,
              loading: false,
              submitting: false,
              onRefresh: () async {},
              onStartOpen: () => startTapped = true,
              onViewClosed: (_) {},
              onBackFromSummary: () {},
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
