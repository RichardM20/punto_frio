import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Acciones WhatsApp y Google Maps del deudor.
class BorrowerContactActions extends StatelessWidget {
  const BorrowerContactActions({super.key, required this.borrower});

  final LoanBorrowerModel borrower;

  @override
  Widget build(BuildContext context) {
    if (borrower.phone.isEmpty &&
        !borrower.hasGeoLocation &&
        borrower.address.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (borrower.phone.isNotEmpty)
          OutlinedPrimaryButton(
            label: 'WhatsApp',
            icon: Icons.chat_outlined,
            onPressed: () => openWhatsAppChat(borrower.phone),
          ),
        if (borrower.hasGeoLocation || borrower.address.isNotEmpty)
          OutlinedPrimaryButton(
            label: 'Maps',
            icon: Icons.map_outlined,
            onPressed: () => openGoogleMaps(
              latitude: borrower.latitude,
              longitude: borrower.longitude,
              address: borrower.address,
            ),
          ),
      ],
    );
  }
}
