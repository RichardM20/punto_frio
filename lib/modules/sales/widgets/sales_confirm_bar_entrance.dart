import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_cart_item_entrance.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_confirm_bar.dart';

/// Pie fijo con entrada retrasada respecto a las líneas del carrito.
class SalesConfirmBarEntrance extends StatefulWidget {
  const SalesConfirmBarEntrance({super.key});

  static const _delay = Duration(milliseconds: 120);

  @override
  State<SalesConfirmBarEntrance> createState() =>
      _SalesConfirmBarEntranceState();
}

class _SalesConfirmBarEntranceState extends State<SalesConfirmBarEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: SalesCartItemEntrance.animationDuration,
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _offset = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    Future<void>.delayed(SalesConfirmBarEntrance._delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _offset,
        child: const SalesConfirmBar(),
      ),
    );
  }
}
