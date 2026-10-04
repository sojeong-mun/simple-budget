import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/screens/expense_form_screen.dart';
import 'package:study_app/utils/photo_picker.dart';

import 'fakes/fake_photo_storage.dart';

/// 저장 버튼이 화면 밖에 있을 수 있으므로 보이게 스크롤한 뒤 누른다.
Future<void> _tapSave(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('저장'),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.text('저장'));
}

/// 이전 화면에서 입력 화면을 연다. 저장하면 돌려받은 지출이 [results]에 담긴다.
Future<void> _openForm(
  WidgetTester tester, {
  required FakePhotoStorage storage,
  required List<Expense> results,
  Expense? expense,
  PhotoPicker? picker,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              final result = await Navigator.push<Expense>(
                context,
                MaterialPageRoute(
                  builder: (_) => ExpenseFormScreen(
                    photoStorage: storage,
                    expense: expense,
                    pickPhotos: picker ?? (_) async => [],
                  ),
                ),
              );
              if (result != null) results.add(result);
            },
            child: const Text('열기'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('열기'));
  await tester.pumpAndSettle();
}

/// [사진 추가] → 앨범에서 고르기.
Future<void> _pickFromGallery(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.byTooltip('사진 추가'),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.byTooltip('사진 추가'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('앨범에서 고르기'));
  await tester.pumpAndSettle();
}

Future<void> _fillRequired(WidgetTester tester) async {
  await tester.enterText(find.widgetWithText(TextFormField, '내용'), '점심');
  await tester.enterText(find.widgetWithText(TextFormField, '금액'), '9000');
}

bool _isSelected(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

void main() {
  setUpAll(() => initializeDateFormatting('ko'));

  testWidgets('내용·금액이 비어 있으면 저장되지 않고 안내 문구가 나온다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ExpenseFormScreen(photoStorage: FakePhotoStorage())),
    );

    await _tapSave(tester);
    await tester.pump();

    expect(find.text('내용을 입력해 주세요'), findsOneWidget);
    expect(find.text('금액을 1원 이상 입력해 주세요'), findsOneWidget);
    expect(find.byType(ExpenseFormScreen), findsOneWidget);
  });

  testWidgets('금액 0원은 저장되지 않는다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ExpenseFormScreen(photoStorage: FakePhotoStorage())),
    );

    await tester.enterText(find.widgetWithText(TextFormField, '내용'), '점심');
    await tester.enterText(find.widgetWithText(TextFormField, '금액'), '0');
    await _tapSave(tester);
    await tester.pump();

    expect(find.text('금액을 1원 이상 입력해 주세요'), findsOneWidget);
  });

  testWidgets('금액 칸은 숫자만 받고 콤마가 자동으로 들어간다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ExpenseFormScreen(photoStorage: FakePhotoStorage())),
    );

    final amountField = find.widgetWithText(TextFormField, '금액');
    await tester.enterText(amountField, '1a2000원');

    expect(
      tester.widget<TextFormField>(amountField).controller!.text,
      '12,000',
    );
  });

  testWidgets('새 지출은 식비가 선택된 상태로 시작한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ExpenseFormScreen(photoStorage: FakePhotoStorage())),
    );

    expect(_isSelected(tester, '식비'), isTrue);
    expect(_isSelected(tester, '교통'), isFalse);
  });

  testWidgets('카테고리 칩을 누르면 선택이 바뀐다 (하나만 선택)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ExpenseFormScreen(photoStorage: FakePhotoStorage())),
    );

    await tester.tap(find.widgetWithText(ChoiceChip, '잡화'));
    await tester.pump();

    expect(_isSelected(tester, '잡화'), isTrue);
    expect(_isSelected(tester, '식비'), isFalse);
  });

  testWidgets('수정할 때는 기존 카테고리가 선택되어 있다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ExpenseFormScreen(
          photoStorage: FakePhotoStorage(),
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

  group('사진', () {
    testWidgets('앨범에서 고른 사진은 저장할 때 보관소로 복사되어 지출에 담긴다', (tester) async {
      final storage = FakePhotoStorage();
      final results = <Expense>[];
      await _openForm(
        tester,
        storage: storage,
        results: results,
        picker: (source) async {
          expect(source, ImageSource.gallery);
          return ['/tmp/a.jpg', '/tmp/b.jpg'];
        },
      );

      await _fillRequired(tester);
      await _pickFromGallery(tester);
      expect(find.text('사진 (선택) 2/10'), findsOneWidget);
      expect(storage.added, isEmpty); // 고르기만 해선 아직 복사하지 않는다

      await _tapSave(tester);
      await tester.pumpAndSettle();

      expect(storage.added.keys, ['/tmp/a.jpg', '/tmp/b.jpg']);
      expect(results.single.photos, ['photo_0.jpg', 'photo_1.jpg']);
    });

    testWidgets('X로 뺀 사진은 저장되지 않는다', (tester) async {
      final storage = FakePhotoStorage();
      final results = <Expense>[];
      await _openForm(
        tester,
        storage: storage,
        results: results,
        picker: (_) async => ['/tmp/a.jpg', '/tmp/b.jpg'],
      );

      await _fillRequired(tester);
      await _pickFromGallery(tester);
      await tester.tap(find.byTooltip('사진 삭제').first);
      await tester.pump();
      expect(find.text('사진 (선택) 1/10'), findsOneWidget);

      await _tapSave(tester);
      await tester.pumpAndSettle();

      expect(storage.added.keys, ['/tmp/b.jpg']);
      expect(results.single.photos, hasLength(1));
    });

    testWidgets('수정할 때 기존 사진은 다시 복사하지 않고 그대로 유지한다', (tester) async {
      final storage = FakePhotoStorage();
      final results = <Expense>[];
      await _openForm(
        tester,
        storage: storage,
        results: results,
        expense: Expense(
          id: 'a1',
          title: '점심',
          amount: 9000,
          date: DateTime(2026, 10, 1),
          createdAt: DateTime(2026, 10, 1, 12),
          photos: const ['old.jpg'],
        ),
      );

      expect(find.text('사진 (선택) 1/10'), findsOneWidget);
      await _tapSave(tester);
      await tester.pumpAndSettle();

      expect(storage.added, isEmpty);
      expect(results.single.photos, ['old.jpg']);
    });

    testWidgets('최대 10장을 넘게 고르면 넘친 사진은 빼고 안내한다', (tester) async {
      await _openForm(
        tester,
        storage: FakePhotoStorage(),
        results: [],
        picker: (_) async => [for (var i = 0; i < 12; i++) '/tmp/$i.jpg'],
      );

      await _pickFromGallery(tester);

      expect(find.text('사진 (선택) 10/10'), findsOneWidget);
      expect(find.text('사진은 최대 10장까지 첨부할 수 있어요'), findsOneWidget);
    });

    testWidgets('사진을 고르고 저장하지 않고 나가면 보관소에 아무것도 남지 않는다', (tester) async {
      final storage = FakePhotoStorage();
      final results = <Expense>[];
      await _openForm(
        tester,
        storage: storage,
        results: results,
        picker: (_) async => ['/tmp/a.jpg'],
      );

      await _pickFromGallery(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(storage.added, isEmpty);
      expect(results, isEmpty);
    });
  });
}
