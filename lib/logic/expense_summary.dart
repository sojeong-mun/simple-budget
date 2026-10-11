import 'package:study_app/models/expense.dart';

/// 날짜에서 연·월만 남긴다. (2026-10-03 → 2026-10-01)
DateTime monthOf(DateTime date) => DateTime(date.year, date.month);

/// 금액 합계.
int totalAmount(Iterable<Expense> expenses) =>
    expenses.fold(0, (sum, expense) => sum + expense.amount);

/// 고정 지출(정기 지출로 기록된 지출)을 뺀 지출만 고른다. 예산은 이 지출만으로 계산한다.
List<Expense> variableExpenses(Iterable<Expense> expenses) =>
    expenses.where((e) => !e.isFixed).toList();

/// [month]와 같은 연·월의 지출만 고른다.
List<Expense> expensesInMonth(Iterable<Expense> expenses, DateTime month) {
  return expenses
      .where((e) => e.date.year == month.year && e.date.month == month.month)
      .toList();
}

/// [day]와 같은 날짜의 지출만 고른다. 시각은 무시한다.
List<Expense> expensesOnDay(Iterable<Expense> expenses, DateTime day) {
  return expenses
      .where(
        (e) =>
            e.date.year == day.year &&
            e.date.month == day.month &&
            e.date.day == day.day,
      )
      .toList();
}

/// 일(1~31) → 그날 지출 합계. 한 달치 지출을 넣어 달력 칸에 표시할 때 쓴다.
/// 지출이 없는 날은 Map에 들어가지 않는다.
Map<int, int> dailyTotals(Iterable<Expense> expenses) {
  final totals = <int, int>{};
  for (final expense in expenses) {
    totals.update(
      expense.date.day,
      (sum) => sum + expense.amount,
      ifAbsent: () => expense.amount,
    );
  }
  return totals;
}
