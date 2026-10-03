import 'package:study_app/logic/expense_summary.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';

/// 카테고리 하나의 합계.
class CategoryTotal {
  const CategoryTotal({required this.category, required this.amount});

  final ExpenseCategory category;
  final int amount;
}

/// 한 달의 합계.
class MonthTotal {
  const MonthTotal({required this.month, required this.amount});

  final DateTime month;
  final int amount;
}

/// 카테고리별 합계. 금액 큰 순, 같으면 카테고리 순서대로. 지출 없는 카테고리는 빠진다.
List<CategoryTotal> totalsByCategory(Iterable<Expense> expenses) {
  final totals = <ExpenseCategory, int>{};
  for (final expense in expenses) {
    totals.update(
      expense.category,
      (sum) => sum + expense.amount,
      ifAbsent: () => expense.amount,
    );
  }

  return [
    for (final entry in totals.entries)
      CategoryTotal(category: entry.key, amount: entry.value),
  ]..sort((a, b) {
    final byAmount = b.amount.compareTo(a.amount);
    return byAmount != 0
        ? byAmount
        : a.category.index.compareTo(b.category.index);
  });
}

/// [lastMonth]까지 최근 [count]개월의 월별 합계. 오래된 달 → 최근 달 순서.
List<MonthTotal> monthlyTotals(
  Iterable<Expense> expenses,
  DateTime lastMonth, {
  int count = 6,
}) {
  final result = <MonthTotal>[];
  for (var i = count - 1; i >= 0; i--) {
    final month = DateTime(lastMonth.year, lastMonth.month - i);
    result.add(
      MonthTotal(
        month: month,
        amount: totalAmount(expensesInMonth(expenses, month)),
      ),
    );
  }
  return result;
}
