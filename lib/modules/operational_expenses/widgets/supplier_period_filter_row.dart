import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Filtros rápidos por periodo para el detalle de proveedor.
class SupplierPeriodFilterRow extends StatelessWidget {
  const SupplierPeriodFilterRow({
    super.key,
    required this.current,
    required this.onChanged,
  });

  final SupplierPeriodFilter current;
  final Future<void> Function(SupplierPeriodFilter) onChanged;

  @override
  Widget build(BuildContext context) {
    final items = <(String, SupplierPeriodFilter)>[
      ('Día', SupplierPeriodFilter.day),
      ('Semana', SupplierPeriodFilter.week),
      ('Mes', SupplierPeriodFilter.month),
    ];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final selected = item.$2 == current;
          return ChoiceChip(
            label: Text(item.$1),
            selected: selected,
            onSelected: (_) => onChanged(item.$2),
          );
        },
      ),
    );
  }
}
