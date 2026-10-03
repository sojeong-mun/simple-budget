import 'package:study_app/models/expense.dart';

/// 지출 저장소가 지켜야 할 약속(인터페이스).
///
/// 화면은 이 약속만 알고, 실제로 어디에 저장하는지(Hive, 테스트용 메모리 등)는 모른다.
abstract interface class ExpenseRepository {
  /// 저장된 지출 전체.
  List<Expense> getAll();

  /// 지출을 저장한다. 같은 id가 있으면 덮어쓴다.
  Future<void> save(Expense expense);

  /// id에 해당하는 지출을 삭제한다.
  Future<void> delete(String id);
}
