import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/screens/home_screen.dart';
import 'package:study_app/widgets/budget_progress.dart';

import 'fakes/fake_photo_storage.dart';
import 'fakes/fake_budget_repository.dart';
import 'fakes/fake_expense_repository.dart';
import 'fakes/fake_recurring_expense_repository.dart';

final _october = DateTime(2026, 10);

Expense _expense(String id, int amount, DateTime date) =>
    Expense(id: id, title: id, amount: amount, date: date, createdAt: date);

/// 10월 지출 75,000원 + 9월 지출 50,000원이 있는 목록 화면.
Future<FakeBudgetRepository> _pumpScreen(
  WidgetTester tester, {
  int? budget,
}) async {
  final budgetRepository = FakeBudgetRepository(budget);
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(
        repository: FakeExpenseRepository([
          _expense('oct1', 50000, DateTime(2026, 10, 3)),
          _expense('oct2', 25000, DateTime(2026, 10, 2)),
          _expense('sep', 50000, DateTime(2026, 9, 10)),
        ]),
        budgetRepository: budgetRepository,
        recurringRepository: FakeRecurringExpenseRepository(),
        photoStorage: FakePhotoStorage(),
        initialDay: _october,
      ),
    ),
  );
  return budgetRepository;
}

LinearProgressIndicator _progressBar(WidgetTester tester) => tester
    .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));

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

  group('정기 지출 포함 여부', () {
    /// 10월: 직접 입력 30,000원 + 정기 지출 50,000원. 예산 100,000원.
    Future<FakeBudgetRepository> pumpWithRecurring(
      WidgetTester tester, {
      bool includeRecurring = false,
    }) async {
      final budgetRepository = FakeBudgetRepository(100000, includeRecurring);
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            repository: FakeExpenseRepository([
              _expense('manual', 30000, DateTime(2026, 10, 3)),
              Expense(
                id: 'rent',
                title: '월세',
                amount: 50000,
                date: DateTime(2026, 10, 1),
                createdAt: DateTime(2026, 10, 1),
                recurringId: 'r1',
              ),
            ]),
            budgetRepository: budgetRepository,
            recurringRepository: FakeRecurringExpenseRepository(),
            photoStorage: FakePhotoStorage(),
            initialDay: _october,
          ),
        ),
      );
      return budgetRepository;
    }

    testWidgets('포함이면 정기 지출까지 합쳐 계산한다', (tester) async {
      await pumpWithRecurring(tester, includeRecurring: true);

      expect(find.text('80%'), findsOneWidget);
      expect(find.text('20,000원 남음'), findsOneWidget);
      expect(find.text('정기 지출 제외'), findsNothing);
    });

    testWidgets('미포함이면 정기 지출을 빼고 계산하고, 제외 표시가 보인다', (tester) async {
      await pumpWithRecurring(tester);

      expect(find.text('30%'), findsOneWidget);
      expect(find.text('70,000원 남음'), findsOneWidget);
      expect(find.text('정기 지출 제외'), findsOneWidget);
      expect(find.text('80,000원'), findsOneWidget); // 월 합계는 그대로 전체 금액
    });

    testWidgets('예산 창에서 스위치를 끄고 저장하면 저장되고 바로 반영된다', (tester) async {
      final budgetRepository = await pumpWithRecurring(
        tester,
        includeRecurring: true,
      );

      await tester.tap(find.text('예산 100,000원'));
      await tester.pumpAndSettle();
      final toggle = find.widgetWithText(SwitchListTile, '정기 지출 포함');
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);

      await tester.tap(toggle);
      await tester.pump();
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();

      expect(budgetRepository.includeRecurring, isFalse);
      expect(budgetRepository.budget, 100000);
      expect(find.text('30%'), findsOneWidget);
    });

    testWidgets('스위치를 바꾸고 취소하면 저장되지 않는다', (tester) async {
      final budgetRepository = await pumpWithRecurring(
        tester,
        includeRecurring: true,
      );

      await tester.tap(find.text('예산 100,000원'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('정기 지출 포함'));
      await tester.pump();
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      expect(budgetRepository.includeRecurring, isTrue);
      expect(find.text('80%'), findsOneWidget);
    });
  });

  group('하루 사용 가능 금액', () {
    Future<void> pumpProgress(
      WidgetTester tester, {
      required int spent,
      DateTime? today,
    }) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BudgetProgress(
              budget: 100000,
              spent: spent,
              onEdit: () {},
              today: today,
            ),
          ),
        ),
      );
    }

    testWidgets('이번 달이면 남은 날과 하루 금액이 보인다', (tester) async {
      // 남은 28,000원 ÷ 남은 28일(10/4~10/31) = 하루 1,000원
      await pumpProgress(tester, spent: 72000, today: DateTime(2026, 10, 4));

      expect(find.text('28,000원 남음'), findsOneWidget);
      expect(find.text('남은 28일 · 하루 1,000원'), findsOneWidget);
    });

    testWidgets('예산을 넘었으면 하루 금액을 보여주지 않는다', (tester) async {
      await pumpProgress(tester, spent: 120000, today: DateTime(2026, 10, 4));

      expect(find.text('20,000원 초과'), findsOneWidget);
      expect(find.textContaining('하루'), findsNothing);
    });

    testWidgets('지난 달(today 없음)은 하루 금액을 보여주지 않는다', (tester) async {
      await pumpProgress(tester, spent: 50000);

      expect(find.text('50,000원 남음'), findsOneWidget);
      expect(find.textContaining('하루'), findsNothing);
    });
  });
}
