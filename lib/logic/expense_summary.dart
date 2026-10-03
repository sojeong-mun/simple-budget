import 'package:study_app/models/expense.dart';

/// 하루치 지출 묶음.
class DailyGroup {
  const DailyGroup({required this.date, required this.expenses});

  final DateTime date;
  final List<Expense> expenses;

  int get total => totalAmount(expenses);
}

/// 금액 합계.
int totalAmount(Iterable<Expense> expenses) =>
    expenses.fold(0, (sum, expense) => sum + expense.amount);

/// [month]와 같은 연·월의 지출만 고른다.
List<Expense> expensesInMonth(Iterable<Expense> expenses, DateTime month) {
  return expenses
      .where((e) => e.date.year == month.year && e.date.month == month.month)
      .toList();
}

/// 같은 날짜끼리 묶는다. 입력 순서(정렬)를 그대로 유지한다.
List<DailyGroup> groupByDay(Iterable<Expense> expenses) {
  final groups = <DateTime, List<Expense>>{};
  for (final expense in expenses) {
    final day = DateTime(
      expense.date.year,
      expense.date.month,
      expense.date.day,
    );
    groups.putIfAbsent(day, () => []).add(expense);
  }
  return [
    for (final entry in groups.entries)
      DailyGroup(date: entry.key, expenses: entry.value),
  ];
}
