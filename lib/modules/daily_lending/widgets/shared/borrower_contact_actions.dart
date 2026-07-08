import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Acciones WhatsApp y Google Maps del deudor.
class BorrowerContactActions extends StatelessWidget {
  const BorrowerContactActions({
    super.key,
    required this.borrower,
    this.mapsLabel = 'Maps',
    this.expandOnRow = false,
  });

  static const double buttonWidth = 160;
  static const double buttonHeight = 40;
  static const double webMapsButtonHeight = 32;

  final LoanBorrowerModel borrower;
  final String mapsLabel;
  final bool expandOnRow;

  @override
  Widget build(BuildContext context) {
    final usesWideLayout = PlatformLayout.usesWideLayoutForContext(context);
    if (borrower.phone.isEmpty &&
        !borrower.hasGeoLocation &&
        borrower.address.isEmpty) {
      return const SizedBox.shrink();
    }

    final children = <Widget>[
      if (borrower.phone.isNotEmpty)
        _actionButton(
          label: 'WhatsApp',
          icon: Icons.chat_outlined,
          onPressed: () => openWhatsAppChat(borrower.phone),
          usesWideLayout: usesWideLayout,
        ),
      if (borrower.hasGeoLocation || borrower.address.isNotEmpty)
        _actionButton(
          label: mapsLabel,
          icon: Icons.map_outlined,
          onPressed: () => openGoogleMaps(
            latitude: borrower.latitude,
            longitude: borrower.longitude,
            address: borrower.address,
          ),
          usesWideLayout: usesWideLayout,
        ),
    ];

    if (expandOnRow && children.isNotEmpty) {
      if (usesWideLayout) {
        return Row(spacing: 8, children: children);
      }
      return Row(
        spacing: 8,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            Expanded(child: children[i]),
          ],
        ],
      );
    }

    return Wrap(spacing: 8, runSpacing: 8, children: children);
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    required bool usesWideLayout,
    bool compactOnWeb = false,
  }) {
    final useCompactWeb = compactOnWeb && usesWideLayout;
    return OutlinedPrimaryButton(
      width: buttonWidth,
      height: useCompactWeb ? webMapsButtonHeight : buttonHeight,
      label: label,
      icon: icon,
      onPressed: onPressed,
    );
  }
}
