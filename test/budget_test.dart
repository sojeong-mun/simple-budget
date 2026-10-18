import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/logic/budget.dart';
import 'package:study_app/models/expense.dart';

BudgetStatus _status(int spent) => BudgetStatus(budget: 100000, spent: spent);

void main() {
  test('남은 금액과 사용 비율', () {
    final status = _status(30000);

    expect(status.remaining, 70000);
    expect(status.ratio, 0.3);
  });

  test('초과하면 남은 금액이 음수, 비율이 1보다 크다', () {
    final status = _status(120000);

    expect(status.remaining, -20000);
    expect(status.ratio, 1.2);
  });

  test('단계: 80% 미만 safe / 80~100% warning / 초과 over', () {
    expect(_status(0).level, BudgetLevel.safe);
    expect(_status(79999).level, BudgetLevel.safe);
    expect(_status(80000).level, BudgetLevel.warning);
    expect(_status(100000).level, BudgetLevel.warning); // 딱 맞게 쓴 건 초과 아님
    expect(_status(100001).level, BudgetLevel.over);
  });

  test('daysLeftInMonth: 오늘을 포함한 이번 달 남은 날 수 (말일·윤년)', () {
    expect(daysLeftInMonth(DateTime(2026, 10, 4)), 28);
    expect(daysLeftInMonth(DateTime(2026, 10, 31)), 1);
    expect(daysLeftInMonth(DateTime(2028, 2, 1)), 29);
  });

  test('dailyAllowance: 남은 예산을 남은 날로 나누고, 남은 예산이 없으면 0', () {
    expect(
      dailyAllowance(remaining: 28000, today: DateTime(2026, 10, 4)),
      1000,
    );
    expect(dailyAllowance(remaining: 100, today: DateTime(2026, 10, 1)), 3);
    expect(dailyAllowance(remaining: 0, today: DateTime(2026, 10, 4)), 0);
    expect(dailyAllowance(remaining: -5000, today: DateTime(2026, 10, 4)), 0);
  });

  test('expensesForBudget: 미포함이면 정기 지출(recurringId 있음)만 뺀다', () {
    final date = DateTime(2026, 10, 1);
    final manual = Expense(
      id: 'm',
      title: '점심',
      amount: 9000,
      date: date,
      createdAt: date,
    );
    final recurring = Expense(
      id: 'r',
      title: '월세',
      amount: 500000,
      date: date,
      createdAt: date,
      recurringId: 'rent',
    );
    final expenses = [manual, recurring];

    expect(expensesForBudget(expenses, includeRecurring: true), [
      manual,
      recurring,
    ]);
    expect(expensesForBudget(expenses, includeRecurring: false), [manual]);
  });
}
