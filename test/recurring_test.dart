import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/logic/recurring.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/models/recurring_expense.dart';
import 'package:study_app/models/repeat_rule.dart';

import 'fakes/fake_expense_repository.dart';
import 'fakes/fake_recurring_expense_repository.dart';

/// 매달 25일 월세. 2026-08-25 시작.
RecurringExpense _rent({DateTime? endDate, int generatedCount = 0}) {
  return RecurringExpense(
    id: 'rent',
    title: '월세',
    amount: 500000,
    category: ExpenseCategory.living,
    memo: '관리비 포함',
    startDate: DateTime(2026, 8, 25),
    rule: RepeatRule.monthly,
    endDate: endDate,
    generatedCount: generatedCount,
  );
}

final _now = DateTime(2026, 10, 25, 9, 30);

void main() {
  group('RecurringExpense', () {
    test('toMap → fromMap 후에도 값이 같다', () {
      final original = RecurringExpense(
        id: 'r1',
        title: '스터디',
        amount: 30000,
        category: ExpenseCategory.culture,
        startDate: DateTime(2026, 10, 1),
        rule: const RepeatRule(RepeatUnit.week, 2),
        endDate: DateTime(2026, 12, 31),
        generatedCount: 3,
      );

      final restored = RecurringExpense.fromMap(original.toMap());

      expect(restored.id, 'r1');
      expect(restored.title, '스터디');
      expect(restored.amount, 30000);
      expect(restored.category, ExpenseCategory.culture);
      expect(restored.startDate, DateTime(2026, 10, 1));
      expect(restored.rule, const RepeatRule(RepeatUnit.week, 2));
      expect(restored.endDate, DateTime(2026, 12, 31));
      expect(restored.generatedCount, 3);
      expect(restored.memo, isNull);
    });

    test('nextDate: 아직 기록 안 한 다음 회차, 종료일 지나면 null', () {
      expect(_rent(generatedCount: 2).nextDate, DateTime(2026, 10, 25));
      expect(
        _rent(endDate: DateTime(2026, 9, 30), generatedCount: 2).nextDate,
        isNull,
      );
    });
  });

  group('Expense.recurringId', () {
    test('저장·복원되고, 예전 데이터에는 없으면 null', () {
      final expense = Expense(
        id: 'rent_0',
        title: '월세',
        amount: 500000,
        date: DateTime(2026, 8, 25),
        createdAt: DateTime(2026, 8, 25),
        recurringId: 'rent',
      );
      expect(Expense.fromMap(expense.toMap()).recurringId, 'rent');

      final oldMap = expense.toMap()..remove('recurringId');
      expect(Expense.fromMap(oldMap).recurringId, isNull);
    });
  });

  group('dueExpenses', () {
    test('시작일부터 오늘까지의 회차를 모두 만든다 (오늘 포함)', () {
      final due = dueExpenses(_rent(), now: _now);

      expect(due.map((e) => e.date), [
        DateTime(2026, 8, 25),
        DateTime(2026, 9, 25),
        DateTime(2026, 10, 25),
      ]);
      expect(due.first.title, '월세');
      expect(due.first.amount, 500000);
      expect(due.first.category, ExpenseCategory.living);
      expect(due.first.memo, '관리비 포함');
      expect(due.first.recurringId, 'rent');
    });

    test('id는 정기지출id_회차번호로 고정된다', () {
      final due = dueExpenses(_rent(), now: _now);
      expect(due.map((e) => e.id), ['rent_0', 'rent_1', 'rent_2']);
    });

    test('이미 기록한 회차는 건너뛴다', () {
      final due = dueExpenses(_rent(generatedCount: 2), now: _now);
      expect(due.map((e) => e.id), ['rent_2']);
    });

    test('종료일 이후 회차는 만들지 않는다', () {
      final due = dueExpenses(_rent(endDate: DateTime(2026, 9, 25)), now: _now);
      expect(due, hasLength(2));
    });

    test('시작일이 미래면 아무것도 만들지 않는다', () {
      final future = RecurringExpense(
        id: 'f',
        title: '미래',
        amount: 1000,
        startDate: DateTime(2026, 11, 1),
        rule: RepeatRule.daily,
      );
      expect(dueExpenses(future, now: _now), isEmpty);
    });
  });

  group('recordDueRecurringExpenses', () {
    test('기한 된 회차를 지출로 저장하고 기록한 회차 수를 올린다', () async {
      final recurringRepository = FakeRecurringExpenseRepository([_rent()]);
      final expenseRepository = FakeExpenseRepository();

      final recorded = await recordDueRecurringExpenses(
        recurringRepository: recurringRepository,
        expenseRepository: expenseRepository,
        now: _now,
      );

      expect(recorded, 3);
      expect(expenseRepository.items.keys, ['rent_0', 'rent_1', 'rent_2']);
      expect(recurringRepository.items['rent']!.generatedCount, 3);
    });

    test('다시 실행해도 중복으로 기록하지 않는다', () async {
      final recurringRepository = FakeRecurringExpenseRepository([_rent()]);
      final expenseRepository = FakeExpenseRepository();
      Future<int> record() => recordDueRecurringExpenses(
        recurringRepository: recurringRepository,
        expenseRepository: expenseRepository,
        now: _now,
      );

      await record();
      final second = await record();

      expect(second, 0);
      expect(expenseRepository.items, hasLength(3));
    });

    test('기록된 지출을 지워도 다시 생기지 않는다', () async {
      final recurringRepository = FakeRecurringExpenseRepository([_rent()]);
      final expenseRepository = FakeExpenseRepository();

      await recordDueRecurringExpenses(
        recurringRepository: recurringRepository,
        expenseRepository: expenseRepository,
        now: _now,
      );
      await expenseRepository.delete('rent_1');
      await recordDueRecurringExpenses(
        recurringRepository: recurringRepository,
        expenseRepository: expenseRepository,
        now: _now,
      );

      expect(expenseRepository.items.containsKey('rent_1'), isFalse);
    });
  });

  group('정기 지출 수정 반영', () {
    /// 월세 3회차(8\/25, 9\/25, 10\/25)를 기록하고, 정기 지출과 무관한 지출 하나를 둔다.
    Future<(FakeRecurringExpenseRepository, FakeExpenseRepository)>
    recorded() async {
      final recurringRepository = FakeRecurringExpenseRepository([_rent()]);
      final expenseRepository = FakeExpenseRepository([
        Expense(
          id: 'lunch',
          title: '점심',
          amount: 9000,
          date: DateTime(2026, 10, 25),
          createdAt: _now,
        ),
      ]);
      await recordDueRecurringExpenses(
        recurringRepository: recurringRepository,
        expenseRepository: expenseRepository,
        now: _now,
      );
      return (recurringRepository, expenseRepository);
    }

    test('기록된 지출 하나를 수정하면 같은 정기 지출의 지출·설정이 모두 바뀐다', () async {
      final (recurringRepository, expenseRepository) = await recorded();
      final target = expenseRepository.items['rent_2']!;

      await saveExpenseAndRecurring(
        edited: Expense(
          id: target.id,
          title: '월세 적금',
          amount: 300000,
          date: DateTime(2026, 10, 24), // 날짜는 이 지출만 바뀐다
          createdAt: target.createdAt,
          category: ExpenseCategory.savings,
          recurringId: 'rent',
        ),
        recurringRepository: recurringRepository,
        expenseRepository: expenseRepository,
      );

      for (final id in ['rent_0', 'rent_1', 'rent_2']) {
        final e = expenseRepository.items[id]!;
        expect(e.title, '월세 적금');
        expect(e.amount, 300000);
        expect(e.category, ExpenseCategory.savings);
        expect(e.memo, isNull);
      }
      expect(expenseRepository.items['rent_0']!.date, DateTime(2026, 8, 25));
      expect(expenseRepository.items['rent_2']!.date, DateTime(2026, 10, 24));

      final rule = recurringRepository.items['rent']!;
      expect(rule.category, ExpenseCategory.savings);
      expect(rule.amount, 300000);
      expect(rule.generatedCount, 3); // 기록 회차는 그대로 → 중복 기록 없음
      expect(rule.startDate, DateTime(2026, 8, 25));

      expect(expenseRepository.items['lunch']!.title, '점심'); // 무관한 지출은 그대로
    });

    test('사진은 수정한 지출에만 남고 다른 날짜로 퍼지지 않는다', () async {
      final (recurringRepository, expenseRepository) = await recorded();
      final target = expenseRepository.items['rent_2']!;

      await saveExpenseAndRecurring(
        edited: Expense(
          id: target.id,
          title: '월세',
          amount: target.amount,
          date: target.date,
          createdAt: target.createdAt,
          category: target.category,
          recurringId: 'rent',
          photos: const ['receipt.jpg'],
        ),
        recurringRepository: recurringRepository,
        expenseRepository: expenseRepository,
      );

      expect(expenseRepository.items['rent_2']!.photos, ['receipt.jpg']);
      expect(expenseRepository.items['rent_0']!.photos, isEmpty);
      expect(expenseRepository.items['rent_1']!.photos, isEmpty);
    });

    test('정기 지출 설정을 수정하면 이미 기록된 지출도 바뀐다 (날짜는 그대로)', () async {
      final (recurringRepository, expenseRepository) = await recorded();

      await saveRecurringAndRecorded(
        recurring: recurringRepository.items['rent']!.withDetails(
          title: '월세',
          amount: 550000,
          category: ExpenseCategory.living,
          memo: null,
        ),
        recurringRepository: recurringRepository,
        expenseRepository: expenseRepository,
      );

      final rents = expenseRepository.items.values.where(
        (e) => e.recurringId == 'rent',
      );
      expect(rents.map((e) => e.amount), everyElement(550000));
      expect(rents.map((e) => e.memo), everyElement(isNull));
      expect(expenseRepository.items['rent_1']!.date, DateTime(2026, 9, 25));
    });

    test('정기 지출 설정이 삭제됐으면 기록된 지출끼리만 맞춘다', () async {
      final (recurringRepository, expenseRepository) = await recorded();
      await recurringRepository.delete('rent');
      final target = expenseRepository.items['rent_0']!;

      await saveExpenseAndRecurring(
        edited: Expense(
          id: target.id,
          title: target.title,
          amount: target.amount,
          date: target.date,
          createdAt: target.createdAt,
          category: ExpenseCategory.savings,
          recurringId: 'rent',
        ),
        recurringRepository: recurringRepository,
        expenseRepository: expenseRepository,
      );

      expect(
        expenseRepository.items['rent_2']!.category,
        ExpenseCategory.savings,
      );
      expect(recurringRepository.items, isEmpty); // 설정을 다시 만들지 않는다
    });

    test('직접 입력한 지출은 그 지출만 바뀐다', () async {
      final (recurringRepository, expenseRepository) = await recorded();
      final lunch = expenseRepository.items['lunch']!;

      await saveExpenseAndRecurring(
        edited: Expense(
          id: lunch.id,
          title: '저녁',
          amount: lunch.amount,
          date: lunch.date,
          createdAt: lunch.createdAt,
        ),
        recurringRepository: recurringRepository,
        expenseRepository: expenseRepository,
      );

      expect(expenseRepository.items['lunch']!.title, '저녁');
      expect(expenseRepository.items['rent_0']!.title, '월세');
    });
  });
}
