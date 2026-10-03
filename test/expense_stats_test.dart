import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/logic/expense_stats.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';

Expense _expense(
  String id,
  int amount,
  DateTime date, [
  ExpenseCategory category = ExpenseCategory.etc,
]) => Expense(
  id: id,
  title: id,
  amount: amount,
  date: date,
  createdAt: date,
  category: category,
);

void main() {
  group('totalsByCategory', () {
    test('카테고리별로 합치고 금액 큰 순으로 정렬한다', () {
      final totals = totalsByCategory([
        _expense('a', 9000, DateTime(2026, 10, 3), ExpenseCategory.food),
        _expense('b', 1500, DateTime(2026, 10, 3), ExpenseCategory.transport),
        _expense('c', 6000, DateTime(2026, 10, 2), ExpenseCategory.food),
        _expense('d', 20000, DateTime(2026, 10, 1), ExpenseCategory.shopping),
      ]);

      expect(totals.map((t) => t.category), [
        ExpenseCategory.shopping,
        ExpenseCategory.food,
        ExpenseCategory.transport,
      ]);
      expect(totals.map((t) => t.amount), [20000, 15000, 1500]);
    });

    test('금액이 같으면 카테고리 순서(enum 순서)대로', () {
      final totals = totalsByCategory([
        _expense('a', 5000, DateTime(2026, 10, 3), ExpenseCategory.etc),
        _expense('b', 5000, DateTime(2026, 10, 3), ExpenseCategory.food),
      ]);

      expect(totals.first.category, ExpenseCategory.food);
    });

    test('지출이 없으면 빈 목록', () {
      expect(totalsByCategory([]), isEmpty);
    });
  });

  group('monthlyTotals', () {
    test('기준 달까지 최근 6개월을 오래된 순으로, 지출 없는 달은 0', () {
      final totals = monthlyTotals([
        _expense('oct', 9000, DateTime(2026, 10, 3)),
        _expense('oct2', 1000, DateTime(2026, 10, 1)),
        _expense('aug', 5000, DateTime(2026, 8, 15)),
        _expense('old', 7000, DateTime(2026, 4, 1)), // 범위 밖
      ], DateTime(2026, 10));

      expect(totals.map((t) => t.month.month), [5, 6, 7, 8, 9, 10]);
      expect(totals.map((t) => t.amount), [0, 0, 0, 5000, 0, 10000]);
    });

    test('연도를 넘어가도 계산된다', () {
      final totals = monthlyTotals(
        [_expense('dec', 3000, DateTime(2025, 12, 31))],
        DateTime(2026, 2),
        count: 3,
      );

      expect(totals.map((t) => t.month), [
        DateTime(2025, 12),
        DateTime(2026, 1),
        DateTime(2026, 2),
      ]);
      expect(totals.first.amount, 3000);
    });
  });
}
