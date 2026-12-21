import 'package:flutter_test/flutter_test.dart';
import 'package:spend_wise/models/transaction.dart';

void main() {
  for (final type in ['Income', 'Expense']) {
    test('$type keeps its amount and category across a database round trip', () {
      final row = <String, dynamic>{
        'id': 7,
        'title': 'Order 42',
        'amount': 125.75,
        'date': '2026-03-01',
        'category': 'Supplies',
        'type': type,
      };
      expect(AppTransaction.fromMap(row).toMap(), equals(row));
    });
  }
}
