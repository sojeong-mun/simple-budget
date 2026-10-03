import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/screens/expense_form_screen.dart';

/// 저장 버튼이 화면 밖에 있을 수 있으므로 보이게 스크롤한 뒤 누른다.
Future<void> _tapSave(WidgetTester tester) async {
  await tester.ensureVisible(find.text('저장'));
  await tester.tap(find.text('저장'));
}

bool _isSelected(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

void main() {
  setUpAll(() => initializeDateFormatting('ko'));

  testWidgets('내용·금액이 비어 있으면 저장되지 않고 안내 문구가 나온다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExpenseFormScreen()));

    await _tapSave(tester);
    await tester.pump();

    expect(find.text('내용을 입력해 주세요'), findsOneWidget);
    expect(find.text('금액을 1원 이상 입력해 주세요'), findsOneWidget);
    expect(find.byType(ExpenseFormScreen), findsOneWidget);
  });

  testWidgets('금액 0원은 저장되지 않는다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExpenseFormScreen()));

    await tester.enterText(find.widgetWithText(TextFormField, '내용'), '점심');
    await tester.enterText(find.widgetWithText(TextFormField, '금액'), '0');
    await _tapSave(tester);
    await tester.pump();

    expect(find.text('금액을 1원 이상 입력해 주세요'), findsOneWidget);
  });

  testWidgets('금액 칸은 숫자만 받고 콤마가 자동으로 들어간다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExpenseFormScreen()));

    final amountField = find.widgetWithText(TextFormField, '금액');
    await tester.enterText(amountField, '1a2000원');

    expect(
      tester.widget<TextFormField>(amountField).controller!.text,
      '12,000',
    );
  });

  testWidgets('새 지출은 식비가 선택된 상태로 시작한다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExpenseFormScreen()));

    expect(_isSelected(tester, '식비'), isTrue);
    expect(_isSelected(tester, '교통'), isFalse);
  });

  testWidgets('카테고리 칩을 누르면 선택이 바뀐다 (하나만 선택)', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExpenseFormScreen()));

    await tester.tap(find.widgetWithText(ChoiceChip, '쇼핑'));
    await tester.pump();

    expect(_isSelected(tester, '쇼핑'), isTrue);
    expect(_isSelected(tester, '식비'), isFalse);
  });

  testWidgets('수정할 때는 기존 카테고리가 선택되어 있다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ExpenseFormScreen(
          expense: Expense(
            id: 'a1',
            title: '영화',
            amount: 15000,
            date: DateTime(2026, 10, 1),
            createdAt: DateTime(2026, 10, 1, 20),
            category: ExpenseCategory.culture,
          ),
        ),
      ),
    );

    expect(_isSelected(tester, '문화·여가'), isTrue);
    expect(_isSelected(tester, '식비'), isFalse);
  });
}
