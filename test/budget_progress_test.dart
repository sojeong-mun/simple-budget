import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/screens/expense_list_screen.dart';

import 'fakes/fake_budget_repository.dart';
import 'fakes/fake_expense_repository.dart';
import 'fakes/fake_recurring_expense_repository.dart';

final _october = DateTime(2026, 10);

Expense _expense(String id, int amount, DateTime date) => Expense(
  id: id,
  title: id,
  amount: amount,
  date: date,
  createdAt: date,
);

/// 10월 지출 75,000원 + 9월 지출 50,000원이 있는 목록 화면.
Future<FakeBudgetRepository> _pumpScreen(
  WidgetTester tester, {
  int? budget,
}) async {
  final budgetRepository = FakeBudgetRepository(budget);
  await tester.pumpWidget(
    MaterialApp(
      home: ExpenseListScreen(
        repository: FakeExpenseRepository([
          _expense('oct1', 50000, DateTime(2026, 10, 3)),
          _expense('oct2', 25000, DateTime(2026, 10, 2)),
          _expense('sep', 50000, DateTime(2026, 9, 10)),
        ]),
        budgetRepository: budgetRepository,
        recurringRepository: FakeRecurringExpenseRepository(),
        initialMonth: _october,
      ),
    ),
  );
  return budgetRepository;
}

LinearProgressIndicator _progressBar(WidgetTester tester) =>
    tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );

void main() {
  setUpAll(() => initializeDateFormatting('ko'));

  testWidgets('예산이 없으면 설정 버튼만 보인다', (tester) async {
    await _pumpScreen(tester);

    expect(find.text('한 달 예산 설정하기'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('예산이 있으면 사용 비율·남은 금액·진행 막대가 보인다', (tester) async {
    await _pumpScreen(tester, budget: 100000);

    expect(find.text('예산 100,000원'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('25,000원 남음'), findsOneWidget);
    expect(_progressBar(tester).value, 0.75);
  });

  testWidgets('예산을 넘으면 초과 금액이 보이고 막대는 100%에서 멈춘다', (tester) async {
    await _pumpScreen(tester, budget: 60000);

    expect(find.text('15,000원 초과'), findsOneWidget);
    expect(find.text('125%'), findsOneWidget);
    expect(_progressBar(tester).value, 1.0);
  });

  testWidgets('달을 바꾸면 그 달 지출 기준으로 다시 계산된다', (tester) async {
    await _pumpScreen(tester, budget: 100000);

    await tester.tap(find.byTooltip('이전 달'));
    await tester.pump();

    expect(find.text('50,000원 남음'), findsOneWidget);
  });

  testWidgets('설정 버튼 → 금액 입력 → 저장하면 예산이 저장되고 표시된다', (tester) async {
    final budgetRepository = await _pumpScreen(tester);

    await tester.tap(find.text('한 달 예산 설정하기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '300000');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(budgetRepository.budget, 300000);
    expect(find.text('예산 300,000원'), findsOneWidget);
    expect(find.text('225,000원 남음'), findsOneWidget);
  });

  testWidgets('0원이나 빈 값은 저장되지 않고 안내 문구가 나온다', (tester) async {
    final budgetRepository = await _pumpScreen(tester);

    await tester.tap(find.text('한 달 예산 설정하기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.text('저장'));
    await tester.pump();

    expect(find.text('예산을 1원 이상 입력해 주세요'), findsOneWidget);
    expect(budgetRepository.budget, isNull);
  });

  testWidgets('취소하면 아무것도 바뀌지 않는다', (tester) async {
    final budgetRepository = await _pumpScreen(tester, budget: 100000);

    await tester.tap(find.text('예산 100,000원'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '500000');
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    expect(budgetRepository.budget, 100000);
    expect(find.text('예산 100,000원'), findsOneWidget);
  });

  testWidgets('예산 해제를 누르면 설정 버튼으로 돌아간다', (tester) async {
    final budgetRepository = await _pumpScreen(tester, budget: 100000);

    await tester.tap(find.text('예산 100,000원'));
    await tester.pumpAndSettle();
    expect(find.text('예산 해제'), findsOneWidget);

    await tester.tap(find.text('예산 해제'));
    await tester.pumpAndSettle();

    expect(budgetRepository.budget, isNull);
    expect(find.text('한 달 예산 설정하기'), findsOneWidget);
  });

  testWidgets('예산이 없을 때는 해제 버튼이 없다', (tester) async {
    await _pumpScreen(tester);

    await tester.tap(find.text('한 달 예산 설정하기'));
    await tester.pumpAndSettle();

    expect(find.text('예산 해제'), findsNothing);
  });
}
