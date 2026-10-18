import 'package:hive_ce/hive_ce.dart';
import 'package:study_app/data/budget_repository.dart';

/// 기기 안에 예산을 저장하는 저장소 (Hive).
///
/// 지출과 섞이지 않도록 별도 box(`settings`)에 칸(key)별로 저장한다.
/// - `monthlyBudget`: 한 달 예산 (int)
/// - `includeRecurring`: 예산에 정기 지출 포함 여부 (bool)
class HiveBudgetRepository implements BudgetRepository {
  HiveBudgetRepository._(this._box);

  static const boxName = 'settings';
  static const _budgetKey = 'monthlyBudget';
  static const _includeRecurringKey = 'includeRecurring';

  /// 칸마다 값의 타입이 달라서(int, bool) 타입을 정하지 않은 box로 연다.
  final Box<dynamic> _box;

  /// 저장 공간(box)을 열고 저장소를 만든다. 앱 시작 시 한 번 호출한다.
  static Future<HiveBudgetRepository> open() async {
    final box = await Hive.openBox<dynamic>(boxName);
    return HiveBudgetRepository._(box);
  }

  @override
  int? getMonthlyBudget() => _box.get(_budgetKey) as int?;

  @override
  Future<void> setMonthlyBudget(int? amount) {
    return amount == null
        ? _box.delete(_budgetKey)
        : _box.put(_budgetKey, amount);
  }

  // 저장된 값이 없으면 미포함. (1.0.4는 정기 지출을 항상 뺐다 → 업데이트 후에도 같은 동작)
  @override
  bool getIncludeRecurring() =>
      _box.get(_includeRecurringKey, defaultValue: false) as bool;

  @override
  Future<void> setIncludeRecurring(bool include) =>
      _box.put(_includeRecurringKey, include);
}
