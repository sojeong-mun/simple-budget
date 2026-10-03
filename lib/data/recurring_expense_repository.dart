import 'package:study_app/models/recurring_expense.dart';

/// 정기 지출 저장소가 지켜야 할 약속(인터페이스).
abstract interface class RecurringExpenseRepository {
  /// 저장된 정기 지출 전체.
  List<RecurringExpense> getAll();

  /// 정기 지출을 저장한다. 같은 id가 있으면 덮어쓴다.
  Future<void> save(RecurringExpense recurring);

  /// id에 해당하는 정기 지출을 삭제한다. 이미 기록된 지출은 지우지 않는다.
  Future<void> delete(String id);
}
