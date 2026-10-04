import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/screens/home_screen.dart';
import 'package:study_app/screens/photo_viewer_screen.dart';
import 'package:study_app/widgets/month_calendar.dart';

import 'fakes/fake_photo_storage.dart';
import 'fakes/fake_budget_repository.dart';
import 'fakes/fake_expense_repository.dart';
import 'fakes/fake_recurring_expense_repository.dart';

final _oct3 = DateTime(2026, 10, 3);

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

/// 달력 안의 [day]일 칸.
Finder _calendarDay(int day) => find.descendant(
  of: find.byType(MonthCalendar),
  matching: find.text('$day'),
);

/// 입력 화면의 저장 버튼이 화면 밖에 있을 수 있으므로 보이게 스크롤한 뒤 누른다.
Future<void> _tapSave(WidgetTester tester) async {
  await tester.ensureVisible(find.text('저장'));
  await tester.tap(find.text('저장'));
}

/// 가짜 저장소에 [expenses]를 넣고 메인 화면을 띄운다. 저장 결과 확인용으로 저장소를 돌려준다.
///
/// [day]를 생략하면 오늘(실제 날짜 기준)을 선택한다.
Future<FakeExpenseRepository> _pumpScreen(
  WidgetTester tester,
  List<Expense> expenses, {
  DateTime? day,
  FakePhotoStorage? photoStorage,
}) async {
  // 달력 + 목록이 한 화면에 다 보이도록 테스트 화면을 세로로 길게 만든다.
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final repository = FakeExpenseRepository(expenses);
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(
        repository: repository,
        budgetRepository: FakeBudgetRepository(),
        recurringRepository: FakeRecurringExpenseRepository(),
        photoStorage: photoStorage ?? FakePhotoStorage(),
        initialDay: day,
      ),
    ),
  );
  return repository;
}

void main() {
  setUpAll(() => initializeDateFormatting('ko'));

  testWidgets('달력 칸에 그날 합계가, 아래에 선택한 날의 지출이 표시된다', (tester) async {
    await _pumpScreen(tester, [_lunch, _coffee], day: _oct3);

    expect(find.text('2026년 10월'), findsOneWidget);
    // 달력 칸: 원 없이 숫자만
    expect(find.text('9,000'), findsOneWidget);
    expect(find.text('4,500'), findsOneWidget);
    // 선택한 10/3의 목록만 보인다.
    expect(find.text('10월 3일 (토)'), findsOneWidget);
    expect(find.text('점심'), findsOneWidget);
    expect(find.text('식비 · 회사 근처'), findsOneWidget);
    expect(find.text('커피'), findsNothing);
  });

  testWidgets('달력에서 다른 날을 누르면 그날 지출로 바뀐다', (tester) async {
    await _pumpScreen(tester, [_lunch, _coffee], day: _oct3);

    await tester.tap(_calendarDay(2));
    await tester.pump();

    expect(find.text('10월 2일 (금)'), findsOneWidget);
    expect(find.text('커피'), findsOneWidget);
    expect(find.text('기타'), findsOneWidget); // 카테고리 미지정 → 기타
    expect(find.text('점심'), findsNothing);
  });

  testWidgets('지출이 없는 날은 안내 문구와 0원이 표시된다', (tester) async {
    await _pumpScreen(tester, [_lunch], day: DateTime(2026, 10, 1));

    expect(find.text('이 날 기록된 지출이 없어요'), findsOneWidget);
    expect(find.text('0원'), findsOneWidget); // 날짜 제목줄 합계
  });

  testWidgets('월 합계가 표시된다', (tester) async {
    await _pumpScreen(tester, [_lunch, _coffee, _septemberMovie], day: _oct3);

    // 월 합계 = 9,000 + 4,500 (9월 영화 제외)
    expect(find.text('13,500원'), findsOneWidget);
    expect(find.text('15,000'), findsNothing);
  });

  testWidgets('이전 달 버튼으로 다른 달을 볼 수 있다', (tester) async {
    await _pumpScreen(tester, [_lunch, _septemberMovie], day: _oct3);

    await tester.tap(find.byTooltip('이전 달'));
    await tester.pump();

    expect(find.text('2026년 9월'), findsOneWidget);
    expect(find.text('15,000'), findsOneWidget); // 9/20 달력 칸
    expect(find.text('9월 1일 (화)'), findsOneWidget); // 다른 달은 1일 선택

    await tester.tap(_calendarDay(20));
    await tester.pump();
    expect(find.text('영화'), findsOneWidget);

    await tester.tap(find.byTooltip('다음 달'));
    await tester.pump();
    expect(find.text('2026년 10월'), findsOneWidget);
  });

  testWidgets('이번 달에서는 다음 달 버튼이 비활성화된다', (tester) async {
    await _pumpScreen(tester, []);

    final nextButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_right),
    );
    expect(nextButton.onPressed, isNull);
  });

  testWidgets('오늘 날짜는 숫자 밑에 밑줄이 하나만 생긴다', (tester) async {
    await _pumpScreen(tester, []);

    expect(find.byKey(MonthCalendar.todayUnderlineKey), findsOneWidget);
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
    ], day: _oct3);

    // id 글자 순서(z > a)와 상관없이 기록 시각으로 정렬되어야 한다.
    expect(_topOf(tester, '저녁'), lessThan(_topOf(tester, '아침')));
  });

  testWidgets('+ 버튼으로 추가하면 선택한 날짜로 저장된다', (tester) async {
    final repository = await _pumpScreen(tester, [], day: _oct3);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('지출 추가'), findsOneWidget);
    expect(find.text('2026년 10월 3일 (토)'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, '내용'), '택시');
    await tester.enterText(find.widgetWithText(TextFormField, '금액'), '12000');
    await tester.tap(find.widgetWithText(ChoiceChip, '교통'));
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(find.text('택시'), findsOneWidget);
    expect(find.text('교통'), findsOneWidget);
    expect(find.text('12,000'), findsOneWidget); // 달력 칸
    // 줄 금액 + 날짜 합계 + 월 합계
    expect(find.text('12,000원'), findsNWidgets(3));
    final saved = repository.items.values.single;
    expect(saved.title, '택시');
    expect(saved.date, _oct3);
    expect(saved.category, ExpenseCategory.transport);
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

  testWidgets('줄을 누르면 기존 값으로 수정되고 저장소에도 반영된다', (tester) async {
    final repository = await _pumpScreen(tester, [_lunch], day: _oct3);

    await tester.tap(find.text('점심'));
    await tester.pumpAndSettle();
    expect(find.text('지출 수정'), findsOneWidget);

    final amountField = find.widgetWithText(TextFormField, '금액');
    expect(tester.widget<TextFormField>(amountField).controller!.text, '9,000');

    await tester.enterText(amountField, '11000');
    await _tapSave(tester);
    await tester.pumpAndSettle();

    expect(find.text('11,000원'), findsWidgets);
    expect(find.text('9,000원'), findsNothing);
    expect(repository.items['a1']!.amount, 11000);
  });

  testWidgets('왼쪽으로 밀면 삭제되고, 되돌리기로 복구된다 (저장소 포함)', (tester) async {
    final repository = await _pumpScreen(tester, [_lunch, _coffee], day: _oct3);

    await tester.drag(find.text('점심'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('점심'), findsNothing);
    expect(find.text('점심 삭제됨'), findsOneWidget);
    expect(find.text('4,500원'), findsOneWidget); // 월 합계도 줄어든다
    expect(find.text('9,000'), findsNothing); // 달력 칸도 사라진다
    expect(repository.items.containsKey('a1'), isFalse);

    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.text('점심'), findsOneWidget);
    expect(repository.items.containsKey('a1'), isTrue);
  });

  group('사진', () {
    final lunchWithPhotos = Expense(
      id: 'p1',
      title: '점심',
      amount: 9000,
      date: DateTime(2026, 10, 3),
      createdAt: DateTime(2026, 10, 3, 12),
      photos: const ['a.jpg', 'b.jpg'],
    );

    testWidgets('사진 있는 지출은 줄 아래에 사진이 보인다', (tester) async {
      await _pumpScreen(tester, [lunchWithPhotos, _coffee], day: _oct3);

      expect(find.byKey(const ValueKey('tile-photo-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('tile-photo-1')), findsOneWidget);
    });

    testWidgets('목록의 사진을 누르면 크게 보기 화면이 열린다', (tester) async {
      await _pumpScreen(tester, [lunchWithPhotos], day: _oct3);

      await tester.tap(find.byKey(const ValueKey('tile-photo-1')));
      await tester.pumpAndSettle();

      expect(find.byType(PhotoViewerScreen), findsOneWidget);
      expect(find.text('2 / 2'), findsOneWidget); // 누른 두 번째 사진부터
    });

    testWidgets('수정하면서 뺀 사진은 보관소에서도 지운다', (tester) async {
      final storage = FakePhotoStorage();
      final repository = await _pumpScreen(
        tester,
        [lunchWithPhotos],
        day: _oct3,
        photoStorage: storage,
      );

      await tester.tap(find.text('점심'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('사진 삭제').first);
      await tester.pump();
      await _tapSave(tester);
      await tester.pumpAndSettle();

      expect(repository.items['p1']!.photos, ['b.jpg']);
      expect(storage.deleted, ['a.jpg']);
    });

    testWidgets('지출을 지우면 되돌리기 알림창이 닫힌 뒤 사진도 지운다', (tester) async {
      final storage = FakePhotoStorage();
      await _pumpScreen(
        tester,
        [lunchWithPhotos],
        day: _oct3,
        photoStorage: storage,
      );

      await tester.drag(find.text('점심'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(storage.deleted, isEmpty); // 아직 되돌릴 수 있다

      await tester.pump(const Duration(seconds: 2)); // 알림창 시간(1.5초) 지남
      await tester.pumpAndSettle();
      expect(storage.deleted, ['a.jpg', 'b.jpg']);
    });

    testWidgets('되돌리기를 누르면 사진을 지우지 않는다', (tester) async {
      final storage = FakePhotoStorage();
      await _pumpScreen(
        tester,
        [lunchWithPhotos],
        day: _oct3,
        photoStorage: storage,
      );

      await tester.drag(find.text('점심'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('tile-photo-0')), findsOneWidget);
      expect(storage.deleted, isEmpty);
    });
  });
}
