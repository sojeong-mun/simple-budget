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
