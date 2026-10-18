/// 한 달 예산 저장소가 지켜야 할 약속(인터페이스).
abstract interface class BudgetRepository {
  /// 설정된 한 달 예산. 설정하지 않았으면 null.
  int? getMonthlyBudget();

  /// 한 달 예산을 저장한다. null이면 예산을 해제한다.
  Future<void> setMonthlyBudget(int? amount);

  /// 예산 사용액에 정기 지출을 포함할지. 설정한 적 없으면 false(미포함).
  bool getIncludeRecurring();

  /// 예산 사용액에 정기 지출을 포함할지 저장한다.
  Future<void> setIncludeRecurring(bool include);
}
