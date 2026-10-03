import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/logic/budget.dart';

BudgetStatus _status(int spent) =>
    BudgetStatus(budget: 100000, spent: spent);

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
}
