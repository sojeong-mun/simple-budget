import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/screens/expense_list_screen.dart';

void main() {
  testWidgets('지출 목록에 내용·날짜·메모·금액이 표시된다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ExpenseListScreen(
          expenses: [
            Expense(
              id: 'a1',
              title: '점심',
              amount: 9000,
              date: DateTime(2026, 10, 3),
              memo: '회사 근처',
            ),
            Expense(
              id: 'a2',
              title: '커피',
              amount: 4500,
              date: DateTime(2026, 10, 2),
            ),
          ],
        ),
      ),
    );

    expect(find.text('점심'), findsOneWidget);
    expect(find.text('10월 3일 · 회사 근처'), findsOneWidget);
    expect(find.text('9000원'), findsOneWidget);
    expect(find.text('커피'), findsOneWidget);
    expect(find.text('10월 2일'), findsOneWidget);
    expect(find.text('4500원'), findsOneWidget);
  });

  testWidgets('지출이 없으면 안내 문구가 표시된다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ExpenseListScreen(expenses: [])),
    );

    expect(find.text('아직 기록된 지출이 없어요'), findsOneWidget);
  });
}
