import 'package:hive_ce/hive_ce.dart';
import 'package:study_app/data/expense_repository.dart';
import 'package:study_app/models/expense.dart';

/// 기기 안에 지출을 저장하는 저장소 (Hive).
///
/// 지출 하나를 `id → Map` 한 칸으로 저장한다.
class HiveExpenseRepository implements ExpenseRepository {
  HiveExpenseRepository._(this._box);

  static const boxName = 'expenses';

  final Box<Map> _box;

  /// 저장 공간(box)을 열고 저장소를 만든다. 앱 시작 시 한 번 호출한다.
  static Future<HiveExpenseRepository> open() async {
    final box = await Hive.openBox<Map>(boxName);
    return HiveExpenseRepository._(box);
  }

  @override
  List<Expense> getAll() => _box.values.map(Expense.fromMap).toList();

  @override
  Future<void> save(Expense expense) => _box.put(expense.id, expense.toMap());

  @override
  Future<void> delete(String id) => _box.delete(id);
}
