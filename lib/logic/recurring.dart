import 'package:study_app/data/expense_repository.dart';
import 'package:study_app/data/recurring_expense_repository.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/models/recurring_expense.dart';

/// 한 번에 기록하는 최대 회차 수. 잘못된 설정으로 지출이 폭주하는 것을 막는다.
const maxRecordPerSync = 1000;

/// [recurring]에서 오늘(now 기준)까지 기한이 됐지만 아직 기록하지 않은 회차를 지출로 만든다.
///
/// 지출 id는 `정기지출id_회차번호`로 고정된다. 같은 회차를 두 번 저장해도
/// 덮어쓰기만 되어 중복 기록이 생기지 않는다.
List<Expense> dueExpenses(RecurringExpense recurring, {required DateTime now}) {
  final today = DateTime(now.year, now.month, now.day);
  final end = recurring.endDate;
  final result = <Expense>[];

  for (
    var n = recurring.generatedCount;
    result.length < maxRecordPerSync;
    n++
  ) {
    final date = recurring.occurrence(n);
    if (date.isAfter(today)) break;
    if (end != null && date.isAfter(end)) break;

    result.add(
      Expense(
        id: '${recurring.id}_$n',
        title: recurring.title,
        amount: recurring.amount,
        date: date,
        createdAt: now,
        category: recurring.category,
        memo: recurring.memo,
        recurringId: recurring.id,
      ),
    );
  }
  return result;
}

/// 모든 정기 지출의 기한 된 회차를 지출 저장소에 기록한다. 기록한 개수를 돌려준다.
Future<int> recordDueRecurringExpenses({
  required RecurringExpenseRepository recurringRepository,
  required ExpenseRepository expenseRepository,
  required DateTime now,
}) async {
  var recorded = 0;
  for (final recurring in recurringRepository.getAll()) {
    final due = dueExpenses(recurring, now: now);
    if (due.isEmpty) continue;

    // 지출을 먼저 저장하고 회차 수를 나중에 올린다.
    // 중간에 앱이 꺼져도 다음에 같은 id로 다시 저장될 뿐, 빠지거나 중복되지 않는다.
    for (final expense in due) {
      await expenseRepository.save(expense);
    }
    await recurringRepository.save(
      recurring.withGeneratedCount(recurring.generatedCount + due.length),
    );
    recorded += due.length;
  }
  return recorded;
}

/// 정기 지출 [recurringId]로 이미 기록된 지출 모두를 [source]의
/// 내용·금액·카테고리·메모로 맞춘다. 각 지출의 날짜·기록 시각·id는 그대로 둔다.
Future<void> applyToRecordedExpenses({
  required String recurringId,
  required ({String title, int amount, ExpenseCategory category, String? memo})
  source,
  required ExpenseRepository expenseRepository,
}) async {
  final recorded = expenseRepository
      .getAll()
      .where((e) => e.recurringId == recurringId)
      .toList();
  for (final expense in recorded) {
    await expenseRepository.save(
      Expense(
        id: expense.id,
        title: source.title,
        amount: source.amount,
        date: expense.date,
        createdAt: expense.createdAt,
        category: source.category,
        memo: source.memo,
        recurringId: recurringId,
        // 사진은 지출마다 따로 → 다른 날짜로 퍼뜨리지 않는다.
        photos: expense.photos,
      ),
    );
  }
}

/// 정기 지출 설정을 수정했을 때: 설정을 저장하고 이미 기록된 지출에도 반영한다.
Future<void> saveRecurringAndRecorded({
  required RecurringExpense recurring,
  required RecurringExpenseRepository recurringRepository,
  required ExpenseRepository expenseRepository,
}) async {
  await recurringRepository.save(recurring);
  await applyToRecordedExpenses(
    recurringId: recurring.id,
    source: (
      title: recurring.title,
      amount: recurring.amount,
      category: recurring.category,
      memo: recurring.memo,
    ),
    expenseRepository: expenseRepository,
  );
}

/// 정기 지출로 기록된 지출 하나를 수정했을 때: 그 지출(날짜 포함)을 저장하고,
/// 같은 정기 지출로 기록된 다른 지출과 정기 지출 설정에도 같은 내용을 반영한다.
/// 정기 지출 설정이 이미 삭제됐으면 기록된 지출끼리만 맞춘다.
Future<void> saveExpenseAndRecurring({
  required Expense edited,
  required RecurringExpenseRepository recurringRepository,
  required ExpenseRepository expenseRepository,
}) async {
  await expenseRepository.save(edited);
  final recurringId = edited.recurringId;
  if (recurringId == null) return;

  final source = (
    title: edited.title,
    amount: edited.amount,
    category: edited.category,
    memo: edited.memo,
  );
  final rule = recurringRepository
      .getAll()
      .where((r) => r.id == recurringId)
      .firstOrNull;
  if (rule != null) {
    await recurringRepository.save(
      rule.withDetails(
        title: source.title,
        amount: source.amount,
        category: source.category,
        memo: source.memo,
      ),
    );
  }
  await applyToRecordedExpenses(
    recurringId: recurringId,
    source: source,
    expenseRepository: expenseRepository,
  );
}
