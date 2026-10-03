import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';

void main() {
  test('fromName: 저장된 이름으로 카테고리를 찾는다', () {
    expect(ExpenseCategory.fromName('food'), ExpenseCategory.food);
    expect(ExpenseCategory.fromName('transport'), ExpenseCategory.transport);
  });

  test('fromName: 없어진 쇼핑(shopping)은 잡화로 읽는다', () {
    expect(ExpenseCategory.fromName('shopping'), ExpenseCategory.goods);
  });

  test('fromName: 새 카테고리도 이름으로 찾는다', () {
    expect(ExpenseCategory.fromName('savings'), ExpenseCategory.savings);
    expect(ExpenseCategory.fromName('occasion'), ExpenseCategory.occasion);
  });

  test('fromName: 없거나 모르는 값이면 기타', () {
    expect(ExpenseCategory.fromName(null), ExpenseCategory.etc);
    expect(ExpenseCategory.fromName('없는카테고리'), ExpenseCategory.etc);
  });

  test('카테고리를 지정하지 않은 지출은 기타', () {
    final expense = Expense(
      id: 'a1',
      title: '점심',
      amount: 9000,
      date: DateTime(2026, 10, 3),
      createdAt: DateTime(2026, 10, 3, 12),
    );

    expect(expense.category, ExpenseCategory.etc);
  });

  test('카테고리는 이름으로 저장되고 그대로 복원된다', () {
    final original = Expense(
      id: 'a1',
      title: '버스',
      amount: 1500,
      date: DateTime(2026, 10, 3),
      createdAt: DateTime(2026, 10, 3, 8),
      category: ExpenseCategory.transport,
    );

    final map = original.toMap();
    expect(map['category'], 'transport');
    expect(Expense.fromMap(map).category, ExpenseCategory.transport);
  });

  test('6단계 이전 데이터(category 없음)도 읽을 수 있고 기타가 된다', () {
    final oldData = {
      'id': 'old1',
      'title': '점심',
      'amount': 9000,
      'date': '2026-10-03T00:00:00.000',
      'createdAt': '2026-10-03T12:00:00.000',
      'memo': null,
    };

    expect(Expense.fromMap(oldData).category, ExpenseCategory.etc);
  });
}
