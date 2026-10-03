import 'package:study_app/data/expense_repository.dart';
import 'package:study_app/models/expense.dart';

/// 위젯 테스트용 저장소. 파일 대신 메모리(Map)에 저장한다.
class FakeExpenseRepository implements ExpenseRepository {
  FakeExpenseRepository([List<Expense> initial = const []]) {
    for (final expense in initial) {
      items[expense.id] = expense;
    }
  }

  /// 테스트에서 저장 결과를 확인할 수 있도록 공개한다.
  final items = <String, Expense>{};

  @override
  List<Expense> getAll() => items.values.toList();

  @override
  Future<void> save(Expense expense) async => items[expense.id] = expense;

  @override
  Future<void> delete(String id) async => items.remove(id);
}
