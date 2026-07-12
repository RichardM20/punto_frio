import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_snapshot.dart';

/// Props compartidas entre layouts mobile y web del arqueo.
class InventoryPeriodBodyProps {
  const InventoryPeriodBodyProps({
    required this.closedPeriods,
    required this.activeSnapshot,
    required this.lastClosedLabel,
    required this.loading,
    required this.submitting,
    required this.onRefresh,
    required this.onStartOpen,
    required this.onViewClosed,
    required this.onBackFromSummary,
  });

  final List<InventoryPeriodModel> closedPeriods;
  final InventoryPeriodSnapshot? activeSnapshot;
  final String? lastClosedLabel;
  final bool loading;
  final bool submitting;
  final Future<void> Function() onRefresh;
  final VoidCallback onStartOpen;
  final void Function(String periodId) onViewClosed;
  final VoidCallback onBackFromSummary;
}
