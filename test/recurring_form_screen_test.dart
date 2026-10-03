import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/models/recurring_expense.dart';
import 'package:study_app/models/repeat_rule.dart';
import 'package:study_app/screens/recurring_form_screen.dart';

/// 입력 화면을 열고, 닫힐 때 돌려준 값을 [onResult]로 받는다.
Future<void> _openForm(
  WidgetTester tester, {
  RecurringExpense? recurring,
  required void Function(RecurringExpense?) onResult,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            onResult(
              await Navigator.push<RecurringExpense>(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      RecurringFormScreen(recurring: recurring),
                ),
              ),
            );
          },
          child: const Text('열기'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('열기'));
  await tester.pumpAndSettle();
}

/// 화면 밖(아직 만들어지지 않은 아래쪽)에 있는 위젯까지 스크롤한다.
///
/// ListView는 보이는 부분만 만들기 때문에 ensureVisible로는 못 찾는 경우가 있다.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  // 스크롤 관성이 끝날 때까지 기다린다. 안 그러면 위치가 바뀌어 탭이 빗나간다.
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await _scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _fillBasics(WidgetTester tester) async {
  await tester.enterText(find.widgetWithText(TextFormField, '내용'), '헬스장');
  await tester.enterText(find.widgetWithText(TextFormField, '금액'), '50000');
}

ChoiceChip _chip(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));

void main() {
  setUpAll(() => initializeDateFormatting('ko'));

  testWidgets('새로 등록할 때는 매달이 선택되어 있고 직접 설정 칸은 숨겨져 있다', (tester) async {
    await _openForm(tester, onResult: (_) {});

    expect(_chip(tester, '매달').selected, isTrue);
    expect(find.widgetWithText(TextFormField, '간격'), findsNothing);
    expect(find.text('없음 (계속 반복)'), findsOneWidget);
  });

  testWidgets('매일을 고르고 저장하면 매일 규칙·오늘 시작으로 돌려준다', (tester) async {
    RecurringExpense? result;
    await _openForm(tester, onResult: (r) => result = r);

    await _fillBasics(tester);
    await _tapVisible(tester, find.widgetWithText(ChoiceChip, '매일'));
    await _tapVisible(tester, find.text('저장'));

    expect(result!.title, '헬스장');
    expect(result!.amount, 50000);
    expect(result!.rule, RepeatRule.daily);
    expect(result!.startDate, DateUtils.dateOnly(DateTime.now()));
    expect(result!.endDate, isNull);
    expect(result!.generatedCount, 0);
  });

  testWidgets('직접 설정: 2주마다로 저장된다', (tester) async {
    RecurringExpense? result;
    await _openForm(tester, onResult: (r) => result = r);

    await _fillBasics(tester);
    await _tapVisible(tester, find.widgetWithText(ChoiceChip, '직접 설정'));
    await _scrollTo(tester, find.widgetWithText(TextFormField, '간격'));
    await tester.enterText(find.widgetWithText(TextFormField, '간격'), '2');
    await _tapVisible(tester, find.byType(DropdownButton<RepeatUnit>));
    await tester.tap(find.text('주').last);
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('저장'));

    expect(result!.rule, const RepeatRule(RepeatUnit.week, 2));
    expect(result!.rule.label, '2주마다');
  });

  testWidgets('직접 설정 간격이 0이면 저장되지 않는다', (tester) async {
    RecurringExpense? result;
    await _openForm(tester, onResult: (r) => result = r);

    await _fillBasics(tester);
    await _tapVisible(tester, find.widgetWithText(ChoiceChip, '직접 설정'));
    await _scrollTo(tester, find.widgetWithText(TextFormField, '간격'));
    await tester.enterText(find.widgetWithText(TextFormField, '간격'), '0');
    await _tapVisible(tester, find.text('저장'));

    expect(find.text('1 이상'), findsOneWidget);
    expect(result, isNull);
  });

  group('수정', () {
    final original = RecurringExpense(
      id: 'r1',
      title: '스터디',
      amount: 30000,
      category: ExpenseCategory.culture,
      startDate: DateTime(2026, 9, 1),
      rule: const RepeatRule(RepeatUnit.week, 2),
      endDate: DateTime(2026, 12, 31),
      generatedCount: 3,
    );

    testWidgets('반복 주기는 바꿀 수 없고 안내 문구가 보인다', (tester) async {
      await _openForm(tester, recurring: original, onResult: (_) {});

      expect(find.text('30,000'), findsOneWidget); // 금액도 콤마 표시
      await _scrollTo(tester, find.widgetWithText(ChoiceChip, '직접 설정'));
      expect(_chip(tester, '직접 설정').selected, isTrue);
      expect(_chip(tester, '매달').onSelected, isNull); // 비활성

      final notice = find.textContaining('반복 주기와 시작일은 바꿀 수 없어요');
      await _scrollTo(tester, notice);
      expect(notice, findsOneWidget);
    });

    testWidgets('금액을 바꿔도 id·시작일·주기·기록 회차는 유지된다', (tester) async {
      RecurringExpense? result;
      await _openForm(tester, recurring: original, onResult: (r) => result = r);

      await tester.enterText(
        find.widgetWithText(TextFormField, '금액'),
        '35000',
      );
      await _tapVisible(tester, find.text('저장'));

      expect(result!.amount, 35000);
      expect(result!.id, 'r1');
      expect(result!.startDate, DateTime(2026, 9, 1));
      expect(result!.rule, const RepeatRule(RepeatUnit.week, 2));
      expect(result!.generatedCount, 3);
    });

    testWidgets('종료일 지우기를 누르면 계속 반복으로 바뀐다', (tester) async {
      RecurringExpense? result;
      await _openForm(tester, recurring: original, onResult: (r) => result = r);

      await _tapVisible(tester, find.byTooltip('종료일 지우기'));
      expect(find.text('없음 (계속 반복)'), findsOneWidget);

      await _tapVisible(tester, find.text('저장'));
      expect(result!.endDate, isNull);
    });
  });
}
