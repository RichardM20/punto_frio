import 'package:flutter/material.dart';

/// [DropdownButtonHideUnderline] con altura fija compacta para campos con borde.
class CustomDropdownHideUnderline<T> extends StatelessWidget {
  const CustomDropdownHideUnderline({
    super.key,
    this.height = 40,
    required this.label,
    this.items,
    this.onChanged,
    this.initialValue,
  });

  /// Altura del área colapsada (≤ 50 px por defecto).
  final double height;
  final String label;
  final List<DropdownMenuItem<T>>? items;
  final void Function(T?)? onChanged;
  final T? initialValue;
  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        contentPadding: EdgeInsets.all(8),
        labelText: label,
        border: OutlineInputBorder(),
      ),
      child: Container(
        alignment: Alignment.center,

        height: height,
        child: DropdownButton<T>(
          underline: Container(),
          isDense: true,
          isExpanded: true,
          style: const TextStyle(fontSize: 13, color: Colors.black),
          value: initialValue,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
