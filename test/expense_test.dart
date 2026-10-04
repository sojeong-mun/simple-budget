import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/models/expense.dart';

void main() {
  test('Expense는 생성할 때 넣은 값을 그대로 가진다', () {
    final expense = Expense(
      id: 'a1',
      title: '점심',
      amount: 9000,
      date: DateTime(2026, 10, 3),
      createdAt: DateTime(2026, 10, 3, 12, 30),
      memo: '회사 근처',
    );

    expect(expense.id, 'a1');
    expect(expense.title, '점심');
    expect(expense.amount, 9000);
    expect(expense.date, DateTime(2026, 10, 3));
    expect(expense.createdAt, DateTime(2026, 10, 3, 12, 30));
    expect(expense.memo, '회사 근처');
  });

  test('memo는 생략할 수 있고, 생략하면 null이다', () {
    final expense = Expense(
      id: 'a2',
      title: '커피',
      amount: 4500,
      date: DateTime(2026, 10, 3),
      createdAt: DateTime(2026, 10, 3, 13),
    );

    expect(expense.memo, isNull);
  });

  test('toMap → fromMap 변환 후에도 값이 같다', () {
    final original = Expense(
      id: 'a1',
      title: '점심',
      amount: 9000,
      date: DateTime(2026, 10, 3),
      createdAt: DateTime(2026, 10, 3, 12, 30, 15),
      memo: '회사 근처',
    );

    final restored = Expense.fromMap(original.toMap());

    expect(restored.id, original.id);
    expect(restored.title, original.title);
    expect(restored.amount, original.amount);
    expect(restored.date, original.date);
    expect(restored.createdAt, original.createdAt);
    expect(restored.memo, original.memo);
  });

  test('memo가 null이어도 변환된다', () {
    final original = Expense(
      id: 'a2',
      title: '커피',
      amount: 4500,
      date: DateTime(2026, 10, 3),
      createdAt: DateTime(2026, 10, 3, 13),
    );

    expect(Expense.fromMap(original.toMap()).memo, isNull);
  });

  test('photos는 저장·복원되고, 예전 데이터에는 없으면 빈 목록이다', () {
    final original = Expense(
      id: 'a3',
      title: '마트',
      amount: 32000,
      date: DateTime(2026, 10, 3),
      createdAt: DateTime(2026, 10, 3, 18),
      photos: const ['1.jpg', '2.jpg'],
    );
    expect(Expense.fromMap(original.toMap()).photos, ['1.jpg', '2.jpg']);

    final oldData = original.toMap()..remove('photos');
    expect(Expense.fromMap(oldData).photos, isEmpty);
  });
}
