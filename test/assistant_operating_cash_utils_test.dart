import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/assistant_operating_cash_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/cash_shift_account_routing.dart';
import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/financial/financial_account_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

void main() {
  const routing = CashShiftRoutingContext(
    operatingCashAccountIds: {'minor1'},
    bankOperatingAccountId: 'bank1',
    mainAccountId: 'main',
  );

  final minor = FinancialAccountModel(
    id: 'minor1',
    name: 'Caja POS',
    accountType: AccountType.cash,
    currentBalance: 10000,
    isActive: true,
    isCajaMayor: false,
  );

  group('assistantInboundCashCollectionBlockReason', () {
    test('dueño no bloquea', () {
      expect(
        assistantInboundCashCollectionBlockReason(
          role: AppRole.owner,
          defaultOperatingCashAccountId: null,
          routing: routing,
        ),
        isNull,
      );
    });

    test('ayudante sin asignación bloquea', () {
      expect(
        assistantInboundCashCollectionBlockReason(
          role: AppRole.assistant,
          defaultOperatingCashAccountId: null,
          routing: routing,
        ),
        isNotNull,
      );
    });

    test('ayudante con caja no abierta en turno bloquea', () {
      expect(
        assistantInboundCashCollectionBlockReason(
          role: AppRole.assistant,
          defaultOperatingCashAccountId: 'other_minor',
          routing: routing,
        ),
        isNotNull,
      );
    });

    test('ayudante con caja del turno no bloquea', () {
      expect(
        assistantInboundCashCollectionBlockReason(
          role: AppRole.assistant,
          defaultOperatingCashAccountId: 'minor1',
          routing: routing,
        ),
        isNull,
      );
    });
  });

  group('validateAssistantInboundCashCollection', () {
    test('lanza si ayudante cobra efectivo sin asignación', () {
      expect(
        () => validateAssistantInboundCashCollection(
          splits: [
            PaymentSplit.fromAccount(account: minor, amountCop: 5000),
          ],
          role: AppRole.assistant,
          defaultOperatingCashAccountId: null,
          routing: routing,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('resolvePreferredInboundCashAccount', () {
    test('preselecciona caja del ayudante si está en lista', () {
      final picked = resolvePreferredInboundCashAccount(
        eligible: [minor],
        role: AppRole.assistant,
        defaultOperatingCashAccountId: 'minor1',
        routing: routing,
      );
      expect(picked?.id, 'minor1');
    });
  });
}
