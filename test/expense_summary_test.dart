import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/logic/expense_summary.dart';
import 'package:study_app/models/expense.dart';

Expense _expense(String id, int amount, DateTime date) => Expense(
  id: id,
  title: id,
  amount: amount,
  date: date,
  createdAt: date,
);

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

  test('expensesInMonth: 같은 연·월만 고른다', () {
    final result = expensesInMonth([
      oct3a,
      sep30,
      oct1,
      lastYearOct,
    ], DateTime(2026, 10));

    expect(result, [oct3a, oct1]);
  });

  test('groupByDay: 같은 날짜끼리 묶고 순서를 유지한다', () {
    final groups = groupByDay([oct3a, oct3b, oct1]);

    expect(groups, hasLength(2));
    expect(groups[0].date, DateTime(2026, 10, 3));
    expect(groups[0].expenses, [oct3a, oct3b]);
    expect(groups[0].total, 13500);
    expect(groups[1].date, DateTime(2026, 10, 1));
    expect(groups[1].expenses, [oct1]);
  });

  test('groupByDay: 같은 날이면 시각이 달라도 한 묶음이다', () {
    final morning = _expense('m', 1000, DateTime(2026, 10, 3, 8));
    final night = _expense('n', 2000, DateTime(2026, 10, 3, 23));

    expect(groupByDay([morning, night]), hasLength(1));
  });
}
