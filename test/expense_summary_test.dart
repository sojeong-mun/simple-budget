import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/logic/expense_summary.dart';
import 'package:study_app/models/expense.dart';

Expense _expense(String id, int amount, DateTime date) =>
    Expense(id: id, title: id, amount: amount, date: date, createdAt: date);

void main() {
  final oct3a = _expense('oct3a', 9000, DateTime(2026, 10, 3));
  final oct3b = _expense('oct3b', 4500, DateTime(2026, 10, 3));
  final oct1 = _expense('oct1', 15000, DateTime(2026, 10, 1));
  final sep30 = _expense('sep30', 3000, DateTime(2026, 9, 30));
  final lastYearOct = _expense('2025oct', 7000, DateTime(2025, 10, 5));

  test('totalAmount: 금액을 모두 더한다', () {
    expect(totalAmount([oct3a, oct3b, oct1]), 28500);
    expect(totalAmount([]), 0);
  });

  test('variableExpenses: 정기 지출로 기록된 고정 지출은 뺀다', () {
    final rent = Expense(
      id: 'rent_0',
      title: '월세',
      amount: 500000,
      date: DateTime(2026, 10, 1),
      createdAt: DateTime(2026, 10, 1),
      recurringId: 'rent',
    );
    expect(variableExpenses([oct3a, rent, oct1]), [oct3a, oct1]);
  });

  test('expensesInMonth: 같은 연·월만 고른다', () {
    final result = expensesInMonth([
      oct3a,
      sep30,
      oct1,
      lastYearOct,
    ], DateTime(2026, 10));

    expect(result, [oct3a, oct1]);
  });

  test('dailyTotals: 일(day)별 합계를 만들고, 지출 없는 날은 빠진다', () {
    expect(dailyTotals([oct3a, oct3b, oct1]), {3: 13500, 1: 15000});
    expect(dailyTotals([]), isEmpty);
  });

  test('expensesOnDay: 같은 날이면 시각이 달라도 고른다', () {
    final morning = _expense('m', 1000, DateTime(2026, 10, 3, 8));
    final night = _expense('n', 2000, DateTime(2026, 10, 3, 23));

    expect(expensesOnDay([morning, oct1, night], DateTime(2026, 10, 3)), [
      morning,
      night,
    ]);
    expect(expensesOnDay([oct3a, sep30], DateTime(2026, 9, 3)), isEmpty);
  });
}
