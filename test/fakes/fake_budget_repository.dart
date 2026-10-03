import 'package:study_app/data/budget_repository.dart';

/// 위젯 테스트용 예산 저장소. 메모리 변수에 저장한다.
class FakeBudgetRepository implements BudgetRepository {
  FakeBudgetRepository([this.budget]);

  /// 테스트에서 저장 결과를 확인할 수 있도록 공개한다.
  int? budget;

  @override
  int? getMonthlyBudget() => budget;

  @override
  Future<void> setMonthlyBudget(int? amount) async => budget = amount;
}
