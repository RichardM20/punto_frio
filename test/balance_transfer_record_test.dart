import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/financial/balance_transfer_record.dart';

void main() {
  group('BalanceTransferRecord.fromMap', () {
    test('parsea mapa válido y normaliza texto', () {
      final ts = Timestamp.fromDate(DateTime.utc(2026, 4, 13, 12));
      final r = BalanceTransferRecord.fromMap({
        'id': 'doc1',
        'user_id': 'user1',
        'from_account_id': 'from',
        'to_account_id': 'to',
        'amount_cop': 1000,
        'performed_by_name': ' Juan ',
        'created_at': ts,
        'note': '  memo  ',
        'from_account_name': ' Banco ',
        'to_account_name': ' Caja ',
      });
      expect(r.id, 'doc1');
      expect(r.userId, 'user1');
      expect(r.fromAccountId, 'from');
      expect(r.toAccountId, 'to');
      expect(r.amountCop, 1000);
      expect(r.performedByName, 'Juan');
      expect(r.note, 'memo');
      expect(r.fromAccountName, 'Banco');
      expect(r.toAccountName, 'Caja');
      expect(r.createdAt, isNotNull);
    });

    test('amount_cop ausente cae en 0', () {
      final r = BalanceTransferRecord.fromMap({
        'id': 'x',
        'user_id': 'u',
        'from_account_id': 'a',
        'to_account_id': 'b',
        'performed_by_name': 'N',
      });
      expect(r.amountCop, 0);
    });

    test('rechaza id nulo o vacío', () {
      expect(
        () => BalanceTransferRecord.fromMap({
          'id': '',
          'user_id': 'u',
          'from_account_id': 'a',
          'to_account_id': 'b',
          'performed_by_name': 'N',
        }),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rechaza user_id vacío', () {
      expect(
        () => BalanceTransferRecord.fromMap({
          'id': 'i',
          'user_id': '',
          'from_account_id': 'a',
          'to_account_id': 'b',
          'performed_by_name': 'N',
        }),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rechaza from/to vacíos', () {
      expect(
        () => BalanceTransferRecord.fromMap({
          'id': 'i',
          'user_id': 'u',
          'from_account_id': '',
          'to_account_id': 'b',
          'performed_by_name': 'N',
        }),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rechaza performed_by_name vacío o solo espacios', () {
      expect(
        () => BalanceTransferRecord.fromMap({
          'id': 'i',
          'user_id': 'u',
          'from_account_id': 'a',
          'to_account_id': 'b',
          'performed_by_name': '   ',
        }),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
