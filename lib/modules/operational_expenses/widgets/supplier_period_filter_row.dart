import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Filtros por periodo (Día / Semana / Mes), mismo estilo que los chips de
/// [DebtorDebtsPage] (pill, borde gris, selección índigo + sombra).
class SupplierPeriodFilterRow extends StatelessWidget {
  const SupplierPeriodFilterRow({
    super.key,
    required this.current,
    required this.onChanged,
  });

  final SupplierPeriodFilter current;
  final Future<void> Function(SupplierPeriodFilter) onChanged;

  static const _items = <(String, SupplierPeriodFilter)>[
    ('Día', SupplierPeriodFilter.day),
    ('Semana', SupplierPeriodFilter.week),
    ('Mes', SupplierPeriodFilter.month),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 55,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = _items[index];
          final isSelected = item.$2 == current;
          return GestureDetector(
            onTap: () => onChanged(item.$2),
            child: AnimatedContainer(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              alignment: Alignment.center,
              duration: const Duration(milliseconds: 450),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
                color: isSelected ? Colors.indigo : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(100),
                boxShadow: isSelected
                    ? const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                item.$1,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
