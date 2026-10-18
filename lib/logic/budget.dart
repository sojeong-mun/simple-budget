import 'package:study_app/models/expense.dart';

/// 예산 사용 단계.
enum BudgetLevel {
  /// 80% 미만 사용.
  safe,

  /// 80% 이상 ~ 100% 이하 사용.
  warning,

  /// 예산 초과.
  over,
}

/// 예산 대비 사용 현황.
class BudgetStatus {
  const BudgetStatus({required this.budget, required this.spent})
    : assert(budget > 0, '예산은 1원 이상이어야 한다');

  /// 경고 단계로 넘어가는 사용 비율.
  static const warningRatio = 0.8;

  final int budget;
  final int spent;

  /// 사용 비율. 1.0 = 100%. 초과하면 1보다 크다.
  double get ratio => spent / budget;

  /// 남은 금액. 초과하면 음수.
  int get remaining => budget - spent;

  BudgetLevel get level {
    if (ratio > 1) return BudgetLevel.over;
    if (ratio >= warningRatio) return BudgetLevel.warning;
    return BudgetLevel.safe;
  }
}

/// [today]가 속한 달의 남은 날 수 (오늘 포함). 10월 4일 → 28일.
int daysLeftInMonth(DateTime today) {
  // 다음 달 0일 = 이번 달 마지막 날.
  final lastDay = DateTime(today.year, today.month + 1, 0).day;
  return lastDay - today.day + 1;
}

/// 남은 예산을 이번 달 남은 날(오늘 포함)로 나눈 하루 사용 가능 금액. 원 단위 버림.
/// 남은 예산이 없으면 0.
int dailyAllowance({required int remaining, required DateTime today}) {
  if (remaining <= 0) return 0;
  return remaining ~/ daysLeftInMonth(today);
}

/// 예산 사용액 계산에 넣을 지출.
/// [includeRecurring]가 false면 정기 지출로 자동 기록된 지출(recurringId 있음)을 뺀다.
Iterable<Expense> expensesForBudget(
  Iterable<Expense> expenses, {
  required bool includeRecurring,
}) {
  if (includeRecurring) return expenses;
  return expenses.where((expense) => expense.recurringId == null);
}
