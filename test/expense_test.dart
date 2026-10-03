import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/models/expense.dart';

void main() {
  test('Expense는 생성할 때 넣은 값을 그대로 가진다', () {
    final expense = Expense(
      id: 'a1',
      title: '점심',
      amount: 9000,
      date: DateTime(2026, 10, 3),
      createdAt: DateTime(2026, 10, 3, 12, 30),
      memo: '회사 근처',
    );

    expect(expense.id, 'a1');
    expect(expense.title, '점심');
    expect(expense.amount, 9000);
    expect(expense.date, DateTime(2026, 10, 3));
    expect(expense.createdAt, DateTime(2026, 10, 3, 12, 30));
    expect(expense.memo, '회사 근처');
  });

  test('memo는 생략할 수 있고, 생략하면 null이다', () {
    final expense = Expense(
      id: 'a2',
      title: '커피',
      amount: 4500,
      date: DateTime(2026, 10, 3),
      createdAt: DateTime(2026, 10, 3, 13),
    );

    expect(expense.memo, isNull);
  });
}
