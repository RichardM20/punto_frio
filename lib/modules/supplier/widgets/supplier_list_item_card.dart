import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Fila de proveedor en el listado principal.
class SupplierListItemCard extends StatelessWidget {
  const SupplierListItemCard({
    super.key,
    required this.supplier,
    required this.onTap,
  });

  final SupplierModel supplier;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final contact = supplier.phone.trim().isNotEmpty
        ? supplier.phone.trim()
        : supplier.email.trim();
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: AppDesignColors.surface,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppDesignColors.borderSubtle),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppDesignColors.surfaceContainerLow,
                    child: Text(_initials(supplier.name)),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 160),
                        child: Text(
                          supplier.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppDesignTextStyles.regularInter16(),
                        ),
                      ),
                      if (contact.isNotEmpty)
                        Text(
                          contact,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppDesignTextStyles.regularInter13(
                            AppDesignColors.onSurfaceMuted,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatShortDateWithDayNameEs(supplier.createdAt),
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'PR';
    final words = trimmed.split(RegExp(r'\s+'));
    if (words.length == 1) {
      final base = words.first;
      return base.substring(0, base.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${words.first[0]}${words[1][0]}'.toUpperCase();
  }
}
