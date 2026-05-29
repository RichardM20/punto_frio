import 'package:flutter/material.dart';

/// Animación de aparición (fade + slide) al montar una línea del carrito.
class SalesCartItemEntrance extends StatefulWidget {
  const SalesCartItemEntrance({
    super.key,
    required this.child,
    this.staggerIndex = 0,
  });

  final Widget child;

  /// Índice en la lista para retraso escalonado al aparecer.
  final int staggerIndex;

  static const animationDuration = Duration(milliseconds: 340);
  static const _staggerStep = Duration(milliseconds: 55);
  static const _maxStaggerIndex = 6;

  @override
  State<SalesCartItemEntrance> createState() => _SalesCartItemEntranceState();
}

class _SalesCartItemEntranceState extends State<SalesCartItemEntrance>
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
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    final cappedIndex = widget.staggerIndex.clamp(
      0,
      SalesCartItemEntrance._maxStaggerIndex,
    );
    final delay = SalesCartItemEntrance._staggerStep * cappedIndex;
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(delay, () {
        if (mounted) _controller.forward();
      });
    }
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
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}
