import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_surface_card.dart';

/// Estado de carga del detalle de préstamo (skeleton acorde al layout final).
class LoanDetailLoadingView extends StatelessWidget {
  const LoanDetailLoadingView({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        DailyLendingSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: _block(height: 20)),
                  const SizedBox(width: 12),
                  _block(width: 72, height: 24, radius: 12),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _metricBlock()),
                  const SizedBox(width: 12),
                  Expanded(child: _metricBlock()),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: AppDesignColors.divider),
              const SizedBox(height: 12),
              _block(width: 100, height: 12),
              const SizedBox(height: 8),
              _block(height: 32),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _block(width: 140, height: 48, radius: 10),
        const SizedBox(height: 20),
        _block(width: 120, height: 14),
        const SizedBox(height: 10),
        DailyLendingSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: List.generate(
              compact ? 3 : 2,
              (i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    _block(width: 24, height: 24, radius: 12),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _block(height: 14),
                          const SizedBox(height: 6),
                          _block(width: 80, height: 12),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _block(width: 64, height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _metricBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _block(width: 56, height: 10),
        const SizedBox(height: 6),
        _block(height: 16),
      ],
    );
  }

  Widget _block({
    double? width,
    required double height,
    double radius = 6,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
