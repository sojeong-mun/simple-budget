import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/screens/expense_list_screen.dart';

import 'fakes/fake_budget_repository.dart';
import 'fakes/fake_expense_repository.dart';
import 'fakes/fake_recurring_expense_repository.dart';

final _october = DateTime(2026, 10);

final _lunch = Expense(
  id: 'a1',
  title: '점심',
  amount: 9000,
  date: DateTime(2026, 10, 3),
  createdAt: DateTime(2026, 10, 3, 12, 30),
  category: ExpenseCategory.food,
  memo: '회사 근처',
);
final _coffee = Expense(
  id: 'a2',
  title: '커피',
  amount: 4500,
  date: DateTime(2026, 10, 2),
  createdAt: DateTime(2026, 10, 2, 9),
);
final _septemberMovie = Expense(
  id: 'a3',
  title: '영화',
  amount: 15000,
  date: DateTime(2026, 9, 20),
  createdAt: DateTime(2026, 9, 20, 20),
);

/// 화면 위쪽에 있을수록 작은 값.
double _topOf(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

/// 입력 화면의 저장 버튼이 화면 밖에 있을 수 있으므로 보이게 스크롤한 뒤 누른다.
Future<void> _tapSave(WidgetTester tester) async {
  await tester.ensureVisible(find.text('저장'));
  await tester.tap(find.text('저장'));
}

/// 가짜 저장소에 [expenses]를 넣고 목록 화면을 띄운다. 저장 결과 확인용으로 저장소를 돌려준다.
///
/// [month]를 생략하면 이번 달(실제 오늘 기준)을 보여준다.
Future<FakeExpenseRepository> _pumpScreen(
  WidgetTester tester,
  List<Expense> expenses, {
  DateTime? month,
}) async {
  final repository = FakeExpenseRepository(expenses);
  await tester.pumpWidget(
    MaterialApp(
      home: ExpenseListScreen(
        repository: repository,
        budgetRepository: FakeBudgetRepository(),
        recurringRepository: FakeRecurringExpenseRepository(),
        initialMonth: month,
      ),
    ),
  );
  return repository;
}

void main() {
  setUpAll(() => initializeDateFormatting('ko'));

  testWidgets('선택한 달의 지출이 날짜별로 묶여 표시된다', (tester) async {
    await _pumpScreen(tester, [_lunch, _coffee], month: _october);

    expect(find.text('2026년 10월'), findsOneWidget);
    expect(find.text('10월 3일 (토)'), findsOneWidget);
    expect(find.text('10월 2일 (금)'), findsOneWidget);
    expect(find.text('점심'), findsOneWidget);
    expect(find.text('식비 · 회사 근처'), findsOneWidget);
    expect(find.text('커피'), findsOneWidget);
    expect(find.text('기타'), findsOneWidget); // 카테고리 미지정 → 기타
  });

  testWidgets('추가할 때 고른 카테고리가 목록과 저장소에 반영된다', (tester) async {
    final repository = await _pumpScreen(tester, []);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '내용'), '버스');
    await tester.enterText(find.widgetWithText(TextFormField, '금액'), '1500');
    await tester.tap(find.widgetWithText(ChoiceChip, '교통'));
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(find.text('교통'), findsOneWidget);
    expect(repository.items.values.single.category, ExpenseCategory.transport);
  });

  testWidgets('월 합계와 날짜별 합계가 표시된다', (tester) async {
    await _pumpScreen(tester, [
      _lunch,
      _coffee,
      _septemberMovie,
    ], month: _october);

    // 월 합계 = 9,000 + 4,500 (9월 영화 제외)
    expect(find.text('13,500원'), findsOneWidget);
    // 10/3 합계(제목줄) + 점심 금액(줄) = 9,000원 2개
    expect(find.text('9,000원'), findsNWidgets(2));
    expect(find.text('15,000원'), findsNothing);
  });

  testWidgets('이전 달 버튼으로 다른 달의 지출을 볼 수 있다', (tester) async {
    await _pumpScreen(tester, [_lunch, _septemberMovie], month: _october);
    expect(find.text('영화'), findsNothing);

    await tester.tap(find.byTooltip('이전 달'));
    await tester.pump();

    expect(find.text('2026년 9월'), findsOneWidget);
    expect(find.text('영화'), findsOneWidget);
    expect(find.text('점심'), findsNothing);

    await tester.tap(find.byTooltip('다음 달'));
    await tester.pump();
    expect(find.text('2026년 10월'), findsOneWidget);
  });

  testWidgets('지출이 없는 달은 안내 문구와 0원이 표시된다', (tester) async {
    await _pumpScreen(tester, [], month: _october);

    expect(find.text('이 달에 기록된 지출이 없어요'), findsOneWidget);
    expect(find.text('0원'), findsOneWidget);
  });

  testWidgets('이번 달에서는 다음 달 버튼이 비활성화된다', (tester) async {
    await _pumpScreen(tester, []);

    final nextButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_right),
    );
    expect(nextButton.onPressed, isNull);
  });

  testWidgets('목록은 날짜 최신순으로 정렬된다', (tester) async {
    await _pumpScreen(tester, [_coffee, _lunch], month: _october);

    expect(_topOf(tester, '점심'), lessThan(_topOf(tester, '커피')));
  });

  testWidgets('날짜가 같으면 나중에 기록한 지출이 위에 온다', (tester) async {
    await _pumpScreen(tester, [
      Expense(
        id: 'z-old',
        title: '아침',
        amount: 3000,
        date: DateTime(2026, 10, 3),
        createdAt: DateTime(2026, 10, 3, 8),
      ),
      Expense(
        id: 'a-new',
        title: '저녁',
        amount: 12000,
        date: DateTime(2026, 10, 3),
        createdAt: DateTime(2026, 10, 3, 19),
      ),
    ], month: _october);

    // id 글자 순서(z > a)와 상관없이 기록 시각으로 정렬되어야 한다.
    expect(_topOf(tester, '저녁'), lessThan(_topOf(tester, '아침')));
  });

  testWidgets('오늘 새로 추가한 지출은 오늘 기존 지출보다 위에 온다', (tester) async {
    final now = DateTime.now();
    await _pumpScreen(tester, [
      Expense(
        id: 'e1',
        title: '점심',
        amount: 9000,
        date: DateUtils.dateOnly(now),
        createdAt: now.subtract(const Duration(minutes: 1)),
      ),
    ]);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '내용'), '서브웨이');
    await tester.enterText(find.widgetWithText(TextFormField, '금액'), '9000');
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(_topOf(tester, '서브웨이'), lessThan(_topOf(tester, '점심')));
  });

  testWidgets('+ 버튼으로 지출을 추가하면 저장소에도 저장된다', (tester) async {
    final repository = await _pumpScreen(tester, []);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('지출 추가'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, '내용'), '택시');
    await tester.enterText(find.widgetWithText(TextFormField, '금액'), '12000');
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(find.text('택시'), findsOneWidget);
    // 줄 금액 + 날짜 합계 + 월 합계
    expect(find.text('12,000원'), findsNWidgets(3));
    expect(repository.items.values.single.title, '택시');
  });

  testWidgets('줄을 누르면 기존 값으로 수정되고 저장소에도 반영된다', (tester) async {
    final repository = await _pumpScreen(tester, [_lunch], month: _october);

    await tester.tap(find.text('점심'));
    await tester.pumpAndSettle();
    expect(find.text('지출 수정'), findsOneWidget);

    final amountField = find.widgetWithText(TextFormField, '금액');
    expect(
      tester.widget<TextFormField>(amountField).controller!.text,
      '9,000',
    );

    await tester.enterText(amountField, '11000');
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(find.text('11,000원'), findsWidgets);
    expect(find.text('9,000원'), findsNothing);
    expect(repository.items['a1']!.amount, 11000);
  });

  testWidgets('왼쪽으로 밀면 삭제되고, 되돌리기로 복구된다 (저장소 포함)', (tester) async {
    final repository = await _pumpScreen(tester, [
      _lunch,
      _coffee,
    ], month: _october);

    await tester.drag(find.text('점심'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('점심'), findsNothing);
    expect(find.text('점심 삭제됨'), findsOneWidget);
    expect(find.text('4,500원'), findsNWidgets(3)); // 월 합계도 줄어든다
    expect(repository.items.containsKey('a1'), isFalse);

    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.text('점심'), findsOneWidget);
    expect(repository.items.containsKey('a1'), isTrue);
  });
}
