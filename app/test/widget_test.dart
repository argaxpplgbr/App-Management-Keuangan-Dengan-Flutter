import 'package:flutter_test/flutter_test.dart';
import 'package:keluarga_kita/store.dart';

void main() {
  test('total bulan ini menghitung uang masuk dan keluar', () {
    final now = DateTime.now().toIso8601String();
    final s = Store()
      ..txns = [
        Txn({'id': 1, 'memberId': 1, 'isIncome': true, 'category': 'Gaji', 'amount': 1000, 'note': null, 'date': now}),
        Txn({'id': 2, 'memberId': 1, 'isIncome': false, 'category': 'Makan', 'amount': 300, 'note': '', 'date': now}),
        Txn({'id': 3, 'memberId': 1, 'isIncome': false, 'category': 'Makan', 'amount': 5, 'note': '', 'date': '2001-01-01T00:00:00'}),
      ];
    expect(s.income, 1000);
    expect(s.expense, 300);
    expect(s.spent(1), 300);
  });
}
