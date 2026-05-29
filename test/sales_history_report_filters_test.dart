import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/sales/sales_history_report_filters.dart';
import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sales_models.dart';

PaymentSplit _split(AccountType type, {int amount = 1000}) {
  return PaymentSplit(
    financialAccountId: '${type.value}-1',
    financialAccountName: type.displayName,
    amountCop: amount,
    paymentMethod: type.value,
    paymentMethodLabel: type.displayName,
  );
}

void main() {
  group('classifySalePaymentProfile', () {
    test('cash only', () {
      expect(
        classifySalePaymentProfile([_split(AccountType.cash)]),
        SalePaymentProfile.cashOnly,
      );
    });

    test('bank only', () {
      expect(
        classifySalePaymentProfile([_split(AccountType.bank)]),
        SalePaymentProfile.bankOnly,
      );
    });

    test('mixed', () {
      expect(
        classifySalePaymentProfile([
          _split(AccountType.cash),
          _split(AccountType.bank),
        ]),
        SalePaymentProfile.mixed,
      );
    });

    test('unknown when empty', () {
      expect(classifySalePaymentProfile([]), SalePaymentProfile.unknown);
    });
  });

  group('saleMatchesAccountTypeFilter', () {
    test('all matches everything', () {
      expect(
        saleMatchesAccountTypeFilter(
          SalePaymentProfile.mixed,
          kSalesHistoryAccountTypeAll,
        ),
        isTrue,
      );
    });

    test('mixed filter only mixed sales', () {
      expect(
        saleMatchesAccountTypeFilter(
          SalePaymentProfile.mixed,
          kSalesHistoryAccountTypeMixed,
        ),
        isTrue,
      );
      expect(
        saleMatchesAccountTypeFilter(
          SalePaymentProfile.cashOnly,
          kSalesHistoryAccountTypeMixed,
        ),
        isFalse,
      );
    });
  });

  group('SaleModel.fromFirestore user_name', () {
    test('parses user_name', () {
      final sale = SaleModel.fromFirestore({
        'id': 's1',
        'date': DateTime(2026, 5, 1),
        'description': 'Cerveza x1',
        'items_count': 1,
        'total_final': 5000,
        'user_name': 'María Ayudante',
        'payment_splits': [
          {
            'financial_account_id': 'c1',
            'financial_account_name': 'Caja',
            'amount_cop': 5000,
            'payment_method': 'cash',
            'payment_method_label': 'Efectivo',
          },
        ],
      });
      expect(sale.userName, 'María Ayudante');
      expect(sale.parentPaymentSplits.length, 1);
    });
  });
}
