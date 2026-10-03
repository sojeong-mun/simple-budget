/// 한 달 예산 저장소가 지켜야 할 약속(인터페이스).
abstract interface class BudgetRepository {
  /// 설정된 한 달 예산. 설정하지 않았으면 null.
  int? getMonthlyBudget();

  /// 한 달 예산을 저장한다. null이면 예산을 해제한다.
  Future<void> setMonthlyBudget(int? amount);
}
