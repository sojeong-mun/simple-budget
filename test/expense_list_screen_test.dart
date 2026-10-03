import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/screens/expense_list_screen.dart';

import 'fakes/fake_expense_repository.dart';

final _lunch = Expense(
  id: 'a1',
  title: '점심',
  amount: 9000,
  date: DateTime(2026, 10, 3),
  createdAt: DateTime(2026, 10, 3, 12, 30),
  memo: '회사 근처',
);
final _coffee = Expense(
  id: 'a2',
  title: '커피',
  amount: 4500,
  date: DateTime(2026, 10, 2),
  createdAt: DateTime(2026, 10, 2, 9),
);

/// 화면 위쪽에 있을수록 작은 값.
double _topOf(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

/// 가짜 저장소에 [expenses]를 넣고 목록 화면을 띄운다. 저장 결과 확인용으로 저장소를 돌려준다.
Future<FakeExpenseRepository> _pumpScreen(
  WidgetTester tester,
  List<Expense> expenses,
) async {
  final repository = FakeExpenseRepository(expenses);
  await tester.pumpWidget(
    MaterialApp(home: ExpenseListScreen(repository: repository)),
  );
  return repository;
}

void main() {
  testWidgets('지출 목록에 내용·날짜·메모·금액이 표시된다', (tester) async {
    await _pumpScreen(tester, [_lunch, _coffee]);

    expect(find.text('점심'), findsOneWidget);
    expect(find.text('10월 3일 · 회사 근처'), findsOneWidget);
    expect(find.text('9000원'), findsOneWidget);
    expect(find.text('커피'), findsOneWidget);
    expect(find.text('10월 2일'), findsOneWidget);
    expect(find.text('4500원'), findsOneWidget);
  });

  testWidgets('지출이 없으면 안내 문구가 표시된다', (tester) async {
    await _pumpScreen(tester, []);

    expect(find.text('아직 기록된 지출이 없어요'), findsOneWidget);
  });

  testWidgets('목록은 날짜 최신순으로 정렬된다', (tester) async {
    await _pumpScreen(tester, [_coffee, _lunch]);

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
    ]);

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
    await tester.tap(find.text('저장'));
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
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.text('택시'), findsOneWidget);
    expect(find.text('12000원'), findsOneWidget);
    expect(repository.items.values.single.title, '택시');
  });

  testWidgets('줄을 누르면 기존 값으로 수정되고 저장소에도 반영된다', (tester) async {
    final repository = await _pumpScreen(tester, [_lunch]);

    await tester.tap(find.text('점심'));
    await tester.pumpAndSettle();
    expect(find.text('지출 수정'), findsOneWidget);

    final amountField = find.widgetWithText(TextFormField, '금액');
    expect(
      tester.widget<TextFormField>(amountField).controller!.text,
      '9000',
    );

    await tester.enterText(amountField, '11000');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.text('11000원'), findsOneWidget);
    expect(find.text('9000원'), findsNothing);
    expect(repository.items['a1']!.amount, 11000);
  });

  testWidgets('왼쪽으로 밀면 삭제되고, 되돌리기로 복구된다 (저장소 포함)', (tester) async {
    final repository = await _pumpScreen(tester, [_lunch, _coffee]);

    await tester.drag(find.text('점심'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('점심'), findsNothing);
    expect(find.text('점심 삭제됨'), findsOneWidget);
    expect(repository.items.containsKey('a1'), isFalse);

    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.text('점심'), findsOneWidget);
    expect(repository.items.containsKey('a1'), isTrue);
  });
}
