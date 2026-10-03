import 'package:hive_ce/hive_ce.dart';
import 'package:study_app/data/recurring_expense_repository.dart';
import 'package:study_app/models/recurring_expense.dart';

/// 기기 안에 정기 지출을 저장하는 저장소 (Hive). 일반 지출과 별도 box에 저장한다.
class HiveRecurringExpenseRepository implements RecurringExpenseRepository {
  HiveRecurringExpenseRepository._(this._box);

  static const boxName = 'recurring_expenses';

  final Box<Map> _box;

  static Future<HiveRecurringExpenseRepository> open() async {
    final box = await Hive.openBox<Map>(boxName);
    return HiveRecurringExpenseRepository._(box);
  }

  @override
  List<RecurringExpense> getAll() =>
      _box.values.map(RecurringExpense.fromMap).toList();

  @override
  Future<void> save(RecurringExpense recurring) =>
      _box.put(recurring.id, recurring.toMap());

  @override
  Future<void> delete(String id) => _box.delete(id);
}
