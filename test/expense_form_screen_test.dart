import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/screens/expense_form_screen.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ko'));

  testWidgets('내용·금액이 비어 있으면 저장되지 않고 안내 문구가 나온다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExpenseFormScreen()));

    await tester.tap(find.text('저장'));
    await tester.pump();

    expect(find.text('내용을 입력해 주세요'), findsOneWidget);
    expect(find.text('금액을 1원 이상 입력해 주세요'), findsOneWidget);
    expect(find.byType(ExpenseFormScreen), findsOneWidget);
  });

  testWidgets('금액 0원은 저장되지 않는다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExpenseFormScreen()));

    await tester.enterText(find.widgetWithText(TextFormField, '내용'), '점심');
    await tester.enterText(find.widgetWithText(TextFormField, '금액'), '0');
    await tester.tap(find.text('저장'));
    await tester.pump();

    expect(find.text('금액을 1원 이상 입력해 주세요'), findsOneWidget);
  });

  testWidgets('금액 칸에는 숫자만 입력된다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExpenseFormScreen()));

    final amountField = find.widgetWithText(TextFormField, '금액');
    await tester.enterText(amountField, '1a2,000원');

    expect(
      tester.widget<TextFormField>(amountField).controller!.text,
      '12000',
    );
  });
}
