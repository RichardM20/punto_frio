import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Línea de movimiento del turno con cuenta y monto.
class CashShiftMovementDisplayLine {
  const CashShiftMovementDisplayLine({
    required this.accountName,
    required this.label,
    required this.signedAmountCop,
  });

  final String accountName;
  final String label;
  final int signedAmountCop;
}

/// Agrupa líneas del ledger para mostrar en panel o sheet de movimientos.
abstract final class CashShiftMovementDisplayUtils {
  static List<CashShiftMovementDisplayLine> fromLedger(
    CashShiftLedgerSummary ledger,
  ) {
    final lines = <CashShiftMovementDisplayLine>[];
    for (final account in ledger.accountLedgers) {
      for (final line in account.lines) {
        if (line.signedAmountCop == 0) continue;
        lines.add(
          CashShiftMovementDisplayLine(
            accountName: account.accountName,
            label: line.label,
            signedAmountCop: line.signedAmountCop,
          ),
        );
      }
    }
    return lines;
  }
}

/// Estado vacío cuando no hay movimientos en el turno.
class CashShiftShiftMovementsEmpty extends StatelessWidget {
  const CashShiftShiftMovementsEmpty({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final iconSize = compact ? 22.0 : 28.0;
    final circleSize = compact ? 44.0 : 56.0;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 12 : 20),
      child: Column(
        children: [
          Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              color: AppDesignColors.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: iconSize,
              color: AppDesignColors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: compact ? 8 : 12),
          Text(
            'Sin movimientos en este turno',
            style: AppDesignTextStyles.semiboldInter14(
              AppDesignColors.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Las ventas y gastos del turno aparecerán aquí.',
            style: AppDesignTextStyles.regularInter13(
              AppDesignColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Lista compacta de movimientos del turno (panel web).
class CashShiftShiftMovementsPanel extends StatelessWidget {
  const CashShiftShiftMovementsPanel({
    super.key,
    required this.ledger,
    this.maxItems = 6,
  });

  final CashShiftLedgerSummary? ledger;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    final lines = ledger == null
        ? const <CashShiftMovementDisplayLine>[]
        : CashShiftMovementDisplayUtils.fromLedger(ledger!);
    final visible = lines.take(maxItems).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Movimientos del turno',
            style: AppDesignTextStyles.semiboldInter16(
              AppDesignColors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          if (visible.isEmpty)
            const CashShiftShiftMovementsEmpty(compact: true)
          else
            ...visible.map(_MovementTile.new),
        ],
      ),
    );
  }
}

class _MovementTile extends StatelessWidget {
  const _MovementTile(this.line);

  final CashShiftMovementDisplayLine line;

  @override
  Widget build(BuildContext context) {
    final positive = line.signedAmountCop >= 0;
    final amountColor = positive
        ? AppDesignColors.success
        : AppDesignColors.error;
    final amount = line.signedAmountCop >= 0
        ? '+${line.signedAmountCop.toCOP}'
        : line.signedAmountCop.toCOP;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.label,
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurface,
                  ),
                ),
                Text(
                  line.accountName,
                  style: AppDesignTextStyles.regularInter12(
                    AppDesignColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: AppDesignTextStyles.boldInter14(amountColor),
          ),
        ],
      ),
    );
  }
}

/// Cuerpo scrolleable de movimientos del turno (sheet/modal).
class CashShiftShiftMovementsBody extends StatelessWidget {
  const CashShiftShiftMovementsBody({
    super.key,
    required this.ledger,
  });

  final CashShiftLedgerSummary? ledger;

  @override
  Widget build(BuildContext context) {
    final lines = ledger == null
        ? const <CashShiftMovementDisplayLine>[]
        : CashShiftMovementDisplayUtils.fromLedger(ledger!);

    if (lines.isEmpty) {
      return const CashShiftShiftMovementsEmpty();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: lines.map(_MovementTile.new).toList(),
    );
  }
}
