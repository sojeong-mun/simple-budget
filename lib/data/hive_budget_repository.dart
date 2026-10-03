import 'package:hive_ce/hive_ce.dart';
import 'package:study_app/data/budget_repository.dart';

/// 기기 안에 예산을 저장하는 저장소 (Hive).
///
/// 지출과 섞이지 않도록 별도 box(`settings`)에 `monthlyBudget` 한 칸으로 저장한다.
class HiveBudgetRepository implements BudgetRepository {
  HiveBudgetRepository._(this._box);

  static const boxName = 'settings';
  static const _key = 'monthlyBudget';

  final Box<int> _box;

  /// 저장 공간(box)을 열고 저장소를 만든다. 앱 시작 시 한 번 호출한다.
  static Future<HiveBudgetRepository> open() async {
    final box = await Hive.openBox<int>(boxName);
    return HiveBudgetRepository._(box);
  }

  @override
  int? getMonthlyBudget() => _box.get(_key);

  @override
  Future<void> setMonthlyBudget(int? amount) {
    return amount == null ? _box.delete(_key) : _box.put(_key, amount);
  }
}
