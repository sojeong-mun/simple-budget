import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/screens/home_screen.dart';
import 'package:study_app/screens/stats_screen.dart';

import 'fakes/fake_photo_storage.dart';
import 'fakes/fake_budget_repository.dart';
import 'fakes/fake_expense_repository.dart';
import 'fakes/fake_recurring_expense_repository.dart';

final _october = DateTime(2026, 10);

Expense _expense(
  String title,
  int amount,
  DateTime date,
  ExpenseCategory category,
) => Expense(
  id: title,
  title: title,
  amount: amount,
  date: date,
  createdAt: date,
  category: category,
);

final _expenses = [
  _expense('점심', 6000, DateTime(2026, 10, 3), ExpenseCategory.food),
  _expense('저녁', 3000, DateTime(2026, 10, 2), ExpenseCategory.food),
  _expense('버스', 3000, DateTime(2026, 10, 1), ExpenseCategory.transport),
  _expense('영화', 15000, DateTime(2026, 9, 20), ExpenseCategory.culture),
];

Future<void> _pumpStats(
  WidgetTester tester,
  List<Expense> expenses, {
  int? budget,
}) {
  // 예산·카테고리·추이가 한 화면에 다 보이도록 테스트 화면을 세로로 길게 만든다.
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  return tester.pumpWidget(
    MaterialApp(
      home: StatsScreen(
        expenses: expenses,
        initialMonth: _october,
        budget: budget,
      ),
    ),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('ko'));

  testWidgets('선택한 달의 카테고리별 금액과 비율이 표시된다', (tester) async {
    await _pumpStats(tester, _expenses);

    expect(find.text('2026년 10월'), findsOneWidget);
    expect(find.text('12,000원'), findsOneWidget); // 월 합계 (9월 영화 제외)
    expect(find.byType(PieChart), findsOneWidget);
    expect(find.text('식비'), findsOneWidget);
    expect(find.text('9,000원  75%'), findsOneWidget);
    expect(find.text('교통'), findsOneWidget);
    expect(find.text('3,000원  25%'), findsOneWidget);
    expect(find.text('문화·여가'), findsNothing);
  });

  testWidgets('카테고리는 금액 큰 순으로 나온다', (tester) async {
    await _pumpStats(tester, _expenses);

    final foodY = tester.getTopLeft(find.text('식비')).dy;
    final transportY = tester.getTopLeft(find.text('교통')).dy;
    expect(foodY, lessThan(transportY));
  });

  testWidgets('지출이 없는 달은 원형 차트 대신 안내 문구', (tester) async {
    await _pumpStats(tester, []);

    expect(find.text('이 달에 기록된 지출이 없어요'), findsOneWidget);
    expect(find.byType(PieChart), findsNothing);
    expect(find.byType(LineChart), findsOneWidget); // 월별 추이는 0원이어도 표시
  });

  testWidgets('이전 달로 이동하면 그 달 통계로 바뀐다', (tester) async {
    await _pumpStats(tester, _expenses);

    await tester.tap(find.byTooltip('이전 달'));
    await tester.pump();

    expect(find.text('2026년 9월'), findsOneWidget);
    expect(find.text('문화·여가'), findsOneWidget);
    expect(find.text('15,000원  100%'), findsOneWidget);
    expect(find.text('식비'), findsNothing);
  });

  testWidgets('목록 화면의 통계 버튼으로 같은 달 통계 화면이 열린다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          repository: FakeExpenseRepository(_expenses),
          budgetRepository: FakeBudgetRepository(),
          recurringRepository: FakeRecurringExpenseRepository(),
          photoStorage: FakePhotoStorage(),
          initialDay: _october,
        ),
      ),
    );

    await tester.tap(find.text('통계 보기'));
    await tester.pumpAndSettle();

    expect(find.byType(StatsScreen), findsOneWidget);
    expect(find.text('통계'), findsOneWidget);
    expect(find.text('2026년 10월'), findsOneWidget);
  });

  testWidgets('예산이 있으면 6개월 추이에 예산선이 보인다', (tester) async {
    await _pumpStats(tester, _expenses, budget: 10000);

    final chart = tester.widget<LineChart>(find.byType(LineChart));
    expect(chart.data.extraLinesData.horizontalLines.single.y, 10000);
  });

  testWidgets('예산이 없으면 예산선이 없다', (tester) async {
    await _pumpStats(tester, _expenses);

    final chart = tester.widget<LineChart>(find.byType(LineChart));
    expect(chart.data.extraLinesData.horizontalLines, isEmpty);
    expect(chart.data.lineBarsData, hasLength(1));
    expect(find.textContaining('고정 지출 제외'), findsNothing);
  });

  testWidgets('예산이 있으면 고정 지출을 뺀 선과 범례가 함께 보인다', (tester) async {
    final rent = Expense(
      id: 'rent_0',
      title: '월세',
      amount: 500000,
      date: DateTime(2026, 10, 1),
      createdAt: DateTime(2026, 10, 1),
      recurringId: 'rent',
    );
    await _pumpStats(tester, [..._expenses, rent], budget: 100000);

    final chart = tester.widget<LineChart>(find.byType(LineChart));
    final [total, variable] = chart.data.lineBarsData;
    // 마지막 점 = 10월
    expect(total.spots.last.y, 512000);
    expect(variable.spots.last.y, 12000);
    expect(find.text('전체 지출'), findsOneWidget);
    expect(find.text('고정 지출 제외 (예산 비교)'), findsOneWidget);
  });
}
