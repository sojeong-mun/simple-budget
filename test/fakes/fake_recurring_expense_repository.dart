import 'package:study_app/data/recurring_expense_repository.dart';
import 'package:study_app/models/recurring_expense.dart';

/// 위젯 테스트용 정기 지출 저장소. 메모리(Map)에 저장한다.
class FakeRecurringExpenseRepository implements RecurringExpenseRepository {
  FakeRecurringExpenseRepository([List<RecurringExpense> initial = const []]) {
    for (final recurring in initial) {
      items[recurring.id] = recurring;
    }
  }

  /// 테스트에서 저장 결과를 확인할 수 있도록 공개한다.
  final items = <String, RecurringExpense>{};

  @override
  List<RecurringExpense> getAll() => items.values.toList();

  @override
  Future<void> save(RecurringExpense recurring) async =>
      items[recurring.id] = recurring;

  @override
  Future<void> delete(String id) async => items.remove(id);
}
