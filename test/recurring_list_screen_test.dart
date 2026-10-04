import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/models/recurring_expense.dart';
import 'package:study_app/models/repeat_rule.dart';
import 'package:study_app/screens/home_screen.dart';
import 'package:study_app/screens/recurring_list_screen.dart';

import 'fakes/fake_photo_storage.dart';
import 'fakes/fake_budget_repository.dart';
import 'fakes/fake_expense_repository.dart';
import 'fakes/fake_recurring_expense_repository.dart';

final _today = DateUtils.dateOnly(DateTime.now());

RecurringExpense _recurring(
  String id,
  String title, {
  DateTime? startDate,
  DateTime? endDate,
  int generatedCount = 0,
}) {
  return RecurringExpense(
    id: id,
    title: title,
    amount: 10000,
    category: ExpenseCategory.living,
    startDate: startDate ?? _today,
    rule: RepeatRule.monthly,
    endDate: endDate,
    generatedCount: generatedCount,
  );
}

Future<FakeRecurringExpenseRepository> _pumpRecurringScreen(
  WidgetTester tester,
  List<RecurringExpense> items,
) async {
  final repository = FakeRecurringExpenseRepository(items);
  await tester.pumpWidget(
    MaterialApp(
      home: RecurringListScreen(
        repository: repository,
        expenseRepository: FakeExpenseRepository(),
      ),
    ),
  );
  return repository;
}

void main() {
  setUpAll(() => initializeDateFormatting('ko'));

  group('정기 지출 관리 화면', () {
    testWidgets('등록된 게 없으면 안내 문구', (tester) async {
      await _pumpRecurringScreen(tester, []);

      expect(find.textContaining('등록된 정기 지출이 없어요'), findsOneWidget);
    });

    testWidgets('주기·다음 날짜·금액을 보여주고, 끝난 건 종료됨', (tester) async {
      await _pumpRecurringScreen(tester, [
        _recurring('a', '월세'),
        _recurring(
          'b',
          '체육관',
          startDate: DateTime(2026, 1, 1),
          endDate: DateTime(2026, 3, 1),
          generatedCount: 3,
        ),
      ]);

      expect(find.text('월세'), findsOneWidget);
      expect(find.textContaining('매달 · 다음'), findsOneWidget);
      expect(find.text('10,000원'), findsNWidgets(2));
      expect(find.text('매달 · 종료됨'), findsOneWidget);
    });

    testWidgets('+ 버튼으로 등록하면 목록과 저장소에 추가된다', (tester) async {
      final repository = await _pumpRecurringScreen(tester, []);

      await tester.tap(find.byTooltip('정기 지출 등록'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextFormField, '내용'), '넷플릭스');
      await tester.enterText(find.widgetWithText(TextFormField, '금액'), '17000');
      // 키보드를 닫는다. 입력 칸에 포커스가 남아 있으면 화면이 그 칸 쪽으로 되돌아간다.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      // 입력 화면 아래쪽은 스크롤해야 만들어진다.
      await tester.scrollUntilVisible(
        find.text('저장'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle(); // 스크롤 관성이 끝난 뒤 탭
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();

      expect(find.text('넷플릭스'), findsOneWidget);
      expect(find.text('17,000원'), findsOneWidget);
      expect(repository.items.values.single.rule, RepeatRule.monthly);
    });

    testWidgets('밀어서 삭제: 취소하면 남고, 삭제하면 사라진다', (tester) async {
      final repository = await _pumpRecurringScreen(tester, [
        _recurring('a', '월세'),
      ]);

      await tester.drag(find.text('월세'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(find.text('정기 지출 삭제'), findsOneWidget);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect(find.text('월세'), findsOneWidget);

      await tester.drag(find.text('월세'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();
      expect(find.text('월세'), findsNothing);
      expect(repository.items, isEmpty);
    });
  });

  group('지출 목록 화면과 연결', () {
    Future<(FakeExpenseRepository, FakeRecurringExpenseRepository)> pumpList(
      WidgetTester tester,
      List<RecurringExpense> recurring,
    ) async {
      // 달력 아래 목록까지 한 화면에 보이도록 테스트 화면을 세로로 길게 만든다.
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final expenseRepository = FakeExpenseRepository();
      final recurringRepository = FakeRecurringExpenseRepository(recurring);
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            repository: expenseRepository,
            budgetRepository: FakeBudgetRepository(),
            recurringRepository: recurringRepository,
            photoStorage: FakePhotoStorage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (expenseRepository, recurringRepository);
    }

    testWidgets('화면을 열면 오늘 기한인 정기 지출이 기록되고 알림이 뜬다', (tester) async {
      final (expenseRepository, recurringRepository) = await pumpList(tester, [
        _recurring('rent', '월세'),
      ]);

      expect(find.text('정기 지출 1건을 기록했어요'), findsOneWidget);
      expect(find.text('월세'), findsOneWidget);
      expect(find.text('생활 · 정기'), findsOneWidget);
      expect(expenseRepository.items.keys, ['rent_0']);
      expect(recurringRepository.items['rent']!.generatedCount, 1);
    });

    testWidgets('기한 된 게 없으면 알림이 뜨지 않는다', (tester) async {
      await pumpList(tester, [
        _recurring(
          'later',
          '보험',
          startDate: _today.add(const Duration(days: 3)),
        ),
      ]);

      expect(find.textContaining('건을 기록했어요'), findsNothing);
    });

    testWidgets('관리 화면에서 돌아오면 새로 등록한 정기 지출이 바로 기록된다', (tester) async {
      final (expenseRepository, recurringRepository) = await pumpList(
        tester,
        [],
      );

      await tester.tap(find.text('정기 지출 관리'));
      await tester.pumpAndSettle();
      expect(find.byType(RecurringListScreen), findsOneWidget);

      // 관리 화면에서 등록한 것과 같은 상태를 만든다.
      await recurringRepository.save(_recurring('gym', '헬스장'));
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('헬스장'), findsOneWidget);
      expect(expenseRepository.items.keys, ['gym_0']);
    });

    testWidgets('정기 지출로 기록된 지출의 카테고리를 바꾸면 다른 날짜 것도 바뀐다', (tester) async {
      // 두 달 전 시작 → 3회차 기록. 목록에는 이번 달 것만 보인다.
      final (expenseRepository, recurringRepository) = await pumpList(tester, [
        _recurring(
          'save',
          '적금',
          startDate: DateTime(_today.year, _today.month - 2, _today.day),
        ),
      ]);
      expect(expenseRepository.items, hasLength(3));
      // "3건을 기록했어요" 알림이 사라질 때까지 기다린다 (저장 버튼을 가린다).
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('적금'));
      await tester.pumpAndSettle();
      expect(find.textContaining('함께 바뀌어요'), findsOneWidget);
      await tester.ensureVisible(find.widgetWithText(ChoiceChip, '예적금'));
      await tester.tap(find.widgetWithText(ChoiceChip, '예적금'));
      await tester.pump();
      await tester.ensureVisible(find.text('저장'));
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();

      expect(
        expenseRepository.items.values.map((e) => e.category),
        everyElement(ExpenseCategory.savings),
      );
      expect(
        recurringRepository.items['save']!.category,
        ExpenseCategory.savings,
      );
      expect(find.text('예적금 · 정기'), findsOneWidget);
    });
  });
}
